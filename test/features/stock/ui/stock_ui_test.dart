import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';

import '../../pos/ui/pos_ui_test.dart' show settle;
import '../data/stock_db_test.dart' show idOf, move, newItem;

import '../../setup/data/setup_db_test.dart' show philippines;

/// The app on a store that went through the wizard, opened on Stock.
Future<AppDatabase> pumpStock(
  WidgetTester tester, {
  double width = 400,
  double height = 900,
  Future<void> Function(AppDatabase db)? before,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  await tester.runAsync(
    () => db.completeSetup(
      language: 'en',
      country: philippines,
      currencyOf: philippines,
      storeName: 'Rx Corner Store',
      abbr: 'RCS',
    ),
  );
  if (before != null) await tester.runAsync(() => before(db));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Stock').last);
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('Stock home groups; an empty Item list offers add and import', (
    tester,
  ) async {
    await pumpStock(tester);
    expect(find.text('Items and Pricing'), findsOneWidget);
    expect(find.text('Stock Transactions'), findsOneWidget);
    // Serial No and Batch appear only once Stock Settings enables them.
    expect(find.text('Serial No and Batch'), findsNothing);

    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    expect(find.text('Add Item'), findsOneWidget);
    expect(find.text('Import items'), findsOneWidget);
  });

  testWidgets('the Item list row grows with text size 2.0: price and stock '
      'quantity readable, no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpStock(
      tester,
      width: 360,
      before: (db) async {
        final tea = await newItem(db, 'TEA1');
        await db.saveItemPrice(
          ItemPriceCompanion.insert(
            itemId: tea,
            priceListId: await idOf(db, 'price_list', 'Standard Selling'),
            priceListRate: 10,
          ),
        );
        await move(db, StockPurpose.materialReceipt, tea, 8, rate: 4);
      },
    );
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('₱\u00a010.00'), findsOneWidget);
    expect(find.textContaining('8.000'), findsOneWidget);
  });

  testWidgets('a tablet: the new item beside the Item list has one Back', (
    tester,
  ) async {
    // Bug report 4: the list pane and the form both showed Back.
    await pumpStock(tester, width: 1280);
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    expect(find.text('New Item'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('Setup keeps its scroll position after Back from a page', (
    tester,
  ) async {
    // Bug report 4 (olga 23-25): Setup was back at the top.
    await pumpStock(tester, height: 700);
    await tester.tap(find.text('Setup').last);
    await settle(tester);
    final list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, -600));
    await settle(tester);
    final before = tester.state<ScrollableState>(list).position.pixels;
    expect(before, greaterThan(0));
    await tester.tap(find.text('Stock Settings'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      before,
    );
  });

  testWidgets('a new item saves with its name pre-filled from the code', (
    tester,
  ) async {
    final db = await pumpStock(tester);
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item Code *'),
      'SOAP',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final item = await tester.runAsync(() => db.select(db.item).getSingle());
    expect(item!.itemCode, 'SOAP');
    expect(item.itemName, 'SOAP');
  });

  testWidgets('a new item: bad numbers stop Save; Back asks before '
      'discarding (P-10)', (tester) async {
    final db = await pumpStock(tester);
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item Code *'),
      'SOAP',
    );
    final opening = find.widgetWithText(TextFormField, 'Opening Stock');
    Future<void> saveAndExpect(String message) async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining(message), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    // A field error stops Save with a banner, not a dialog (S2, Q9).
    Future<void> saveRefused() async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Fix 1 field to save.'), findsOneWidget);
      expect(find.text('Cannot save'), findsNothing);
    }

    // A negative Opening Stock: the error shows under the field.
    await tester.enterText(opening, '-5');
    await tester.pump();
    expect(find.text('Opening Stock cannot be negative.'), findsOneWidget);
    await saveRefused();

    await tester.enterText(opening, 'abc-5');
    await tester.pump();
    // The error names the Number Format's decimal mark.
    expect(
      find.text('Not a number, or too large. Use "." for decimals.'),
      findsOneWidget,
    );
    await saveRefused();
    // Still refused from another tab: the Details tab stays built.
    await tester.ensureVisible(find.text('Sales'));
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    await saveRefused();
    await tester.ensureVisible(find.text('Details'));
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    await tester.enterText(opening, '5');
    await saveAndExpect('Opening Stock needs a Valuation Rate above zero.');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Valuation Rate'),
      '2',
    );
    await tester.ensureVisible(find.text('Sales'));
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Max Discount (%)'),
      '500',
    );
    // The range error shows under the field, and stops Save.
    await tester.pump();
    expect(
      find.text('Max Discount (%) must be between 0 and 100.'),
      findsOneWidget,
    );
    await saveRefused();
    expect(await tester.runAsync(() => db.select(db.item).get()), isEmpty);
    // Bug report 5 #2: emptied, Max Discount reads as 0, with no error.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Max Discount (%)'),
      '',
    );
    await tester.pump();
    expect(find.textContaining('Max Discount (%) must be'), findsNothing);
    expect(find.textContaining('Not a number'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tester.tap(find.text('Discard Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Add Item'), findsOneWidget);
    expect(await tester.runAsync(() => db.select(db.item).get()), isEmpty);
  });

  // Bug report 7 #6 (mehmet 16, 19): the error was on Sales, the dialog
  // showed over Details. As ERPNext's scroll_to_field, Save opens its tab.
  testWidgets('Save opens the tab that holds the field in error', (
    tester,
  ) async {
    await pumpStock(tester);
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item Code *'),
      'SOAP',
    );
    await tester.ensureVisible(find.text('Sales'));
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Max Discount (%)'),
      '500',
    );
    await tester.ensureVisible(find.text('Details'));
    await tester.tap(find.text('Details'));
    await tester.pumpAndSettle();
    int tab() =>
        DefaultTabController.of(tester.element(find.byType(TabBarView))).index;
    expect(tab(), 0);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    expect(tab(), 3);
    expect(
      find.text('Max Discount (%) must be between 0 and 100.').hitTestable(),
      findsOneWidget,
    );
  });

  // Bug report 7 #4 (anna 18): three segments broke "Materi/al Receipt" at
  // text size 1.3; a dropdown, like ERPNext's Stock Entry Type.
  testWidgets('Stock Entry: the purpose is a dropdown', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpStock(tester, width: 360);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await settle(tester);
    await tester.tap(find.text('Stock Entry'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add Stock Entry'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(SegmentedButton<StockPurpose>), findsNothing);
    expect(find.text('Default Target Warehouse'), findsOneWidget);
    expect(find.text('Default Source Warehouse'), findsNothing);

    await tester.tap(find.byType(DropdownMenu<StockPurpose>));
    await settle(tester);
    await tester.tap(find.text('Material Issue').last);
    await settle(tester);
    expect(find.text('Default Source Warehouse'), findsOneWidget);
    expect(find.text('Default Target Warehouse'), findsNothing);
  });

  // Bug report 7 #2 (mehmet 30-35): Qty -5 passed Done and was refused only
  // at Submit. Now under the field, as Opening Stock -5 (D-88).
  Future<void> newRow(WidgetTester tester, String document) async {
    await pumpStock(tester);
    await tester.tap(find.text(document));
    await settle(tester);
    await tester.tap(find.byTooltip('Add $document'));
    await settle(tester);
    await tester.ensureVisible(find.text('Add Row').first);
    await tester.tap(find.text('Add Row').first);
    await settle(tester);
  }

  testWidgets('a Stock Entry row refuses a quantity of zero or less', (
    tester,
  ) async {
    await newRow(tester, 'Stock Entry');
    final qty = find.widgetWithText(TextFormField, 'Qty *');
    await tester.enterText(qty, '-5');
    await tester.pump();
    expect(find.text('Quantity must be above zero.'), findsOneWidget);
    // Bug report 8 #4 (lucia 33): no stock quantity for a refused Qty.
    expect(find.textContaining('Qty as per Stock UOM'), findsNothing);
    await tester.enterText(qty, '0');
    await tester.pump();
    expect(find.text('Quantity must be above zero.'), findsOneWidget);
    await tester.enterText(qty, '2');
    await tester.pump();
    expect(find.text('Quantity must be above zero.'), findsNothing);
    expect(find.textContaining('Qty as per Stock UOM'), findsOneWidget);
  });

  testWidgets('a Stock Reconciliation row refuses a negative quantity', (
    tester,
  ) async {
    await newRow(tester, 'Stock Reconciliation');
    final qty = find.widgetWithText(TextFormField, 'Quantity');
    await tester.enterText(qty, '-1');
    await tester.pump();
    expect(find.text('Quantity must be above zero.'), findsOneWidget);
    // A count of zero is allowed (STK-R42).
    await tester.enterText(qty, '0');
    await tester.pump();
    expect(find.text('Quantity must be above zero.'), findsNothing);
  });

  testWidgets('a settings page that stays after Save leaves without asking', (
    tester,
  ) async {
    await pumpStock(tester);
    await tester.tap(find.text('Setup').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Store Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Rx Corner Shop');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsNothing);
    expect(find.text('Store Profile'), findsOneWidget);
  });

  testWidgets('STK-R12 the Stock destination shows the low-stock count', (
    tester,
  ) async {
    await pumpStock(
      tester,
      before: (db) async {
        final group = await (db.select(
          db.itemGroup,
        )..where((g) => g.name.equals('Products'))).getSingle();
        final nos = await (db.select(
          db.uom,
        )..where((u) => u.name.equals('Nos'))).getSingle();
        final stores = await (db.select(
          db.warehouse,
        )..where((w) => w.name.equals('Stores'))).getSingle();
        final id = await db
            .into(db.item)
            .insert(
              ItemCompanion.insert(
                itemCode: 'GAUZE',
                itemName: 'Gauze',
                itemGroupId: group.id,
                stockUomId: nos.id,
              ),
            );
        await db
            .into(db.itemReorder)
            .insert(
              ItemReorderCompanion.insert(
                itemId: id,
                warehouseId: stores.id,
                warehouseReorderLevel: const Value(5),
              ),
            );
      },
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byType(Badge),
      ),
      findsOneWidget,
    );
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('Stock Ledger lists an entry under a totals row', (tester) async {
    await pumpStock(
      tester,
      height: 2000,
      before: (db) async {
        final apple = await newItem(db, 'APPLE');
        await move(
          db,
          StockPurpose.materialReceipt,
          apple,
          10,
          rate: 2,
          day: '2026-11-16',
        );
      },
    );
    await tester.tap(find.text('Stock Ledger'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('APPLE'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
  });

  // Bug report 9 #1 (ravi 38-39): opened from a Stock Entry, the ledger's
  // Voucher # applied only on Enter, so clearing it changed nothing.
  testWidgets('a cleared Voucher # shows every entry again', (tester) async {
    late String voucher;
    await pumpStock(
      tester,
      height: 2000,
      before: (db) async {
        final apple = await move(
          db,
          StockPurpose.materialReceipt,
          await newItem(db, 'APPLE'),
          10,
          rate: 2,
          day: '2026-11-16',
        );
        voucher = (await (db.select(
          db.stockEntry,
        )..where((e) => e.id.equals(apple))).getSingle()).name!;
        await move(
          db,
          StockPurpose.materialReceipt,
          await newItem(db, 'BANANA'),
          5,
          rate: 2,
          day: '2026-11-16',
        );
      },
    );
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/stock/stock-ledger?voucher=$voucher');
    await tester.pumpAndSettle();
    expect(find.text('APPLE'), findsOneWidget);
    expect(find.text('BANANA'), findsNothing);

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Voucher #'), '');
    await tester.pumpAndSettle();
    expect(find.text('BANANA'), findsOneWidget);
  });

  // Bug report 10 #2 (lucia 45): a report kept open by its tab missed a sale
  // made afterwards until it was reopened.
  testWidgets('an open Stock Ledger shows an entry made afterwards', (
    tester,
  ) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final db = await pumpStock(
      tester,
      height: 2000,
      before: (db) async => move(
        db,
        StockPurpose.materialReceipt,
        await newItem(db, 'APPLE'),
        10,
        rate: 2,
        day: today,
      ),
    );
    await tester.tap(find.text('Stock Ledger'));
    await tester.pumpAndSettle();
    expect(find.text('BANANA'), findsNothing);

    // One transaction: stream re-queries from the test zone would otherwise
    // queue between its writes and never run inside runAsync.
    await tester.runAsync(
      () => db.transaction(
        () async => move(
          db,
          StockPurpose.materialReceipt,
          await newItem(db, 'BANANA'),
          5,
          rate: 2,
          day: today,
        ),
      ),
    );
    await settle(tester);
    expect(find.text('BANANA'), findsOneWidget);
  });

  // Bug report 10 #3 (grace 20): at text size 2.0 the status chip, the
  // Stock Ledger icon and Cancel left the app bar no room for the title.
  testWidgets('a submitted Stock Entry keeps its title at text size 2.0', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late int id;
    final db = await pumpStock(
      tester,
      width: 412,
      before: (db) async => id = await move(
        db,
        StockPurpose.materialReceipt,
        await newItem(db, 'APPLE'),
        10,
        rate: 2,
      ),
    );
    final name = (await tester.runAsync(
      () =>
          (db.select(db.stockEntry)..where((e) => e.id.equals(id))).getSingle(),
    ))!.name!;
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/stock/stock-entry/$id');
    await settle(tester);
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text(name),
    );
    // More than a 48 dp icon: the name is readable, if cut short.
    expect(tester.getSize(title).width, greaterThan(48));
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Submitted'),
      ),
      findsNothing,
    );
    expect(find.text('Submitted'), findsOneWidget);
  });

  // Bug report 10 #4 (anna 22-23): after a refused Done, "This field is
  // mandatory." stayed under a filled Description until Done again.
  testWidgets('a refused row clears a field error once the field is filled', (
    tester,
  ) async {
    await pumpStock(tester);
    await tester.tap(find.text('Stock Entry'));
    await settle(tester);
    await tester.tap(find.byTooltip('Add Stock Entry'));
    await settle(tester);
    await tester.ensureVisible(find.text('Add Row').last);
    await tester.tap(find.text('Add Row').last);
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    expect(find.text('This field is mandatory.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description *'),
      'Freight',
    );
    await tester.pump();
    expect(find.text('This field is mandatory.'), findsNothing);
  });

  // The same after a refused Save, on every form (bug report 10 #4).
  testWidgets('a refused Save clears a field error once the field is filled', (
    tester,
  ) async {
    await pumpStock(tester);
    await tester.tap(find.text('Setup').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Store Profile'));
    await tester.pumpAndSettle();
    final name = find.byType(TextFormField).first;
    await tester.enterText(name, '');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    expect(find.text('This field is mandatory.'), findsOneWidget);

    await tester.enterText(name, 'Rx Corner Shop');
    await tester.pump();
    expect(find.text('This field is mandatory.'), findsNothing);
  });

  // Bug report 9 #2 (layla 16): this sheet greyed Done on a typed value;
  // Done now waits only for the pickers and checks the fields on tap.
  testWidgets('an extra unit with Conversion Factor 0 is refused on Done', (
    tester,
  ) async {
    await pumpStock(tester);
    await tester.tap(find.text('Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Row').first);
    await tester.tap(find.text('Add Row').first);
    await settle(tester);
    await tester.tap(find.byType(DropdownMenu<int>).last);
    await settle(tester);
    await tester.tap(find.text('Box').last);
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Conversion Factor *'),
      '0',
    );
    await tester.pump();
    expect(find.text('Conversion Factor must be above zero.'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    expect(find.text('Cannot save'), findsNothing);
  });
}
