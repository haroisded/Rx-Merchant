import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/pos/ui/pos_providers.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/ui/form_kit.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';
import 'package:rx_merchant/features/stock/logic/serials.dart' show maxRange;
import 'package:rx_merchant/features/stock/logic/variants.dart';
import 'package:rx_merchant/l10n/app_localizations_en.dart';
import 'package:rx_merchant/router.dart';

import '../core/widgets/pump.dart' show storeOverrides;
import '../features/pos/data/pos_db_test.dart' show receipt;
import '../features/pos/ui/pos_ui_test.dart' show pumpPos, settle;
import '../features/setup/data/setup_db_test.dart' show seeded;
import '../features/stock/data/stock_db_test.dart' show idOf, move, newItem;
import '../features/stock/ui/stock_ui_test.dart' show pumpStock;
import 'support.dart';

// Models TM-FLD, TM-LPR, TM-KEY, TM-DOC and TM-MSG (02-test-models.md):
// values typed into the real screens. What a form refuses must leave the
// store as it was, and say why.

void main() {
  void screen(
    String id,
    String tech,
    String kind,
    String risk,
    String basis,
    String item,
    String input,
    String expected,
    WidgetTesterCallback body,
  ) => testWidgets(
    // testWidgets takes no skip reason, so the incident goes in the name.
    '${caseName(id, tech, kind, risk, basis, item, input, expected)}'
    '${known[id] == null ? '' : ' | ${known[id]}'}',
    (tester) async {
      try {
        await body(tester);
      } finally {
        // Unmounted even after a failure, or the next cases hang.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      }
    },
    timeout: const Timeout(Duration(seconds: 60)),
    skip: !runKnown && known.containsKey(id),
  );

  /// The app on a store with TEA (5 in stock), at [path].
  Future<AppDatabase> open(WidgetTester tester, String path) async {
    final db = await pumpStock(
      tester,
      width: 1200,
      height: 2400,
      before: (db) async =>
          move(db, receipt, await newItem(db, 'TEA'), 5, rate: 50),
    );
    ProviderScope.containerOf(tester.element(find.byType(App)))
        .read(routerProvider)
        .go(path);
    await settle(tester);
    return db;
  }

  Finder field(String label) =>
      find.widgetWithText(TextField, label).hitTestable();

  Future<String> read(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => snapshot(db)))!;

  // ---- TM-FLD: one field of a form, every other field valid ----------------

  /// Types [text] into [label] on the form at [path], then Save.
  void typed(
    String n,
    String tech,
    String risk,
    String basis,
    String path,
    String label,
    String text,
    bool ok, {
    Map<String, String> others = const {},
    String? tab,
    bool mandatory = false,
  }) => screen(
    'FLD-$n',
    tech,
    ok ? 'V' : 'I',
    risk,
    ok ? basis : '$basis, Q6',
    '$label: ${text.trim().isEmpty ? 'blank' : text}',
    '"$text"',
    ok ? 'saved' : 'refused with a message, nothing saved',
    (tester) async {
      final db = await open(tester, path);
      for (final MapEntry(:key, :value) in others.entries) {
        await tester.enterText(field(key), value);
      }
      if (tab != null) {
        await tester.tap(find.text(tab).hitTestable().first);
        await settle(tester);
      }
      await tester.enterText(field(mandatory ? '$label *' : label), text);
      await settle(tester);
      final before = await read(tester, db);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      final after = await read(tester, db);
      if (ok) {
        expect(after, isNot(before), reason: 'a valid value was not saved');
      } else {
        expect(after, before, reason: 'an invalid value was saved');
        expect(
          find.textContaining(RegExp('Fix 1 field|Cannot Save')),
          findsWidgets,
          reason: 'no message',
        );
      }
    },
  );

  const item = '/stock/item/new';
  const soap = {'Item Code *': 'SOAP'};
  typed(
    '01',
    ep,
    'H',
    'STK-R4',
    item,
    'Item Code',
    '',
    false,
    others: {'Item Name *': 'Soap'},
    mandatory: true,
  );
  typed(
    '02',
    ep,
    'H',
    'STK-R4',
    item,
    'Item Code',
    '   ',
    false,
    others: {'Item Name *': 'Soap'},
    mandatory: true,
  );
  typed(
    '03',
    ep,
    'H',
    'STK-R4',
    item,
    'Item Name',
    '',
    true,
    others: soap,
    mandatory: true,
  );
  for (final (n, label, text, ok) in [
    ('04', 'Standard Selling Rate', '-0.01', false),
    ('05', 'Standard Selling Rate', '0', true),
    ('06', 'Standard Selling Rate', '0.01', true),
    ('07', 'Unit Cost', '-0.01', false),
    ('08', 'Unit Cost', '0', true),
    ('09', 'Unit Cost', '0.01', true),
    ('10', 'Opening Stock', '-1', false),
    ('11', 'Opening Stock', '0', true),
    ('12', 'Opening Stock', 'ten', false),
  ]) {
    typed(
      n,
      text == 'ten' ? ep : bva,
      'H',
      'STK-R5',
      item,
      label,
      text,
      ok,
      others: soap,
    );
  }
  typed(
    '61',
    bva,
    'H',
    'STK-R5',
    item,
    'Opening Stock',
    '1',
    true,
    others: {...soap, 'Unit Cost': '2'},
  );
  for (final (n, text, ok) in [
    ('13', '-0.01', false),
    ('14', '0', true),
    ('58', '0.01', true),
    ('59', '99.99', true),
    ('15', '100', true),
    ('16', '100.01', false),
  ]) {
    typed(
      n,
      bva,
      'H',
      'POS-R8',
      item,
      'Max Discount (%)',
      text,
      ok,
      others: soap,
      tab: 'Sales',
    );
  }
  for (final (n, label, text, ok) in [
    ('17', 'Shelf Life in Days', '-1', false),
    ('18', 'Shelf Life in Days', '0', true),
    ('19', 'Shelf Life in Days', 'ten', false),
    ('20', 'Shelf Life in Days', '1.5', false),
    ('21', 'Warranty Period (in Days)', '-1', false),
    ('22', 'Warranty Period (in Days)', '0', true),
    ('23', 'Warranty Period (in Days)', 'ten', false),
  ]) {
    typed(
      n,
      text == '-1' || text == '0' ? bva : ep,
      'N',
      'STK-R19, R26',
      item,
      label,
      text,
      ok,
      others: soap,
      tab: 'Inventory',
    );
  }

  const priceForm = '/stock/item-price/new?item=1';
  for (final (n, text, ok) in [
    ('24', '-0.01', false),
    ('25', '0', true),
    ('26', '0.01', true),
    ('27', '', false),
  ]) {
    typed(
      n,
      text.isEmpty ? ep : bva,
      'H',
      'STK-R10',
      priceForm,
      'Rate',
      text,
      ok,
      mandatory: true,
    );
  }

  for (final (n, text, ok) in [
    ('28', '0', false),
    ('29', '1', true),
    ('30', 'many', false),
    ('31', '2.5', false),
  ]) {
    typed(
      n,
      text.length == 1 ? bva : ep,
      'N',
      'SET-R17',
      '/setup/system-settings',
      'Number of Backups',
      text,
      ok,
    );
  }
  for (final (n, text, ok) in [
    ('32', '-0.01', false),
    ('33', '0', true),
    ('34', 'lots', false),
  ]) {
    typed(
      n,
      text == 'lots' ? ep : bva,
      'N',
      'SET-R15',
      '/setup/store-profile',
      'Monthly Sales Target',
      text,
      ok,
    );
  }
  typed(
    '35',
    ep,
    'N',
    'SET-R19',
    '/setup/store-profile',
    'Store Name',
    '',
    false,
    mandatory: true,
  );
  for (final (n, text, ok) in [
    ('36', '-0.001', false),
    ('37', '0', true),
    ('38', '0.001', true),
    ('39', 'x', false),
  ]) {
    typed(
      n,
      text == 'x' ? ep : bva,
      'H',
      'POS-R14',
      '/setup/currency',
      'Smallest Currency Fraction Value',
      text,
      ok,
    );
  }

  for (final (n, path, label) in [
    ('40', '/stock/uom/new', 'unit'),
    ('41', '/stock/item-group/new', 'category'),
    ('42', '/stock/warehouse/new', 'location'),
    ('43', '/stock/brand/new', 'brand'),
    ('44', '/setup/price-list/new', 'price list'),
    ('45', '/setup/mode-of-payment/new', 'payment method'),
    ('46', '/setup/tax/new', 'tax'),
    ('47', '/setup/sales-taxes-template/new', 'tax profile'),
    ('48', '/setup/item-tax-template/new', 'item tax rate'),
    ('49', '/setup/letter-head/new', 'receipt header'),
    ('50', '/setup/print-heading/new', 'receipt title'),
    ('51', '/setup/terms-and-conditions/new', 'terms'),
    ('52', '/stock/item-attribute/new', 'option'),
  ]) {
    screen(
      'FLD-$n',
      ep,
      'I',
      'N',
      '00-overview 7.1',
      'a $label with no name',
      'Save on an empty form',
      'refused with a message, nothing saved',
      (tester) async {
        final db = await open(tester, path);
        final before = await read(tester, db);
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await settle(tester);
        expect(await read(tester, db), before);
        expect(
          find.textContaining(RegExp('Fix|Cannot Save|mandatory')),
          findsWidgets,
        );
      },
    );
  }

  for (final (n, range, from, to, step, ok) in [
    ('53', 'to below from', '5', '4', '1', false),
    ('54', 'to equal to from', '5', '5', '1', true),
    ('55', 'increment 0', '1', '5', '0', false),
    ('60', 'increment 0.001', '1', '1.01', '0.001', true),
    ('56', 'increment -1', '1', '5', '-1', false),
  ]) {
    screen(
      'FLD-$n',
      bva,
      ok ? 'V' : 'I',
      'N',
      'STK-R15',
      'numeric option: $range',
      '$from to $to by $step',
      ok ? 'saved' : 'refused with a message, nothing saved',
      (tester) async {
        final db = await open(tester, '/stock/item-attribute/new');
        await tester.enterText(field('Option Name *'), 'Size');
        await tester.tap(find.text('Numeric Values'));
        await settle(tester);
        await tester.enterText(field('From Range'), from);
        await tester.enterText(field('To Range'), to);
        await tester.enterText(field('Increment'), step);
        await settle(tester);
        final before = await read(tester, db);
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await settle(tester);
        expect(await read(tester, db), ok ? isNot(before) : before);
        if (!ok) expect(find.text('Cannot Save'), findsOneWidget);
      },
    );
  }
  test(
    caseName(
      'FLD-57',
      eg,
      'I',
      'H',
      'STK-R15, Q6',
      'numeric option: a range of a million values',
      '1 to 1,000,000 by 1',
      'refused; the form lists the values at every keystroke',
    ),
    () => expect(
      numericValues(1, 1000000, 1).length,
      lessThanOrEqualTo(maxRange),
    ),
    skip: runKnown ? null : known['FLD-57'],
  );

  // ---- TM-DOC: documents with no rows; a place inside itself ---------------

  for (final (n, path, label) in [
    ('01', '/stock/stock-entry/new', 'Stock Movement'),
    ('02', '/stock/stock-reconciliation/new', 'Stock Count'),
  ]) {
    screen(
      'DOC-$n',
      ep,
      'I',
      'H',
      'STK-R38, R42, Q6',
      'a $label with no rows',
      'Save',
      'refused with a message, nothing saved',
      (tester) async {
        final db = await open(tester, path);
        final before = await read(tester, db);
        await tester.tap(find.text('Save').hitTestable().first);
        await settle(tester);
        expect(await read(tester, db), before);
        expect(find.textContaining('Add at least one item.'), findsOneWidget);
      },
    );
  }

  // ---- TM-LPR: rate and discounts of a cart line, Price List Rate 200 ------

  for (final (n, what, value, max, ok) in [
    ('01', 'Discount (%)', -.01, 0.0, false),
    ('02', 'Discount (%)', 0.0, 0.0, true),
    ('03', 'Discount (%)', .01, 0.0, true),
    ('04', 'Discount (%)', 99.99, 0.0, true),
    ('05', 'Discount (%)', 100.0, 0.0, true),
    ('06', 'Discount (%)', 100.01, 0.0, false),
    ('07', 'Discount (%)', 9.99, 10.0, true),
    ('08', 'Discount (%)', 10.0, 10.0, true),
    ('09', 'Discount (%)', 10.01, 10.0, false),
    ('10', 'Discount Amount', -.01, 0.0, false),
    ('11', 'Discount Amount', 0.0, 0.0, true),
    ('12', 'Discount Amount', .01, 0.0, true),
    ('13', 'Discount Amount', 199.99, 0.0, true),
    ('14', 'Discount Amount', 200.0, 0.0, true),
    ('15', 'Discount Amount', 200.01, 0.0, false),
    ('16', 'Rate', -.01, 0.0, false),
    ('17', 'Rate', 0.0, 0.0, true),
    ('18', 'Rate', .01, 0.0, true),
    ('19', 'Price List Rate', -.01, 0.0, false),
    ('20', 'Price List Rate', 0.0, 0.0, true),
    ('21', 'Price List Rate', .01, 0.0, true),
    ('22', 'Discount (%)', -10.0, 0.0, false),
  ]) {
    final id = 'LPR-$n';
    final silent = !ok && what.startsWith('Discount') && value < 0;
    test(
      caseName(
        id,
        n == '22' ? ep : bva,
        ok ? 'V' : 'I',
        'H',
        silent ? 'POS-R8 silent, Q6' : 'POS-R7, R8',
        '$what $value${max > 0 ? ' with Max Discount $max' : ''}',
        '$value',
        ok ? 'applied' : 'refused, line unchanged',
      ),
      () async {
        final db = await seeded();
        final tea = await newItem(db, 'TEA');
        await editItem(db, tea, ItemCompanion(maxDiscount: Value(max)));
        await move(db, receipt, tea, 5, rate: 50);
        await db.openSessionWith({
          await idOf(db, 'mode_of_payment', 'Cash'): 0,
        });
        final app = ProviderContainer(overrides: storeOverrides(db));
        addTearDown(app.dispose);
        app.listen(registerItemsProvider, (_, _) {});
        app.listen(formatsProvider, (_, _) {});
        await app.read(cartProvider.future);
        await app.read(registerItemsProvider.future);
        final cart = app.read(cartProvider.notifier);
        final line = await db.newLine(cart.sale, tea)
          ..priceListRate = 200
          ..rate = 200;
        cart.sale.lines.add(line);
        final applied = switch (what) {
          'Rate' => cart.setPrice(line, rate: value),
          'Discount (%)' => cart.setPrice(line, percentage: value),
          'Discount Amount' => cart.setPrice(line, amount: value),
          _ => cart.setPrice(line, priceListRate: value),
        };
        expect(applied, ok);
        if (!ok) {
          expect(
            (line.priceListRate, line.rate, line.discountPercentage),
            (200, 200, 0),
          );
        }
      },
      skip: runKnown ? null : known[id],
    );
  }

  // ---- TM-KEY: a field left in error must not act on an earlier keystroke --
  // Error guessing from D-2 of the acceptance test.

  /// The register, open, with [scan] adding one SOAP (25.00).
  Future<AppDatabase> selling(WidgetTester tester) async {
    final db = await pumpPos(tester, width: 1200, height: 2000);
    await tester.runAsync(
      () => db.writeSingle(PosSettings.doctype, {
        'allow_discount_change': '1',
        'allow_rate_change': '1',
      }),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    return db;
  }

  screen(
    'KEY-01',
    eg,
    'I',
    'H',
    'POS-R13, Q6',
    'Additional Discount left in error',
    '"5", then "5x", Apply Discount',
    'no discount applied',
    (tester) async {
      await selling(tester);
      await tester.tap(find.text('Add Discount'));
      await settle(tester);
      await tester.enterText(field('Percentage'), '5');
      await tester.enterText(field('Percentage'), '5x');
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Apply Discount'));
      await settle(tester);
      final app = ProviderScope.containerOf(tester.element(find.byType(App)));
      expect(
        app.read(cartProvider).requireValue.additionalDiscountPercentage,
        0,
      );
    },
  );

  // Not a keystroke case: TM-ADD through the screens, to prove that nothing
  // on the way stops what ADD-08 posts.
  screen(
    'ADD-16',
    ep,
    'I',
    'H',
    'POS-R13 silent, Q6',
    'percent above 100, typed at the register',
    '150, Apply Discount, Checkout, Complete Order',
    'refused, no sale',
    (tester) async {
      final db = await selling(tester);
      await tester.tap(find.text('Add Discount'));
      await settle(tester);
      await tester.enterText(field('Percentage'), '150');
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Apply Discount'));
      await settle(tester);
      // The dialog stays and says why, so there is no way on to Checkout.
      expect(find.text('Enter 0 to 100.'), findsOneWidget);
      expect(find.text('Apply Discount').hitTestable(), findsOneWidget);
      final sales = await tester.runAsync(
        () => db.select(db.salesInvoice).get(),
      );
      expect([for (final s in sales!) (s.status, s.grandTotal)], isEmpty);
    },
  );

  screen(
    'KEY-02',
    eg,
    'I',
    'H',
    'POS-R2, Q6',
    'Starting cash left in error',
    '"100", then "100x", Open',
    'refused, register not opened',
    (tester) async {
      final db = await pumpPos(tester);
      await tester.enterText(field('Cash'), '100');
      await tester.enterText(field('Cash'), '100x');
      await settle(tester);
      await tester.tap(find.text('Open'));
      await settle(tester);
      expect(
        await tester.runAsync(() => db.select(db.posOpeningEntry).get()),
        isEmpty,
      );
    },
  );

  screen(
    'KEY-03',
    eg,
    'I',
    'H',
    'POS-R20, Q6',
    'Counted cash left in error',
    '"50", then "50x", Post',
    'refused, register still open',
    (tester) async {
      final db = await selling(tester);
      ProviderScope.containerOf(tester.element(find.byType(App)))
          .read(routerProvider)
          .go('/pos/closing');
      await settle(tester);
      final counted = find.widgetWithText(TextField, 'Counted Cash').first;
      await tester.enterText(counted, '50');
      await tester.enterText(counted, '50x');
      await settle(tester);
      await tester.tap(find.text('Post'));
      await settle(tester);
      // The confirmation, when the page gets that far.
      if (find.text('Post').evaluate().length > 1) {
        await tester.tap(find.text('Post').last);
        await settle(tester);
      }
      expect(
        await tester.runAsync(() => db.select(db.posClosingEntry).get()),
        isEmpty,
      );
    },
  );

  screen(
    'KEY-04',
    eg,
    'I',
    'H',
    'POS-R5, Q6',
    'Cart quantity left in error',
    '"3", then "3x", leave the field',
    'quantity still 1',
    (tester) async {
      await selling(tester);
      await tester.tap(find.textContaining('SOAP').last);
      await settle(tester);
      await tester.enterText(field('Quantity').first, '3');
      await tester.enterText(field('Quantity').first, '3x');
      await settle(tester);
      final app = ProviderScope.containerOf(tester.element(find.byType(App)));
      expect(app.read(cartProvider).requireValue.lines.single.qty, 1);
    },
  );

  // ---- TM-MSG: every refusal has words for the owner (Q6) ------------------

  final l = AppLocalizationsEn();
  const at = '2026-12-09 10:00:00';
  List<Object?> argsOf(Refusal r) => switch (r) {
    Refusal.negativeStock => ['TEA', 'Main Store', 1, 2, at, 'DOC-1'],
    Refusal.negativeBatch => ['B1', 'TEA', 'Main Store', at, 'DOC-1'],
    Refusal.itemUnavailable => ['TEA', 'Main Store', 1, 2],
    Refusal.lineProblem => [1, LineProblem.fraction],
    Refusal.paymentShort || Refusal.refundNotEqual => [10, 5],
    Refusal.returnTooMuch => [1, 2],
    Refusal.returnRate || Refusal.returnEntries => [1],
    _ => const [],
  };
  for (final (i, r) in Refusal.values.indexed) {
    test(
      caseName(
        'MSG-${'${i + 1}'.padLeft(2, '0')}',
        ep,
        'I',
        'H',
        'Q6',
        'refusal ${r.name}',
        r.name,
        'a sentence for the owner',
      ),
      () async {
        final db = await seeded();
        final detail = r == Refusal.stockFrozen ? '2026-12-09' : 'X';
        final words = refusalText(
          l,
          RefusedException(r, detail, argsOf(r)),
          await db.formats(),
        );
        expect(words.split(' ').length, greaterThan(2), reason: words);
      },
    );
  }
  for (final (i, p) in LineProblem.values.indexed) {
    test(
      caseName(
        'MSG-${Refusal.values.length + i + 1}',
        ep,
        'I',
        'H',
        'Q6',
        'line problem ${p.name}',
        p.name,
        'a sentence for the owner',
      ),
      () {
        final words = lineProblemMessage(l, 2, p);
        expect(words, contains('2'), reason: 'names the row');
        expect(words.split(' ').length, greaterThan(2), reason: words);
      },
    );
  }
}
