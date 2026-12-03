import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/naming/naming_series.dart';
import 'package:rx_merchant/features/setup/data/country_info.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/setup/data/setup_queries.dart';
import 'package:rx_merchant/features/setup/logic/tax_template.dart';

final philippines = CountryInfo.fromJson({
  'name': 'Philippines',
  'code': 'PH',
  'currency': 'PHP',
  'symbol': '₱',
  'fraction': 'Centavo',
  'fraction_units': 100,
  'smallest_currency_fraction_value': 0.01,
});

/// A fresh in-memory database that has been through the wizard.
Future<AppDatabase> seeded() async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await db.completeSetup(
    language: 'en',
    country: philippines,
    storeName: 'Rx Corner Store',
    abbr: 'RCS',
  );
  return db;
}

Matcher refused(Refusal r) =>
    throwsA(isA<RefusedException>().having((e) => e.reason, 'reason', r));

void main() {
  test('SET-A12 the wizard seeds every SET-R3 record in one go', () async {
    final db = await seeded();
    Future<List<String>> names(String table, [String column = 'name']) async =>
        [
          for (final r
              in await db
                  .customSelect('SELECT $column FROM $table ORDER BY rowid')
                  .get())
            r.read<String>(column),
        ];

    expect(await names('currency', 'code'), ['PHP']);
    expect(await names('warehouse'), ['All Locations', 'Main Store']);
    expect(await names('item_group'), [
      'All Categories',
      'Products',
      'Services',
      'Consumable',
    ]);
    expect(await names('uom'), hasLength(13));
    expect(await names('price_list'), ['Standard Prices']);
    expect(await names('mode_of_payment'), [
      'Cash',
      'Credit Card',
      'Wire Transfer',
    ]);
    expect(
      await names('naming_series_option', 'pattern'),
      contains('ACC-SINV-.YYYY.-'),
    );
    expect(await names('letter_head'), ['Rx Corner Store']);

    final dozen = await (db.select(
      db.uom,
    )..where((u) => u.name.equals('Dozen'))).getSingle();
    expect(dozen.mustBeWholeNumber, 1);

    final system = SystemSettings(await db.readSingle(SystemSettings.doctype));
    expect(system.setupComplete, isTrue);
    // Formats are locked (D-138): the wizard stores none of them.
    expect(
      await db.readSingle(SystemSettings.doctype),
      isNot(anyOf(contains('date_format'), contains('currency_precision'))),
    );
    final store = StoreProfile(await db.readSingle(StoreProfile.doctype));
    expect(
      (store.storeName, store.abbr, store.defaultCurrency),
      ('Rx Corner Store', 'RCS', 'PHP'),
    );
    final stock = StockSettings(await db.readSingle(StockSettings.doctype));
    expect(
      (stock.itemGroup, stock.stockUom, stock.defaultWarehouse),
      ('Products', 'Nos', 'Main Store'),
    );
  });

  test('a failed wizard writes nothing (SET-R1)', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db
        .into(db.priceList)
        .insert(PriceListCompanion.insert(name: 'Standard Prices'));
    await expectLater(
      db.completeSetup(
        language: 'en',
        country: philippines,
        storeName: 'X',
        abbr: 'X',
      ),
      throwsA(anything),
    );
    expect(await db.select(db.warehouse).get(), isEmpty);
    expect(
      SystemSettings(await db.readSingle(SystemSettings.doctype)).setupComplete,
      isFalse,
    );
  });

  test('SET-A13 a submitted document locks currency decisions', () async {
    final db = await seeded();
    expect(await db.watchAnySubmitted().first, isFalse);
    // Announced like every app write, so the watch re-reads.
    await db.customInsert(
      "INSERT INTO stock_entry (purpose, posting_datetime, docstatus) "
      "VALUES ('Material Receipt', '2026-11-16 10:00:00', 1)",
      updates: {db.stockEntry},
    );
    expect(await db.watchAnySubmitted().first, isTrue);
  });

  test(
    'SET-A14 the Default Price List cannot be disabled or deleted',
    () async {
      final db = await seeded();
      final list = await db.select(db.priceList).getSingle();
      await expectLater(
        db.savePriceList(
          list.toCompanion(true).copyWith(enabled: const Value(0)),
        ),
        refused(Refusal.defaultPriceList),
      );
      await expectLater(
        db.deleteMaster(db.priceList, list.id),
        refused(Refusal.defaultPriceList),
      );
      expect((await db.select(db.priceList).getSingle()).enabled, 1);

      // Another enabled list is not enough while this one is the default.
      await db.savePriceList(PriceListCompanion.insert(name: 'Promo'));
      await expectLater(
        db.savePriceList(
          list.toCompanion(true).copyWith(enabled: const Value(0)),
        ),
        refused(Refusal.defaultPriceList),
      );
      await expectLater(
        db.deleteMaster(db.priceList, list.id),
        refused(Refusal.defaultPriceList),
      );
      await db.writeSingle(SellingSettings.doctype, {
        'selling_price_list': 'Promo',
      });
      await db.savePriceList(
        list.toCompanion(true).copyWith(enabled: const Value(0)),
      );
    },
  );

  test(
    'SET-A16 renaming the Default Price List follows in Selling Settings',
    () async {
      final db = await seeded();
      final list = await db.select(db.priceList).getSingle();
      await db.savePriceList(
        list.toCompanion(true).copyWith(name: const Value('Retail')),
      );
      final selling = SellingSettings(
        await db.readSingle(SellingSettings.doctype),
      );
      expect(selling.sellingPriceList, 'Retail');
    },
  );

  test('SET-A15 a new default template clears the old default', () async {
    final db = await seeded();
    final vat = await db.saveTax(TaxCompanion.insert(name: 'VAT'));
    final rows = [
      TaxRow(chargeType: ChargeType.onNetTotal, taxId: vat, rate: 12),
    ];
    final a = await db.saveSalesTaxesTemplate(
      SalesTaxesTemplateCompanion.insert(title: 'A', isDefault: const Value(1)),
      rows,
    );
    final b = await db.saveSalesTaxesTemplate(
      SalesTaxesTemplateCompanion.insert(title: 'B', isDefault: const Value(1)),
      rows,
    );
    final defaults = await (db.select(
      db.salesTaxesTemplate,
    )..where((t) => t.isDefault.equals(1))).get();
    expect(defaults.map((t) => t.id), [b]);
    expect(await db.salesTaxesTemplateRows(a), hasLength(1));
    expect((await db.salesTaxesTemplateRows(a)).single.rate, 12);
  });

  test('a used master can be disabled but not deleted (SET-R8)', () async {
    final db = await seeded();
    final cash = await (db.select(
      db.modeOfPayment,
    )..where((m) => m.name.equals('Cash'))).getSingle();
    // Cash used as the opening amount of a session.
    await db.customStatement(
      "INSERT INTO pos_opening_entry (id, docstatus, status, period_start_datetime) "
      "VALUES (1, 1, 'Open', '2026-11-16 08:00:00')",
    );
    await db.customStatement(
      'INSERT INTO pos_opening_entry_detail (pos_opening_entry_id, mode_of_payment_id) '
      'VALUES (1, ${cash.id})',
    );
    await expectLater(
      db.deleteMaster(db.modeOfPayment, cash.id),
      refused(Refusal.referenced),
    );
    final wire = await (db.select(
      db.modeOfPayment,
    )..where((m) => m.name.equals('Wire Transfer'))).getSingle();
    await db.deleteMaster(db.modeOfPayment, wire.id);
    await expectLater(
      db.saveModeOfPayment(ModeOfPaymentCompanion.insert(name: 'Cash')),
      refused(Refusal.duplicateName),
    );
  });

  group('Naming Series (SET-R6, R7)', () {
    test('Update Series below a number already used is refused', () async {
      final db = await seeded();
      await db.customStatement(
        "INSERT INTO stock_entry (name, purpose, posting_datetime, docstatus) "
        "VALUES ('MAT-STE-2026-00007', 'Material Receipt', '2026-11-16 10:00:00', 1)",
      );
      expect(await db.highestUsedNumber('MAT-STE-2026-'), 7);
      expect(await db.highestUsedNumber('MAT_STE-2026-'), 0);
      await expectLater(
        db.updateSeries('MAT-STE-2026-', 6),
        throwsA(isA<RefusedException>().having((e) => e.detail, 'detail', '7')),
      );
      await db.updateSeries('MAT-STE-2026-', 10);
      // SET-B4: the next document takes the new current + 1.
      expect(
        await db.nextName('MAT-STE-.YYYY.-', DateTime(2026, 11, 16)),
        'MAT-STE-2026-00011',
      );
      final row = await db.select(db.series).getSingle();
      expect((row.name, row.current), ('MAT-STE-2026-', 11));
    });

    test('patterns are saved in order; the first is the default', () async {
      final db = await seeded();
      await db.saveNamingSeries('Sales Invoice', [
        'SINV-.YY.-',
        'ACC-SINV-.YYYY.-',
      ]);
      final rows =
          await (db.select(db.namingSeriesOption)
                ..where((o) => o.doctype.equals('Sales Invoice'))
                ..orderBy([(o) => OrderingTerm(expression: o.idx)]))
              .get();
      expect(rows.map((r) => r.pattern), ['SINV-.YY.-', 'ACC-SINV-.YYYY.-']);
      await expectLater(
        db.saveNamingSeries('Item', ['A-', 'A-']),
        refused(Refusal.duplicateName),
      );
    });
  });
}
