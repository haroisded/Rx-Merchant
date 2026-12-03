import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/numbers/format.dart' show toStorage;
import 'package:rx_merchant/core/widgets/status_colors.dart';
import 'package:rx_merchant/features/dashboard/ui/dashboard_charts.dart'
    show BarsChart, ChartCard, axisStep;
import 'package:rx_merchant/features/dashboard/ui/dashboard_screen.dart';
import 'package:rx_merchant/features/dashboard/ui/sales_report_pages.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/l10n/app_localizations.dart';
import 'package:rx_merchant/router.dart';

import '../../pos/data/pos_db_test.dart' show cart, paid, receipt;
import '../../pos/ui/pos_ui_test.dart' show pumpPos, settle;
import '../../setup/data/setup_db_test.dart' show philippines;
import '../../stock/data/stock_db_test.dart' show idOf, move, newItem;

// 04-sales-dashboard section 5: the Dashboard screen.

String _plain(double v) => '$v';

/// The Dashboard on a store with SOAP in stock; [sell] completes one sale
/// of 2 × 25.00 first; [soldYesterday] above 0 adds one sale of 1 × that,
/// posted yesterday.
Future<AppDatabase> pumpDashboard(
  WidgetTester tester, {
  double width = 400,
  bool sell = true,
  double soldYesterday = 0,
  double target = 0,
  Widget home = const DashboardScreen(),
}) async {
  tester.view.physicalSize = Size(width, 1600);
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
      language: 'en',
      country: philippines,
      currencyOf: philippines,
      storeName: 'Rx Corner Store',
      abbr: 'RCS',
    );
    await db.writeSingle(StoreProfile.doctype, {
      'monthly_sales_target': target,
    });
    final soap = await newItem(db, 'SOAP');
    await move(db, receipt, soap, 20, rate: 10);
    if (sell) {
      await db.openSessionWith({await idOf(db, 'mode_of_payment', 'Cash'): 0});
      await db.submitSale(await paid(db, await cart(db, [(soap, 2, 25)])));
    }
    if (soldYesterday > 0) {
      final name = await db.submitSale(
        await paid(db, await cart(db, [(soap, 1, soldYesterday)])),
      );
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await (db.update(
        db.salesInvoice,
      )..where((s) => s.name.equals(name))).write(
        SalesInvoiceCompanion(postingDatetime: Value(toStorage(yesterday))),
      );
    }
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await settle(tester);
  return db;
}

void main() {
  testWidgets('no sale yet: one card pointing to the Cash Register', (
    tester,
  ) async {
    await pumpDashboard(tester, sell: false);
    expect(
      find.text('Complete your first sale to see your dashboard'),
      findsOneWidget,
    );
    expect(find.text('Open Cash Register'), findsOneWidget);
  });

  testWidgets('phone: cards 2 per row; no target, a link to set one', (
    tester,
  ) async {
    await pumpDashboard(tester);
    expect(find.text('₱\u00a050.00'), findsWidgets);
    final net = tester.getTopLeft(find.text('Net Sales'));
    final invoices = tester.getTopLeft(find.text('Invoices'));
    final average = tester.getTopLeft(find.text('Average Sale'));
    expect(invoices.dy, net.dy);
    expect(average.dy, greaterThan(net.dy));
    // DSH-A13: target 0, no goal card.
    expect(find.text('Set a Monthly Sales Target'), findsOneWidget);
    expect(find.text('Achievement'), findsNothing);
    expect(find.text('Sales Trend'), findsOneWidget);
  });

  // Hard Audit finding 2: the direction was an arrow and a colour only.
  testWidgets('a change shows its direction in the text and to TalkBack', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    // Net Sales 50.00 today against 25.00 yesterday.
    await pumpDashboard(tester, soldYesterday: 25);
    expect(find.text('+100.0%'), findsWidgets);
    // The card is one button: TalkBack reads the change inside its label.
    expect(
      find.bySemanticsLabel(RegExp('Up 100.0% from the previous period')),
      findsWidgets,
    );
    semantics.dispose();
  });

  testWidgets('phone at text size 2.0: one card per row', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDashboard(tester, width: 360);
    final net = tester.getTopLeft(find.text('Net Sales'));
    final invoices = tester.getTopLeft(find.text('Invoices'));
    expect(invoices.dx, net.dx);
    expect(invoices.dy, greaterThan(net.dy));
  });

  // Bug report 7 #6 (felipe 25, deuteranopia): Value / Quantity showed the
  // choice by a grey fill only.
  testWidgets('the Value / Quantity toggle marks its choice with a check; '
      'no overflow at text size 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDashboard(tester, width: 360);
    await tester.scrollUntilVisible(
      find.byType(SegmentedButton<bool>),
      300,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(SegmentedButton<bool>).first,
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });

  // Bug report 8 #2 (felipe 22, 23): "✓ Quantity" was wider than "✓ Value",
  // so the toggle dropped under the title and the chart jumped.
  testWidgets('the Value / Quantity toggle keeps its size and place', (
    tester,
  ) async {
    await pumpDashboard(tester, width: 360);
    final toggle = find.byType(SegmentedButton<bool>).first;
    await tester.scrollUntilVisible(
      toggle,
      300,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await settle(tester);
    final before = tester.getRect(toggle);
    await tester.tap(
      find.descendant(of: toggle, matching: find.text('Quantity')),
    );
    await settle(tester);
    expect(tester.getRect(toggle), before);
  });

  testWidgets('tablet: cards 4 per row; the goal card with its progress', (
    tester,
  ) async {
    await pumpDashboard(tester, width: 1280, target: 200);
    final net = tester.getTopLeft(find.text('Net Sales'));
    expect(tester.getTopLeft(find.text('Gross Profit').first).dy, net.dy);
    // DSH-A11 shape: 50 of 200 is 25.0%.
    expect(find.text('Achievement'), findsOneWidget);
    expect(find.text('25.0%'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  // Hard Audit finding 8: four figures on top, the other four under More.
  testWidgets('four figures on top; More shows the other four', (tester) async {
    await pumpDashboard(tester, width: 1280);
    for (final f in ['Net Sales', 'Invoices', 'Average Sale']) {
      expect(find.text(f), findsOneWidget);
    }
    expect(find.text('Items Sold'), findsNothing);
    expect(find.text('Stock Value'), findsNothing);
    await tester.tap(find.text('More'));
    await settle(tester);
    for (final f in ['Items Sold', 'Taxes', 'Refunds', 'Stock Value']) {
      expect(find.text(f), findsWidgets);
    }
  });

  // Hard Audit finding 19: the table was behind a tap on the title, in a
  // dialog.
  testWidgets('Show as Table shows the rows in the card; a row opens what '
      'its bar opens', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ChartCard(
              title: 'Top Items',
              rows: const [('SOAP', '50.00'), ('RICE', '20.00')],
              chart: const SizedBox(key: Key('chart')),
              onRowTap: tapped.add,
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('chart')), findsOneWidget);
    expect(find.text('RICE'), findsNothing);
    await tester.tap(find.text('Show as Table'));
    await tester.pump();
    expect(find.byKey(const Key('chart')), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    await tester.tap(find.text('RICE'));
    expect(tapped, [1]);
    await tester.tap(find.text('Show as Chart'));
    await tester.pump();
    expect(find.byKey(const Key('chart')), findsOneWidget);
  });

  test('axisStep: the axis top is a labelled step at or above the value', () {
    // 19.98 (bug report 3): steps of 5, top 20, not 15.
    expect(axisStep(0, 19.98), 5);
    expect((19.98 / axisStep(0, 19.98)).ceil() * 5, 20);
    expect(axisStep(0, 10), 5);
    expect(axisStep(0, 1234), 500);
    expect(axisStep(-30, 90), 50);
    // Returns only (a negative bar): a few steps, not 1500 of 1.
    expect(axisStep(-1500, 0), 500);
    expect(axisStep(0, 0), 1);
    // Bug report 4: a top quantity of 1 gives 0 and 1, not 0, 0.5, 1
    // (printed "0 1 1" in a Number Format without decimals).
    expect(axisStep(0, 1), 1);
    expect(axisStep(0, 3), 1);
  });

  testWidgets('a negative bar (returns outweigh sales): the axis goes below '
      'zero in labelled round steps', (tester) async {
    // Bug report 4 #3: no tester reached this path.
    await pumpDashboard(
      tester,
      sell: false,
      home: const Scaffold(
        body: SizedBox(
          height: 240,
          child: BarsChart(
            bars: [
              (id: 1, label: 'SOAP', value: -1500),
              (id: 2, label: 'TEA', value: 600),
            ],
            color: Colors.blue,
            format: _plain,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    for (final label in ['-2,000', '-1,000', '0', '1,000']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });

  testWidgets('tablet without a target: the link above, Sales Trend below', (
    tester,
  ) async {
    await pumpDashboard(tester, width: 1280);
    expect(
      tester.getTopLeft(find.text('Sales Trend')).dy,
      greaterThan(
        tester.getBottomLeft(find.text('Set a Monthly Sales Target')).dy,
      ),
    );
  });

  testWidgets('DSH-R12 a new sale shows without a refresh', (tester) async {
    final db = await pumpDashboard(tester);
    expect(find.text('₱\u00a0100.00'), findsNothing);
    await tester.runAsync(() async {
      final soap = (await db.select(db.item).getSingle()).id;
      await db.submitSale(await paid(db, await cart(db, [(soap, 2, 25)])));
    });
    await settle(tester);
    expect(find.text('₱\u00a0100.00'), findsWidgets);
  });

  testWidgets('DSH-R7 on a phone Sales Analytics shows the Total first; '
      'Gross Profit adds its check column', (tester) async {
    await pumpDashboard(
      tester,
      home: salesReportPage('sales-analytics', const {})!,
    );
    // The header's Total is the second column.
    final item = tester.getTopLeft(find.text('Item'));
    final header = [
      for (final e in find.byType(Text).evaluate())
        if (tester.getTopLeft(find.byWidget(e.widget)) case final at
            when at.dy == item.dy)
          (at.dx, (e.widget as Text).data),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    expect(header.take(2).map((h) => h.$2), ['Item', 'Total']);
    expect(find.text('● SOAP'), findsOneWidget);
    expect(find.text('₱\u00a050.00'), findsWidgets);

    await pumpDashboard(
      tester,
      width: 1280,
      home: salesReportPage('gross-profit', const {})!,
    );
    expect(find.text('Average Selling Rate'), findsOneWidget);
    expect(find.text('Cost Warning'), findsOneWidget);
    // 50 sold at a cost of 20: 60.0%, in the row and the totals row.
    expect(find.text('60.0%'), findsNWidgets(2));
  });

  testWidgets('P-22 a Sales Analytics line keeps its colour when another '
      'is dropped', (tester) async {
    final db = await pumpDashboard(
      tester,
      width: 1280,
      home: salesReportPage('sales-analytics', const {})!,
    );
    await tester.runAsync(() async {
      final tape = await newItem(db, 'TAPE');
      await move(db, receipt, tape, 5, rate: 10);
      await db.submitSale(await paid(db, await cart(db, [(tape, 1, 30)])));
    });
    await settle(tester);
    Color? dot(String name) => tester
        .widget<Icon>(
          find.descendant(
            of: find.ancestor(of: find.text(name), matching: find.byType(Row)),
            matching: find.byType(Icon),
          ),
        )
        .color;
    // TAPE is picked after SOAP, so it takes the second colour, and keeps it
    // when SOAP is dropped.
    await tester.tap(find.text('TAPE').first);
    await settle(tester);
    final second = chartColors(tester.element(find.byType(Scaffold).first))[1];
    expect(dot('TAPE'), second);
    await tester.tap(find.text('● SOAP'));
    await settle(tester);
    expect(dot('TAPE'), second);
  });

  testWidgets('P-21 Gross Profit explains the Cost Warning only when a row '
      'has one', (tester) async {
    const note =
        'Rows with a cost warning have no buying rate or unit cost, so '
        'their gross profit is too high.';
    final db = await pumpDashboard(
      tester,
      width: 1280,
      home: salesReportPage('gross-profit', const {})!,
    );
    expect(find.text(note), findsNothing);
    await tester.runAsync(() async {
      final free = await newItem(db, 'FREE', allowNegative: true);
      await db.submitSale(await paid(db, await cart(db, [(free, 1, 10)])));
    });
    await settle(tester);
    expect(find.text(note), findsOneWidget);
    expect(find.text('No buying rate or unit cost.'), findsOneWidget);
  });

  // Bug report 11 #1 (kenji 28, lucia 34): a report left open behind another
  // tab missed a sale made in the Register until it was reopened.
  for (final (location, tab) in [
    ('/dashboard/item-wise-sales', 'Dashboard'),
    ('/stock/stock-ledger', 'Stock'),
  ]) {
    testWidgets('$location left open behind the Register shows a later sale', (
      tester,
    ) async {
      await pumpPos(tester);
      await tester.tap(find.text('Open'));
      await settle(tester);
      Future<void> sell() async {
        await tester.enterText(find.byType(SearchBar), '4800');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await settle(tester);
        await tester.tap(find.text('Total Quantity: 1.000'));
        await settle(tester);
        await tester.tap(find.text('Checkout'));
        await settle(tester);
        await tester.tap(find.text('Complete Order'));
        await settle(tester);
        await tester.tap(find.text('New Order'));
        await settle(tester);
      }

      await sell();
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)))
          .read(routerProvider)
          .go(location);
      await settle(tester);
      expect(find.textContaining('-00001'), findsWidgets);
      expect(find.textContaining('-00002'), findsNothing);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Register'));
      await settle(tester);
      await sell();
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await settle(tester);
      expect(find.textContaining('-00002'), findsWidgets);
    });
  }
}
