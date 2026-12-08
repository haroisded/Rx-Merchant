import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/setup/data/country_info.dart';
import 'package:rx_merchant/features/stores/ui/store_switch.dart';

import 'core/widgets/pump.dart' show storeOverrides;

/// Starts the app on an in-memory database in a window [width] dp wide.
Future<void> pumpApp(
  WidgetTester tester, {
  required double width,
  bool setupComplete = true,
  bool increaseContrast = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  if (setupComplete) {
    await tester.runAsync(
      () => db.writeSingle(SystemSettings.doctype, {'setup_complete': true}),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: storeOverrides(
        db,
        registry: Registry(increaseContrast: increaseContrast),
      ),
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('wizard gate (SET-R1)', () {
    testWidgets('a fresh install shows only the wizard', (tester) async {
      await pumpApp(tester, width: 400, setupComplete: false);

      expect(find.text('Step 1 of 4'), findsOneWidget);
      // A new device can restore instead of setting up (SET-R18).
      expect(find.text('Restore from Backup'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets(
      'SET-B1 Language, Region, Store, Done lands on the Cash Register',
      (tester) async {
        await pumpApp(tester, width: 400, setupComplete: false);

        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        // Region: the device's country (en_US in tests) is preselected; its
        // currency follows, with nothing to pick (D-138).
        expect(find.text('United States'), findsWidgets);
        expect(find.text('USD · US Dollar'), findsOneWidget);
        expect(find.text('Preview'), findsNothing);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'Rx Corner Store');
        await tester.pumpAndSettle();
        expect(find.text('RCS'), findsOneWidget);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open Cash Register'));
        await tester.pumpAndSettle();

        expect(find.text('Step 4 of 4'), findsNothing);
        // Q12: the Register's title is the store, which opens the grid.
        expect(find.widgetWithText(AppBar, 'Rx Corner Store'), findsOneWidget);
        // Q16: finished, so the store is registered.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(StoreTitle)),
        );
        expect(container.read(storesProvider).value!.stores.single.id, 'test');
        expect(find.byType(NavigationBar), findsOneWidget);
      },
    );

    // D-138: only the Philippines and the United States; any other device
    // country starts on the United States.
    for (final (locale, country, currency) in const [
      (Locale('en', 'PH'), 'Philippines', 'PHP · Philippine Peso'),
      (Locale('ja', 'JP'), 'United States', 'USD · US Dollar'),
    ]) {
      testWidgets('the wizard preselects $country on a $locale device', (
        tester,
      ) async {
        tester.platformDispatcher.localeTestValue = locale;
        addTearDown(tester.platformDispatcher.clearLocaleTestValue);
        await pumpApp(tester, width: 400, setupComplete: false);
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
        expect(find.text(currency), findsOneWidget);

        await tester.tap(find.byType(DropdownMenu<CountryInfo>));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(MenuItemButton),
            matching: find.byType(Text),
          ),
          findsNWidgets(2),
        );
      });
    }

    testWidgets('a set-up store never sees the wizard', (tester) async {
      await pumpApp(tester, width: 400);

      expect(find.text('Step 1 of 4'), findsNothing);
      expect(find.byType(StoreTitle), findsOneWidget);
    });

    testWidgets('a set-up store is registered once entered (Q16, Q18); '
        'Switch Store closes it on the grid (Q12)', (tester) async {
      await pumpApp(tester, width: 400);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(StoreTitle)),
      );
      expect(
        [for (final s in container.read(storesProvider).value!.stores) s.id],
        ['test'],
      );

      await tester.tap(find.byType(StoreTitle));
      await tester.pumpAndSettle();
      expect(find.text('New Store'), findsOneWidget);
      expect(container.read(currentStoreProvider), isNull);
    });
  });

  group('Setup destination', () {
    Future<void> openSetup(WidgetTester tester) async {
      await tester.tap(find.text('Setup').last);
      await tester.pumpAndSettle();
    }

    testWidgets('compact: the workspace, then a pushed page', (tester) async {
      await pumpApp(tester, width: 400);
      await openSetup(tester);
      expect(find.text('Store Profile'), findsOneWidget);
      // Every plan's pages are reachable, Printing's too (05-invoices).
      await tester.scrollUntilVisible(find.text('Print Settings'), 200);
      for (final page in ['Stock Settings', 'Print Settings']) {
        expect(
          tester.widget<ListTile>(find.widgetWithText(ListTile, page)).enabled,
          isTrue,
        );
      }

      await tester.scrollUntilVisible(find.text('Payment Method'), -200);
      await tester.tap(find.text('Payment Method'));
      await tester.pumpAndSettle();
      // A large title: the bar holds its expanded and collapsed copies.
      expect(find.widgetWithText(AppBar, 'Payment Method'), findsWidgets);
      expect(find.text('Store Profile'), findsNothing);
    });

    testWidgets('expanded: the workspace stays beside the page', (
      tester,
    ) async {
      await pumpApp(tester, width: 1280);
      await openSetup(tester);
      await tester.tap(find.text('Tax'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Tax'), findsWidgets);
      expect(find.text('Store Profile'), findsOneWidget);
    });

    testWidgets('a settings page saves to singles', (tester) async {
      await pumpApp(tester, width: 400);
      await openSetup(tester);
      await tester.tap(find.text('Store Defaults'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hide Currency Symbol'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Saved'), findsOneWidget);
      final db = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(appDatabaseProvider);
      final stored = await tester.runAsync(
        () => db.readSingle(GlobalDefaults.doctype),
      );
      expect(GlobalDefaults(stored!).hideCurrencySymbol, isTrue);
    });

    // Bug report 11 #2 (olga 22): Global Defaults left open behind the
    // Register missed the lock until reopened. #3: greyed fields say why.
    testWidgets('read-only settings say why; the lock follows a submit', (
      tester,
    ) async {
      await pumpApp(tester, width: 400);
      await openSetup(tester);
      await tester.tap(find.text('System Settings'));
      await tester.pumpAndSettle();
      expect(find.text("From the device's settings."), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Store Defaults'));
      await tester.pumpAndSettle();
      expect(find.text('Set on Store Profile.'), findsOneWidget);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Register'));
      await tester.pumpAndSettle();
      final db = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(appDatabaseProvider);
      await tester.runAsync(
        () => db.customInsert(
          'INSERT INTO stock_entry (purpose, posting_datetime, docstatus) '
          "VALUES ('Material Receipt', '2026-11-16 10:00:00', 1)",
          updates: {db.stockEntry},
        ),
      );
      await openSetup(tester);
      expect(
        find.text('Locked: documents have been posted in this currency.'),
        findsOneWidget,
      );
      expect(find.text('Set on Store Profile.'), findsNothing);
    });

    // D-138, SET-R2: the currency follows the Country, and both lock once a
    // document is posted.
    testWidgets(
      'Store Profile: the Country sets the currency until a posting',
      (tester) async {
        await pumpApp(tester, width: 400);
        final db = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        ).read(appDatabaseProvider);
        await tester.runAsync(
          () => db.writeSingle(StoreProfile.doctype, {
            'store_name': 'Rx Corner Store',
            'country': 'Philippines',
            'default_currency': 'PHP',
          }),
        );
        await openSetup(tester);
        await tester.tap(find.text('Store Profile'));
        await tester.pumpAndSettle();
        expect(find.text('PHP · Philippine Peso'), findsOneWidget);
        expect(find.text('Follows the Country.'), findsOneWidget);

        await tester.tap(find.byType(DropdownMenu<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('United States').last);
        await tester.pumpAndSettle();
        expect(find.text('USD · US Dollar'), findsOneWidget);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('Saved'), findsOneWidget);
        final store = await tester.runAsync(
          () => db.readSingle(StoreProfile.doctype),
        );
        expect(
          (StoreProfile(store!).country, StoreProfile(store).defaultCurrency),
          ('United States', 'USD'),
        );
        final usd = await tester.runAsync(
          () => (db.select(
            db.currency,
          )..where((c) => c.code.equals('USD'))).getSingleOrNull(),
        );
        expect(usd?.symbol, r'$');

        await tester.runAsync(
          () => db.customInsert(
            'INSERT INTO stock_entry (purpose, posting_datetime, docstatus) '
            "VALUES ('Material Receipt', '2026-11-16 10:00:00', 1)",
            updates: {db.stockEntry},
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Locked: documents have been posted in this currency.'),
          findsNWidgets(2),
        );
        expect(
          tester
              .widget<DropdownMenu<String>>(find.byType(DropdownMenu<String>))
              .enabled,
          isFalse,
        );
      },
    );

    // A store set up before D-138 could pick a currency apart from the
    // Country; it keeps that currency until the Country is changed.
    testWidgets('Store Profile keeps an older store currency on Save', (
      tester,
    ) async {
      await pumpApp(tester, width: 400);
      final db = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(appDatabaseProvider);
      await tester.runAsync(
        () => db.writeSingle(StoreProfile.doctype, {
          'store_name': 'Rx Corner Store',
          'country': 'Philippines',
          'default_currency': 'USD',
        }),
      );
      await openSetup(tester);
      await tester.tap(find.text('Store Profile'));
      await tester.pumpAndSettle();
      expect(find.text('USD · US Dollar'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Rx Store');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
      final store = await tester.runAsync(
        () => db.readSingle(StoreProfile.doctype),
      );
      expect(StoreProfile(store!).defaultCurrency, 'USD');
    });

    testWidgets('POS Settings does not save back a mode no longer offered', (
      tester,
    ) async {
      await pumpApp(tester, width: 400);
      final db = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      ).read(appDatabaseProvider);
      // No Mode of Payment exists, so the stored default is not offered.
      await tester.runAsync(
        () => db.writeSingle(PosSettings.doctype, {
          'default_mode_of_payment': 'GCash',
        }),
      );
      await openSetup(tester);
      await tester.tap(find.text('Register Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Saved'), findsOneWidget);
      final stored = await tester.runAsync(
        () => db.readSingle(PosSettings.doctype),
      );
      expect(stored!['default_mode_of_payment'], '');
      expect(PosSettings(stored).defaultModeOfPayment, 'Cash');
    });
  });

  group('adaptive shell', () {
    testWidgets(
      'compact: a NavigationBar with the five destinations in order',
      (tester) async {
        await pumpApp(tester, width: 400);

        final labels = tester
            .widgetList<NavigationDestination>(
              find.byType(NavigationDestination),
            )
            .map((d) => d.label);
        // "Register", not "Cash Register": the long form wraps on a 360dp bar.
        expect(labels, ['Register', 'Invoices', 'Stock', 'Dashboard', 'Setup']);
        expect(find.byType(NavigationRail), findsNothing);
      },
    );

    testWidgets('599dp is still compact', (tester) async {
      await pumpApp(tester, width: 599);

      expect(find.byType(NavigationBar), findsOneWidget);
    });

    // tab-bars.md: "Include tab labels", at every tablet width.
    for (final width in [600.0, 839.0]) {
      testWidgets('${width.toInt()}dp is medium: a rail with labels', (
        tester,
      ) async {
        await pumpApp(tester, width: width);

        final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.labelType, NavigationRailLabelType.all);
        expect(rail.destinations, hasLength(5));
        expect(find.byType(NavigationBar), findsNothing);
      });
    }

    testWidgets('840dp is expanded: a rail with labels', (tester) async {
      await pumpApp(tester, width: 840);

      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.labelType, NavigationRailLabelType.all);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('tapping a destination switches the screen', (tester) async {
      await pumpApp(tester, width: 400);

      await tester.tap(find.text('Stock'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Stock'), findsWidgets);
      expect(find.byType(StoreTitle), findsNothing);
    });

    testWidgets('rotating a tablet keeps the rail and its labels', (
      tester,
    ) async {
      await pumpApp(tester, width: 800);
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).labelType,
        NavigationRailLabelType.all,
      );

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).labelType,
        NavigationRailLabelType.all,
      );
    });
  });

  group('Increase Contrast (System Settings)', () {
    ColorScheme schemeOf(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(NavigationBar))).colorScheme;

    testWidgets('off: the standard theme', (tester) async {
      await pumpApp(tester, width: 400);

      expect(schemeOf(tester), AppTheme.light.colorScheme);
    });

    testWidgets('on: the high-contrast theme', (tester) async {
      await pumpApp(tester, width: 400, increaseContrast: true);

      expect(schemeOf(tester), AppTheme.hcLight.colorScheme);
    });
  });
}
