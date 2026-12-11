import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';

import '../../setup/data/setup_db_test.dart' show philippines;

/// Lets the grid's real file reads finish, frame by frame.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

void main() {
  late Directory dir;

  /// The app as it starts: no store open (Q8). Entering a store opens
  /// [db], an empty in-memory store, since tests have no documents folder.
  Future<AppDatabase> pumpGrid(
    WidgetTester tester, {
    double width = 400,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          appDirectoryProvider.overrideWith((ref) async => dir),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
    return db;
  }

  /// A finished store, "Cafe 67", in its own file.
  Future<void> cafe(WidgetTester tester) => tester.runAsync(() async {
    final db = AppDatabase(NativeDatabase(storeFile(dir, '1')));
    await db.completeSetup(
      country: philippines,
      storeName: 'Cafe 67',
      abbr: 'C67',
    );
    await db.close();
    writeRegistry(dir, const Registry().touched('1', DateTime.now()));
  });

  setUp(() => dir = Directory.systemTemp.createTempSync('stores_ui_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  testWidgets('the first launch shows the grid with only New Store', (
    tester,
  ) async {
    await pumpGrid(tester);
    await settle(tester);
    expect(find.text('Stores'), findsWidgets);
    expect(find.text('New Store'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a card shows the store, its items and today; a long-press '
      'and More offer its actions', (tester) async {
    await cafe(tester);
    await pumpGrid(tester);
    await settle(tester);
    expect(find.text('Cafe 67'), findsOneWidget);
    expect(find.text('0 Items · ₱ 0.00 today'), findsOneWidget);
    expect(find.text('Opened 1 minute ago'), findsOneWidget);
    // No photo: the initials.
    expect(find.text('C6'), findsOneWidget);

    await tester.longPress(find.text('Cafe 67'));
    await tester.pumpAndSettle();
    for (final action in ['Edit Store', 'Back Up', 'Delete Store']) {
      expect(find.text(action), findsOneWidget);
    }
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Show menu'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Store'), findsOneWidget);
  });

  // UAT D-10: Back with a card's menu open left the app.
  testWidgets("Back closes a store card's menu; the next Back leaves", (
    tester,
  ) async {
    var left = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') left++;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await cafe(tester);
    await pumpGrid(tester);
    await settle(tester);
    await tester.longPress(find.text('Cafe 67'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Store'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Delete Store'), findsNothing);
    expect((find.text('Cafe 67').evaluate().length, left), (1, 0));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(left, 1);
  });

  testWidgets('New Store opens the wizard; Cancel goes back to the grid', (
    tester,
  ) async {
    await pumpGrid(tester);
    await settle(tester);
    await tester.tap(find.text('New Store'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('New Store'), findsOneWidget);
    expect(find.text('Step 1 of 4'), findsNothing);
  });

  testWidgets("Q21 the wizard refuses another store's name, case ignored", (
    tester,
  ) async {
    await cafe(tester);
    await pumpGrid(tester);
    await tester.tap(find.text('New Store'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField).first, 'cafe 67');
    await tester.pump();
    await tester.tap(find.text('Next'));
    await settle(tester);
    expect(
      find.textContaining('A store named cafe 67 already exists'),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 4'), findsOneWidget);
  });

  for (final width in [400.0, 1200.0]) {
    testWidgets('the grid at text size 2.0, ${width}dp wide', (tester) async {
      await cafe(tester);
      await pumpGrid(tester, width: width, textScale: 2);
      await settle(tester);
      expect(find.text('Cafe 67'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
