import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/setup/data/backup.dart';
import 'package:rx_merchant/features/setup/data/data_import_db.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/setup/data/setup_queries.dart';
import 'package:rx_merchant/features/setup/logic/data_import.dart';
import 'package:rx_merchant/features/setup/logic/tax_template.dart';
import 'package:rx_merchant/features/pos/data/pos_closing_db.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/pos/ui/pos_widgets.dart' show padInput;
import 'package:rx_merchant/features/stock/data/stock_entry_db.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stock/data/stock_reconciliation_db.dart';
import 'package:rx_merchant/features/stock/logic/serials.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';
import 'package:rx_merchant/features/stock/logic/variants.dart'
    show numericValues;
import 'package:rx_merchant/features/stores/data/stores_db.dart';
import 'package:sqlite3/sqlite3.dart';

import '../features/pos/data/pos_db_test.dart'
    show cart, paid, receipt, register;
import '../features/setup/data/setup_db_test.dart' show philippines, seeded;
import '../features/stock/data/stock_db_test.dart' show idOf, move, newItem;
import 'support.dart';

// Cases added in the fix session of 2026-12-11: what the fixes must hold
// that no earlier case asked, without a screen. Models TM-RST, TM-BKP,
// TM-STO, TM-CSV, TM-SUB, TM-TAX, TM-CNT and TM-SER.

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('rx_fixes_'));
  tearDown(() => dir.deleteSync(recursive: true));

  void nt(
    String id,
    String tech,
    String kind,
    String basis,
    String item,
    String input,
    String expected,
    Future<void> Function() body,
  ) => test(caseName(id, tech, kind, 'H', basis, item, input, expected), body);

  List<String> names(Directory d) =>
      [for (final f in d.listSync()) f.uri.pathSegments.last]..sort();

  // ---- TM-RST -------------------------------------------------------------

  nt(
    'RST-21',
    eg,
    'I',
    'SET-R18 (D1), RG-18',
    'the copy cannot be written',
    'a good backup; its place beside the store is blocked',
    'fails, the store byte for byte as it was, no safety backup',
    () async {
      final db = await seeded();
      final backup = await db.takeBackup(
        dir: Directory('${dir.path}/b')..createSync(),
      );
      final target = File('${dir.path}/store.sqlite')
        ..writeAsStringSync('the store as it was');
      Directory('${target.path}.new').createSync();
      final safety = Directory('${dir.path}/safety')..createSync();
      var released = false;
      final result = await outcome(
        () => restoreDatabase(
          db,
          backup.path,
          target: target.path,
          backupDir: safety,
          onRelease: () => released = true,
        ),
      );
      expect(result, startsWith('error: '));
      expect(target.readAsStringSync(), 'the store as it was');
      expect(released, isFalse);
      expect(names(safety), isEmpty);
      // The open store still answers.
      expect(await db.sessionOpen(), isFalse);
    },
  );
  nt(
    'RST-22',
    eg,
    'I',
    'SET-R18 (D1), RG-06',
    "a backup whose item table lacks one of the app's columns",
    'Restore from File',
    'refused (notABackup), store unchanged, no copy left',
    () async {
      final db = await seeded();
      final backup = await db.takeBackup(dir: dir);
      sqlite3.open(backup.path)
        ..execute('ALTER TABLE item DROP COLUMN description')
        ..close();
      final target = File('${dir.path}/store.sqlite')..writeAsStringSync('old');
      expect(
        await outcome(
          () => restoreDatabase(db, backup.path, target: target.path),
        ),
        'refused: notABackup',
      );
      expect(target.readAsStringSync(), 'old');
      expect(File('${target.path}.new').existsSync(), isFalse);
    },
  );

  // ---- TM-BKP -------------------------------------------------------------

  nt(
    'BKP-11',
    eg,
    'I',
    'SET-R17 (D1), NI-09',
    'a backup that fails part-way',
    'a store with a damaged page, Back Up Now',
    'fails and leaves no file',
    () async {
      final file = File('${dir.path}/store.sqlite');
      final made = AppDatabase(NativeDatabase(file));
      await made.completeSetup(
        country: philippines,
        storeName: 'Cafe 67',
        abbr: 'C67',
      );
      await made.close();
      // The units' page: the backup starts, then cannot read it.
      final raw = sqlite3.open(file.path);
      int read(String sql) => raw.select(sql).first.values.first! as int;
      final size = read('PRAGMA page_size');
      final page = read(
        "SELECT rootpage FROM sqlite_master WHERE name = 'uom'",
      );
      raw.close();
      final bytes = file.readAsBytesSync()
        ..fillRange((page - 1) * size, page * size, 0x5A);
      file.writeAsBytesSync(bytes);
      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final folder = Directory('${dir.path}/b')..createSync();
      expect(
        await outcome(() => db.takeBackup(dir: folder)),
        startsWith('error: '),
      );
      expect(names(folder), isEmpty);
    },
  );
  nt(
    'BKP-12',
    eg,
    'I',
    'SET-R17 (Q5 of the fix session), NI-08',
    'backups after a spell with a wrong date',
    'three dated 2027, then one a day for three days; 3 are kept',
    'each new one kept; after three days only the new ones',
    () async {
      final db = await seeded();
      for (final s in ['20271201', '20271202', '20271203']) {
        File('${dir.path}/RCS-backup-$s-090000.sqlite').writeAsStringSync('x');
      }
      for (final day in [10, 11, 12]) {
        final made = await db.takeBackup(
          dir: dir,
          now: DateTime(2026, 12, day, 9),
        );
        expect(made.existsSync(), isTrue);
        expect(names(dir), hasLength(3));
      }
      expect(names(dir), [
        for (final day in [10, 11, 12]) 'RCS-backup-202612$day-090000.sqlite',
      ]);
    },
  );

  // ---- TM-STO: a store whose file is damaged (RG-19) ------------------------

  Future<void> store(String id, String name) async {
    final db = AppDatabase(NativeDatabase(storeFile(dir, id)));
    await db.completeSetup(country: philippines, storeName: name, abbr: 'X');
    await db.takeBackup(
      dir: Directory('${dir.path}/backups/$id')..createSync(recursive: true),
    );
    await db.close();
  }

  final entry = (id: '1', lastOpened: DateTime(2026, 12, 9));
  final registry = const Registry()
      .touched('1', entry.lastOpened)
      .touched('2', entry.lastOpened);

  for (final (n, item, damage) in <(String, String, void Function(File))>[
    (
      '21',
      'random bytes',
      (f) => f.writeAsBytesSync(Uint8List(9000)..fillRange(0, 9000, 0x5A)),
    ),
    ('22', 'an empty file', (f) => f.writeAsBytesSync([])),
    (
      '23',
      'a file whose setup never finished',
      (f) => sqlite3.open(f.path)
        ..execute("DELETE FROM singles WHERE field = 'setup_complete'")
        ..close(),
    ),
  ]) {
    nt(
      'STO-$n',
      eg,
      'I',
      'SET-R19 (D1), RG-19',
      'a registered store is $item',
      'the Stores grid',
      "a damaged card with its backup's name; the file is not touched",
      () async {
        await store('1', 'Cafe 67');
        final file = storeFile(dir, '1');
        damage(file);
        final before = file.readAsBytesSync();
        final synced = syncStores(dir, registry.without('2'));
        expect(synced.stores.map((s) => s.id), ['1']);
        final card = (await readSummary(dir, entry, DateTime.now()))!;
        expect((card.damaged, card.name), (true, 'Cafe 67'));
        expect(file.readAsBytesSync(), before);
      },
    );
  }
  nt(
    'STO-24',
    eg,
    'V',
    'SET-R19 (Q2 of the fix session)',
    'restore a backup into a damaged card',
    "the store's own backup",
    'the store reads again; the damaged file is kept; Delete removes both',
    () async {
      await store('1', 'Cafe 67');
      storeFile(dir, '1').writeAsStringSync('damaged');
      final backup = storeBackups(backupFolder(dir, '1')).single;
      await restoreDamaged(dir, registry, '1', backup.file.path);
      final card = (await readSummary(dir, entry, DateTime.now()))!;
      expect((card.damaged, card.name), (false, 'Cafe 67'));
      expect(damagedCopy(dir, '1').readAsStringSync(), 'damaged');
      expect(backup.file.existsSync(), isTrue);

      storeFile(dir, '1').writeAsStringSync('damaged again');
      await deleteStore(dir, '1', backUp: false, damaged: true);
      expect(names(dir).where((f) => f.startsWith('store-1')), isEmpty);
      expect(storeBackups(backupFolder(dir, '1')), hasLength(1));
    },
  );
  for (final (n, item, reason, source) in [
    ('25', "another store's backup", Refusal.storeNameTaken, '2'),
    ('26', 'a damaged backup', Refusal.notABackup, '1'),
  ]) {
    nt(
      'STO-$n',
      eg,
      'I',
      'SET-R18, R19 (D1)',
      'restore $item into a damaged card',
      item,
      'refused (${reason.name}), the damaged file as it was',
      () async {
        await store('1', 'Cafe 67');
        await store('2', 'Bakery');
        storeFile(dir, '1').writeAsStringSync('damaged');
        final backup = storeBackups(backupFolder(dir, source)).single.file;
        if (source == '1') {
          final bytes = backup.readAsBytesSync();
          bytes.fillRange(bytes.length - 4096, bytes.length, 0x5A);
          backup.writeAsBytesSync(bytes);
        }
        expect(
          await outcome(() => restoreDamaged(dir, registry, '1', backup.path)),
          'refused: ${reason.name}',
        );
        expect(names(dir).where((f) => f.startsWith('store-1')), [
          'store-1.sqlite',
        ]);
        expect(storeFile(dir, '1').readAsStringSync(), 'damaged');
      },
    );
  }
  nt(
    'STO-27',
    eg,
    'I',
    'SET-R18 (D1), RG-18',
    'a restore was killed before the swap',
    'half a copy beside a good store, then the Stores grid',
    'the store as it was; the copy is removed',
    () async {
      await store('1', 'Cafe 67');
      File('${storeFile(dir, '1').path}.new').writeAsStringSync('half');
      syncStores(dir, registry.without('2'));
      expect(names(dir).where((f) => f.startsWith('store-1')), [
        'store-1.sqlite',
      ]);
      final card = (await readSummary(dir, entry, DateTime.now()))!;
      expect(card.damaged, isFalse);
    },
  );

  // ---- TM-CSV -------------------------------------------------------------

  /// TEA, in stock, with barcode 4800 and a price of 80; MUG has none.
  Future<AppDatabase> stocked() async {
    final db = await seeded();
    final tea = await newItem(db, 'TEA');
    await newItem(db, 'MUG');
    await move(db, receipt, tea, 5, rate: 50);
    await db.saveItemPrice(
      ItemPriceCompanion.insert(
        itemId: tea,
        priceListId: await idOf(db, 'price_list', 'Standard Prices'),
        priceListRate: 80,
      ),
    );
    await db
        .into(db.itemBarcode)
        .insert(ItemBarcodeCompanion.insert(itemId: tea, barcode: '4800'));
    return db;
  }

  Future<List<(String, ImportProblemKind)>> importing(
    AppDatabase db,
    ImportRecordType type,
    List<Map<String, String>> rows,
  ) async {
    const mode = ImportType.update;
    final problems = validateImport(type, mode, rows, await db.importLookups());
    if (problems.isEmpty) await db.runImport(type, mode, rows);
    return [for (final p in problems) (p.column, p.kind)];
  }

  nt(
    'CSV-61',
    eg,
    'I',
    'STK-R8 (Q6 of the fix session)',
    "update a barcode under another item's code",
    'Item Code=MUG, Barcode=4800 of TEA',
    'refused (duplicate), the barcode stays with TEA',
    () async {
      final db = await stocked();
      const type = ImportRecordType.itemBarcode;
      expect(
        await importing(db, type, [
          {Col.itemCode: 'MUG', Col.barcode: '4800'},
        ]),
        [(Col.barcode, ImportProblemKind.duplicate)],
      );
      expect(
        await importing(db, type, [
          {Col.itemCode: 'TEA', Col.barcode: '4800'},
        ]),
        isEmpty,
      );
    },
  );
  for (final type in ImportRecordType.values) {
    nt(
      'CSV-${62 + type.index}',
      eg,
      'V',
      'SET-R16, STK-R7',
      'the ${type.label} export imported back unchanged',
      'Update Existing Records, TEA has stock',
      'imported, the export is the same after it',
      () async {
        final db = await stocked();
        final out = await db.exportRows(type);
        expect(
          await importing(
            db,
            type,
            rowsOf(out.skip(1).toList(), matchHeaders(type, out.first)),
          ),
          isEmpty,
        );
        expect(await db.exportRows(type), out);
      },
    );
  }
  nt(
    'CSV-65',
    eg,
    'V',
    'STK-R10, NI-02',
    "update a price that names the item's own unit",
    'Item Code=TEA, Unit=Nos, Rate=90; the stored price names none',
    'the one price is 90',
    () async {
      final db = await stocked();
      expect(
        await importing(db, ImportRecordType.itemPrice, [
          {
            Col.itemCode: 'TEA',
            Col.priceList: 'Standard Prices',
            Col.uom: 'Nos',
            Col.rate: '90',
          },
        ]),
        isEmpty,
      );
      final price = await db.select(db.itemPrice).getSingle();
      expect((price.priceListRate, price.uomId), (90, null));
    },
  );
  nt(
    'CSV-66',
    syn,
    'I',
    'SET-R16 (D3), RG-08',
    'm4 number: exponent',
    'Item Price, Rate=1e3',
    'refused (badNumber)',
    () async => expect(
      await importing(await stocked(), ImportRecordType.itemPrice, [
        {
          Col.itemCode: 'TEA',
          Col.priceList: 'Standard Prices',
          Col.rate: '1e3',
        },
      ]),
      [(Col.rate, ImportProblemKind.badNumber)],
    ),
  );

  // ---- TM-SUB: a bad value stored before it was refused ---------------------

  for (final (n, item, reason, spoil) in <(String, String, String, Function)>[
    (
      '31',
      'a negative price',
      'rateNegative',
      (s) => s.lines.single.rate = -25.0,
    ),
    (
      '32',
      'a negative discount',
      'discountNegative',
      (s) => s.lines.single.discountPercentage = -10.0,
    ),
    (
      '33',
      'a negative tax rate',
      'negativeTax',
      (s) => s.taxes = [
        const TaxRow(chargeType: ChargeType.onNetTotal, taxId: 1, rate: -5),
      ],
    ),
  ]) {
    ruleCase(
      'SUB-$n',
      eg,
      'H',
      'POS-R16 (D2)',
      'a sale with $item saved earlier',
      'Complete Order',
      reason,
      () async {
        final db = await register();
        final tea = await newItem(db, 'TEA');
        await move(db, receipt, tea, 10, rate: 50);
        final sale = await cart(db, [(tea, 1, 80)]);
        spoil(sale);
        await paid(db, sale);
        return (db, () => db.submitSale(sale));
      },
    );
  }

  // ---- TM-TAX, TM-CNT -----------------------------------------------------

  nt(
    'TAX-21',
    bva,
    'I',
    'SET-R9 (D2)',
    'fixed tax amount',
    '-0.01',
    'refused (negative)',
    () async => expect(
      validateTaxRows([
        const TaxRow(chargeType: ChargeType.actual, taxId: 1, taxAmount: -.01),
      ]),
      [(1, TaxRowProblem.negative)],
    ),
  );
  ruleCase(
    'TAX-22',
    bva,
    'H',
    'SET-R12 (D2)',
    'Item Tax Rate',
    '-0.01%',
    'negativeAmount',
    () async {
      final db = await seeded();
      final tax = await db
          .into(db.tax)
          .insert(TaxCompanion.insert(name: 'VAT'));
      return (
        db,
        () => db.saveItemTaxTemplate(
          ItemTaxTemplateCompanion.insert(title: 'Reduced'),
          [
            ItemTaxTemplateRowCompanion.insert(
              templateId: 0,
              taxId: tax,
              taxRate: const Value(-.01),
            ),
          ],
        ),
      );
    },
  );
  ruleCase(
    'CNT-21',
    bva,
    'H',
    'STK-R42 (D2)',
    'unit cost of a count of 0',
    '0 pieces at -0.01',
    'costNegative',
    () async {
      final db = await seeded();
      final tea = await newItem(db, 'TEA');
      await move(db, receipt, tea, 10, rate: 50);
      final where = await idOf(db, 'warehouse', 'Main Store');
      return (
        db,
        () => db.transaction(
          () => db.saveStockReconciliation(
            StockReconciliationCompanion.insert(
              purpose: 'Stock Reconciliation',
              postingDatetime: '',
            ),
            [ReconciliationLine(itemId: tea, warehouseId: where, rate: -.01)],
          ),
        ),
      );
    },
  );

  // ---- TM-SER: the largest range ------------------------------------------

  nt(
    'SER-21',
    bva,
    'V',
    'STK-R25 (D3), RG-07',
    'the largest range, posted',
    'SN-1::1000 on one Stock In',
    '1,000 serial numbers in stock (P-37 cap); the time is printed',
    () async {
      expect(serialRange('SN-1::1001'), isNull);
      final db = await seeded();
      final clock = Stopwatch()..start();
      final phone = await newItem(db, 'PHONE', serial: true);
      final id = await _serialEntry(db, phone, serialRange('SN-1::1000')!);
      final saved = clock.elapsedMilliseconds;
      await db.submitStockEntry(id);
      // ignore: avoid_print
      print('1,000 serials: saved $saved ms, posted ${clock.elapsed}');
      final rows = await db
          .customSelect(
            "SELECT COUNT(*) AS n FROM serial_no WHERE status = 'Available'",
          )
          .getSingle();
      expect(rows.read<int>('n'), 1000);
    },
  );
  nt(
    'SER-23',
    bva,
    'I',
    'P-37 (owner 2026-12-11)',
    'one serial past the cap on a line',
    'SN-1::1000 and SN-X on one Stock In line',
    'refused: tooManySerials, nothing saved',
    () async {
      final db = await seeded();
      final phone = await newItem(db, 'PHONE', serial: true);
      final before = await snapshot(db);
      expect(
        await outcome(
          () =>
              _serialEntry(db, phone, [...serialRange('SN-1::1000')!, 'SN-X']),
        ),
        contains('tooManySerials'),
      );
      expect(await snapshot(db), before);
    },
  );
  nt(
    'SER-24',
    bva,
    'V/I',
    'STK-R10, P-37 (owner 2026-12-11)',
    'numeric option values at the cap',
    '1 to 1000 step 1; 1 to 1001 step 1',
    '1,000 values; none (refused)',
    () async {
      expect(numericValues(1, 1000, 1).length, 1000);
      expect(numericValues(1, 1001, 1), isEmpty);
    },
  );

  // ---- The later items (D6) -----------------------------------------------

  nt(
    'SRG-16',
    eg,
    'I',
    'RG-20 (D6)',
    'register closed before it opened',
    'opened tomorrow 08:00 (device date wrong), closed now',
    'refused: closingBeforeOpening, nothing written',
    () async {
      final db = await register();
      await db.customStatement(
        "UPDATE pos_opening_entry SET period_start_datetime = ? "
        "WHERE status = 'Open'",
        ['${day(1)} 08:00:00'],
      );
      final cash = await idOf(db, 'mode_of_payment', 'Cash');
      await expectRefused(
        db,
        () => db.submitClosing({cash: 0}),
        'closingBeforeOpening',
      );
    },
  );
  nt(
    'KEY-16',
    bva,
    'I',
    'sys-doc 6.6, RG-11 (D6)',
    'number pad at the number limit',
    '99,999,999,999 then 9; 100,000,000,000 then 0',
    'the key is ignored; one below the limit is kept',
    () async {
      expect(padInput('99999999999', '9'), '999999999999');
      expect(padInput('100000000000', '0'), '100000000000');
      expect(padInput('999999999999', '.'), '999999999999.');
    },
  );
}

/// Saves a Stock In of one line of [phone] with [serials]; returns its id.
Future<int> _serialEntry(
  AppDatabase db,
  int phone,
  List<String> serials,
) async => db.saveStockEntry(
  StockEntryCompanion.insert(purpose: receipt.value, postingDatetime: ''),
  [
    EntryLine(
      itemId: phone,
      tWarehouseId: await idOf(db, 'warehouse', 'Main Store'),
      qty: serials.length.toDouble(),
      uomId: await idOf(db, 'uom', 'Nos'),
      basicRate: 5,
      entries: [for (final s in serials) SbEntry(serialNo: s)],
    ),
  ],
  const [],
);
