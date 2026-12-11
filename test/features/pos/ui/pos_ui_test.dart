import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/features/pos/ui/item_detail.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/setup/data/setup_queries.dart';
import 'package:rx_merchant/features/setup/logic/tax_template.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';

import '../../../core/widgets/pump.dart' show storeOverrides;

import '../../setup/data/setup_db_test.dart' show philippines;
import '../../stock/data/stock_db_test.dart' show idOf, move, newItem;

/// pumpAndSettle that fails after 10 s instead of hanging the run.
Future<void> settle(WidgetTester tester) => tester.pumpAndSettle(
  const Duration(milliseconds: 100),
  EnginePhase.sendSemanticsUpdate,
  const Duration(seconds: 10),
);

/// The app on a store with SOAP (barcode 4800, 20 in stock at 25.00),
/// opened on the Cash Register.
Future<AppDatabase> pumpPos(
  WidgetTester tester, {
  double width = 400,
  double height = 900,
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
  await tester.runAsync(() async {
    await db.completeSetup(
      country: philippines,
      storeName: 'Rx Corner Store',
      abbr: 'RCS',
    );
    final soap = await newItem(db, 'SOAP');
    await db
        .into(db.itemBarcode)
        .insert(ItemBarcodeCompanion.insert(itemId: soap, barcode: '4800'));
    await db.saveItemPrice(
      ItemPriceCompanion.insert(
        itemId: soap,
        priceListId: await idOf(db, 'price_list', 'Standard Prices'),
        priceListRate: 25,
      ),
    );
    await move(db, StockPurpose.materialReceipt, soap, 20, rate: 10);
  });
  await tester.pumpWidget(
    ProviderScope(overrides: storeOverrides(db), child: const App()),
  );
  await settle(tester);
  return db;
}

void main() {
  testWidgets('POS-R1 the register asks for a session, then sells on a '
      'phone: scan, checkout, complete', (tester) async {
    final db = await pumpPos(tester);
    expect(find.text('Open Register'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await settle(tester);

    expect(find.text('Total Quantity: 0.000'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(find.text('Total Quantity: 1.000'), findsOneWidget);
    expect(find.text('Total: ₱\u00a025.00'), findsOneWidget);

    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
    await tester.tap(find.text('Checkout'));
    await settle(tester);
    // Set Grand Total to Default Payment Method: Cash starts at 25.00.
    expect(find.text('Complete Order'), findsOneWidget);
    await tester.tap(find.text('Complete Order'));
    await settle(tester);

    final year = DateTime.now().year;
    expect(find.text('ACC-SINV-$year-00001'), findsOneWidget);
    expect(find.text('New Order'), findsOneWidget);
    // Bug report 4: the summary has Total Quantity, as the cart does.
    expect(find.text('Total Quantity'), findsOneWidget);
    final sold = await tester.runAsync(
      () => db.select(db.salesInvoice).getSingle(),
    );
    expect((sold!.status, sold.grandTotal), ('Paid', 25));
  });

  // Hard Audit finding 3: out of stock was the error colour only.
  testWidgets('stock is in words: "in Stock" and "Out of Stock"', (
    tester,
  ) async {
    final db = await pumpPos(tester);
    await tester.runAsync(() => newItem(db, 'TEA'));
    await tester.tap(find.text('Open'));
    await settle(tester);

    expect(find.text('20.000 in Stock'), findsOneWidget);
    expect(find.text('Out of Stock'), findsOneWidget);
  });

  testWidgets('a small phone at text size 1.3: Complete Order, the number pad '
      'sheet and the receipt buttons need no scrolling', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPos(tester, width: 360, height: 640);
    // The opening is a card in the page's scroll, not a dialog with its own
    // small scroll box.
    expect(find.byType(AlertDialog), findsNothing);
    await tester.ensureVisible(find.text('Wire Transfer'));
    await settle(tester);
    expect(find.text('Wire Transfer').hitTestable(), findsOneWidget);
    await tester.ensureVisible(find.text('Open'));
    await settle(tester);
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
    await tester.tap(find.text('Checkout'));
    await settle(tester);
    expect(find.text('Complete Order').hitTestable(), findsOneWidget);
    // The selected mode shows an icon, not only a colour.
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);

    // A mode's card opens its number pad; typed keys replace the amount.
    Future<void> type(String keys) async {
      await tester.tap(find.text('Cash'));
      await settle(tester);
      expect(find.text('0').hitTestable(), findsOneWidget);
      for (final k in keys.split('')) {
        await tester.tap(find.text(k).hitTestable());
      }
      await settle(tester);
      await tester.tap(find.text('OK'));
      await settle(tester);
    }

    await type('5');
    expect(find.text('₱\u00a05.00'), findsOneWidget);
    await type('25');
    await tester.tap(find.text('Complete Order'));
    await settle(tester);
    expect(find.text('Print Receipt').hitTestable(), findsOneWidget);
    expect(find.text('New Order').hitTestable(), findsOneWidget);
  });

  // Bug report 6 #2: at text size 2.0 the refusal ran behind the pinned
  // Complete Order and could be read only after scrolling.
  testWidgets('at text size 2.0 the cash and card refusal sits above '
      'Complete Order, on screen', (tester) async {
    // Tall: the test font's letters are about twice as wide as Roboto's.
    await pumpPos(tester, height: 1800);
    await tester.ensureVisible(find.text('Open'));
    await settle(tester);
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
    await tester.tap(find.text('Checkout'));
    await settle(tester);
    // Cash starts at 25.00; Credit Card 25.00 as well covers the sale twice.
    await tester.tap(find.text('Credit Card'));
    await settle(tester);
    for (final k in ['2', '5']) {
      await tester.tap(find.text(k).hitTestable());
    }
    await tester.tap(find.text('OK'));
    await settle(tester);

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    final refusal = find.textContaining('Change is given in cash only');
    final complete = find.widgetWithText(FilledButton, 'Complete Order');
    expect(refusal.hitTestable(), findsOneWidget);
    expect(tester.widget<FilledButton>(complete).onPressed, isNull);
    expect(tester.getTopLeft(refusal).dy, greaterThanOrEqualTo(0));
    expect(
      tester.getBottomLeft(refusal).dy,
      lessThanOrEqualTo(tester.getTopLeft(complete).dy),
    );

    // A small phone: no overflow; the message starts on screen and scrolls
    // in at most half the panel.
    tester.view.physicalSize = const Size(360, 640);
    await settle(tester);
    expect(find.byIcon(Icons.error_rounded).hitTestable(), findsOneWidget);
    expect(complete.hitTestable(), findsOneWidget);
  });

  testWidgets('a tablet shows selector, cart and number pad side by side', (
    tester,
  ) async {
    await pumpPos(tester, width: 1280, height: 800);
    await tester.tap(find.text('Open'));
    await settle(tester);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Scan or tap an item to start a sale.'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);

    await tester.tap(find.text('SOAP'));
    await settle(tester);
    expect(find.text('₱\u00a025.00'), findsWidgets);
    expect(find.text('Total Quantity'), findsOneWidget);
  });

  testWidgets('Medium: the item detail opens over the selector, not the cart', (
    tester,
  ) async {
    await pumpPos(tester, width: 700, height: 900);
    await tester.tap(find.text('Open'));
    await settle(tester);
    // The pane beside the cart is too narrow for two cells: the list, whose
    // row shows SOAP as name and code.
    await tester.tap(find.text('SOAP').first);
    await settle(tester);
    final cartLine = find.text('1.000 × ₱\u00a025.00');
    final cartLeft = tester.getTopLeft(cartLine).dx;
    await tester.tap(cartLine);
    await settle(tester);
    expect(find.text('Available Qty'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Available Qty')).dx,
      lessThan(cartLeft),
    );
  });

  /// Opens the register and puts one SOAP in the cart (phone, cart open).
  Future<void> openCartWithSoap(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
  }

  // Hard Audit finding 12: a swiped-away line was gone for good.
  testWidgets('a line swiped away comes back with Undo, same total', (
    tester,
  ) async {
    await pumpPos(tester);
    await openCartWithSoap(tester);
    final line = find.text('1.000 × ₱ 25.00');
    await tester.drag(line, const Offset(-500, 0));
    await settle(tester);
    expect(line, findsNothing);
    expect(find.text('Removed SOAP'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(line, findsOneWidget);
    expect(find.text('₱ 25.00'), findsWidgets);
  });

  // Hard Audit finding 21: the phone's item detail opens at half height
  // and drags up to full.
  testWidgets('a phone opens the item detail at half height; the grabber '
      'drags it to full and a tap brings it back', (tester) async {
    final semantics = tester.ensureSemantics();
    const screen = 900.0;
    await pumpPos(tester, height: screen);
    await openCartWithSoap(tester);
    await tester.tap(find.text('1.000 × ₱ 25.00'));
    await settle(tester);
    final sheet = find.byType(ItemDetail);
    final half = tester.getSize(sheet).height;
    expect(half, lessThan(screen * 0.6));
    await tester.drag(find.bySemanticsLabel('Expand'), const Offset(0, -600));
    await settle(tester);
    expect(tester.getSize(sheet).height, greaterThan(screen * 0.8));
    await tester.tap(find.bySemanticsLabel('Collapse'));
    await settle(tester);
    expect(tester.getSize(sheet).height, half);
    semantics.dispose();
  });

  // Bug report 11 #4 (grace 34): at text size 2.0 the cart line sheet cut
  // "Discount Amount" beside "Discount (%)".
  testWidgets('a phone stacks the two discount fields of a cart line', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPos(tester, height: 1800);
    await tester.ensureVisible(find.text('Open'));
    await settle(tester);
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
    await tester.tap(find.text('1.000 × ₱ 25.00'));
    await settle(tester);
    expect(
      tester.getTopLeft(find.text('Discount Amount')).dy,
      greaterThan(tester.getBottomLeft(find.text('Discount (%)')).dy),
    );
  });

  // Bug report 12 #1: a typed line discount never applied (setPrice threw a
  // CircularDependencyError); above 100% the rate went negative.
  testWidgets('a typed line discount applies; one that makes the rate '
      'negative is refused', (tester) async {
    final db = await pumpPos(tester);
    await tester.runAsync(
      () => db.writeSingle(PosSettings.doctype, {'allow_discount_change': '1'}),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Total Quantity: 1.000'));
    await settle(tester);
    await tester.tap(find.text('1.000 × ₱ 25.00'));
    await settle(tester);
    final percent = find.widgetWithText(TextField, 'Discount (%)');
    final rateIs2250 = find.descendant(
      of: find.widgetWithText(TextField, 'Rate'),
      matching: find.text('22.50'),
    );
    await tester.enterText(percent, '10');
    await settle(tester);
    expect(rateIs2250, findsOneWidget);

    await tester.enterText(percent, '150');
    await settle(tester);
    expect(find.text('Rate cannot be negative.'), findsOneWidget);
    // Back to the rate before the entry, not to one of its keystrokes (D-2).
    expect(rateIs2250, findsNothing);
    expect(
      find.descendant(
        of: find.widgetWithText(TextField, 'Rate'),
        matching: find.text('25.00'),
      ),
      findsOneWidget,
    );
  });

  // UAT D-9: the empty cart kept the defaults from when the register opened.
  testWidgets('POS-R2a a Default tax template made while the cart is empty '
      'applies to the next sale', (tester) async {
    final db = await pumpPos(tester);
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.runAsync(() async {
      final vat = await db
          .into(db.tax)
          .insert(TaxCompanion.insert(name: 'VAT'));
      await db.saveSalesTaxesTemplate(
        SalesTaxesTemplateCompanion.insert(
          title: 'VAT 12%',
          isDefault: const Value(1),
        ),
        [TaxRow(chargeType: ChargeType.onNetTotal, taxId: vat, rate: 12)],
      );
    });
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(find.text('Total: ₱ 28.00'), findsOneWidget);
  });

  // UAT D-1, D-6: a dialog closed on the root navigator told Android that
  // Flutter could not handle Back, so Back left the app instead of reaching
  // the Register's own Back (Recent Orders -> items).
  testWidgets('Back after deleting a draft from Recent Orders returns to the '
      'items, not out of the app', (tester) async {
    final handlesBack = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          handlesBack.add(call.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpPos(tester);
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    Future<void> menu(String item) async {
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await settle(tester);
      await tester.tap(find.text(item));
      await settle(tester);
    }

    await menu('Save as Draft');
    await menu('Recent Orders');
    await tester.tap(find.byTooltip('Delete'));
    await settle(tester);
    await tester.tap(find.text('Delete').last);
    await settle(tester);
    expect(handlesBack.last, isTrue);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Total Quantity: 0.000'), findsOneWidget);
  });

  // UAT D-12: Allow Print for Draft had no effect.
  for (final allow in [true, false]) {
    testWidgets('Recent Orders offers Print for a held draft only when Allow '
        'Print for Draft is ${allow ? 'on' : 'off'}', (tester) async {
      final db = await pumpPos(tester);
      await tester.runAsync(
        () => db.writeSingle(PrintSettings.doctype, {
          'allow_print_for_draft': allow ? '1' : '0',
        }),
      );
      await tester.tap(find.text('Open'));
      await settle(tester);
      await tester.enterText(find.byType(SearchBar), '4800');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester);
      for (final item in ['Save as Draft', 'Recent Orders']) {
        await tester.tap(find.byIcon(Icons.more_horiz_rounded));
        await settle(tester);
        await tester.tap(find.text(item));
        await settle(tester);
      }
      expect(find.byTooltip('Delete'), findsOneWidget);
      expect(
        find.byTooltip('Print Receipt'),
        allow ? findsOneWidget : findsNothing,
      );
    });
  }
}
