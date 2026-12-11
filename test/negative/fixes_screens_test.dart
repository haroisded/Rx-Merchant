import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/pos/ui/pos_providers.dart';
import 'package:rx_merchant/features/setup/data/backup.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/stock/logic/stock_documents.dart';
import 'package:rx_merchant/features/stock/ui/serial_batch_editor.dart';
import 'package:rx_merchant/router.dart';

import '../core/widgets/pump.dart' show pumpInApp;
import '../features/pos/ui/pos_ui_test.dart' show pumpPos, settle;
import '../features/setup/data/setup_db_test.dart' show philippines;
import '../features/stock/data/stock_db_test.dart' show idOf, newItem;
import '../features/stock/ui/stock_ui_test.dart' show pumpStock;
import 'support.dart';

// Cases added in the fix session of 2026-12-11, through the screens: models
// TM-KEY, TM-RST, TM-STO and TM-CSV.

/// The file the owner picks; [bytes] null: it cannot be read.
final class _Picked extends PlatformFile {
  _Picked(this.name, this.bytes);

  final List<int>? bytes;

  @override
  final String name;

  @override
  Future<Uint8List> readAsBytes() async => bytes == null
      ? throw const FileSystemException('No space left on device')
      : Uint8List.fromList(bytes!);

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Picker extends FilePickerPlatform {
  _Picker(this.file);

  final PlatformFile file;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => [file];
}

void pick(String name, List<int>? bytes) {
  final before = FilePickerPlatform.instance;
  addTearDown(() => FilePickerPlatform.instance = before);
  FilePickerPlatform.instance = _Picker(_Picked(name, bytes));
}

/// Frames with real time between them, for a database on another isolate:
/// `pumpAndSettle` would wait for a spinner that only real time ends.
Future<void> realTime(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  void screen(
    String id,
    String kind,
    String basis,
    String item,
    String input,
    String expected,
    WidgetTesterCallback body,
  ) => testWidgets(caseName(id, eg, kind, 'H', basis, item, input, expected), (
    tester,
  ) async {
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }
  }, timeout: const Timeout(Duration(seconds: 60)));

  Finder field(String label) =>
      find.widgetWithText(TextField, label).hitTestable();

  ProviderContainer app(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(App)));

  // ---- TM-KEY ---------------------------------------------------------------

  /// The register with one SOAP (25.00, Max Discount 10%) in the cart.
  Future<AppDatabase> selling(WidgetTester tester, double width) async {
    final db = await pumpPos(tester, width: width, height: 2000);
    // In one transaction: a stream refreshed between two writes would wait
    // for the test's own clock.
    await tester.runAsync(
      () => db.transaction(() async {
        await db
            .update(db.item)
            .write(const ItemCompanion(maxDiscount: Value(10)));
        await db.writeSingle(PosSettings.doctype, {
          'allow_discount_change': '1',
          'allow_rate_change': '1',
        });
      }),
    );
    await tester.tap(find.text('Open'));
    await settle(tester);
    await tester.enterText(find.byType(SearchBar), '4800');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    return db;
  }

  (double, double, double) price(WidgetTester tester) {
    final l = app(tester).read(cartProvider).requireValue.lines.single;
    return (l.rate, l.discountPercentage, l.discountAmount);
  }

  screen(
    'KEY-11',
    'I',
    'POS-R8 (D3), D-2',
    'line discount above Max Discount, phone',
    '"1", then "11" with a maximum of 10, Back',
    'the line as it was before typing',
    (tester) async {
      await selling(tester, 400);
      await tester.tap(find.text('Total Quantity: 1.000'));
      await settle(tester);
      // A price that its percentage alone cannot give back.
      final cart = app(tester).read(cartProvider.notifier);
      cart.setPrice(cart.sale.lines.single, rate: 24.37);
      await settle(tester);
      final before = price(tester);
      await tester.tap(find.textContaining('24.37').first);
      await settle(tester);
      await tester.enterText(field('Discount (%)'), '1');
      await settle(tester);
      expect(price(tester).$2, 1);
      await tester.enterText(field('Discount (%)'), '11');
      await settle(tester);
      expect(
        find.text("Discount is above the item's Max Discount (%)."),
        findsOneWidget,
      );
      expect(price(tester), before);
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(price(tester), before);
    },
  );
  screen(
    'KEY-12',
    'I',
    'POS-R8 (D3), NI-04',
    'line discount above Max Discount, number pad',
    'pad: Discount (%), 1, 1 with a maximum of 10',
    'refused with a message, the line as it was',
    (tester) async {
      await selling(tester, 1300);
      await tester.tap(find.textContaining('1.000 ×').first);
      await settle(tester);
      await tester.tap(find.text('Discount (%)').hitTestable().last);
      await settle(tester);
      final one = find.widgetWithText(FilledButton, '1');
      await tester.tap(one);
      await settle(tester);
      expect(price(tester).$2, 1);
      await tester.tap(one);
      await tester.pump();
      expect(
        find.text("Discount is above the item's Max Discount (%)."),
        findsWidgets,
      );
      expect(price(tester), (25, 0, 0));
    },
  );
  screen(
    'KEY-13',
    'I',
    'POS-R2 (Q3 of the fix session)',
    'Starting Cash left in error, another field tapped',
    '"100", then "100x", tap Card, Open',
    'text and error stay, register not opened; opened once corrected',
    (tester) async {
      final db = await pumpPos(tester, height: 1600);
      Future<int> sessions() async =>
          (await tester.runAsync(() => db.select(db.posOpeningEntry).get()))!
              .length;
      await tester.enterText(field('Cash'), '100');
      await tester.enterText(field('Cash'), '100x');
      await settle(tester);
      await tester.tap(find.byType(TextField).last);
      await settle(tester);
      expect(find.text('100x'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await settle(tester);
      expect(find.text('100x'), findsOneWidget);
      expect(await sessions(), 0);
      await tester.enterText(field('Cash'), '100');
      await settle(tester);
      await tester.tap(find.text('Open'));
      await settle(tester);
      expect(await sessions(), 1);
      final rows = await tester.runAsync(
        () => db.select(db.posOpeningEntryDetail).get(),
      );
      expect(rows!.map((r) => r.openingAmount).reduce((a, b) => a + b), 100);
    },
  );
  screen(
    'KEY-14',
    'V',
    'POS-R13 (D2)',
    'a percentage refused, then read as an amount',
    '"15", "150" percent, switch to Amount on a total of 200, Apply',
    '150.00 off, not 15.00',
    (tester) async {
      await selling(tester, 1300);
      final cart = app(tester).read(cartProvider.notifier);
      cart.setQty(cart.sale.lines.single, 8);
      await settle(tester);
      await tester.tap(find.text('Add Discount'));
      await settle(tester);
      await tester.enterText(field('Percentage'), '15');
      await tester.enterText(field('Percentage'), '150');
      await settle(tester);
      expect(find.text('Enter 0 to 100.'), findsOneWidget);
      await tester.tap(find.text('Amount').last);
      await settle(tester);
      expect(find.text('Enter 0 to 100.'), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Apply Discount'));
      await settle(tester);
      final sale = app(tester).read(cartProvider).requireValue;
      expect(
        (sale.additionalDiscountPercentage, sale.discountAmount),
        (0, 150),
      );
    },
  );

  /// The Serial Numbers / Batches editor of a batch item.
  Future<List<SbEntry>> editor(WidgetTester tester) async {
    final entries = [SbEntry(batchNo: 'B1', qty: 2)];
    await tester.binding.setSurfaceSize(null);
    await pumpInApp(
      tester,
      Consumer(
        builder: (context, ref, _) => SerialBatchEditor(
          entries: entries,
          hasSerial: false,
          hasBatch: true,
          incoming: true,
          formats: ref.watch(formatsProvider),
          onChanged: () {},
        ),
      ),
      wrap: (child) => ProviderScope(child: child),
    );
    return entries;
  }

  screen(
    'KEY-15',
    'I',
    'STK-R20 (Q4 of the fix session)',
    'batch quantity left in error',
    '"5", then "5x", Done',
    'the dialog stays, the batch keeps 2',
    (tester) async {
      final entries = await editor(tester);
      await tester.tap(find.text('B1'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Qty'), '5');
      await tester.enterText(field('Qty'), '5x');
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      expect(entries.single.qty, 2);
    },
  );

  screen(
    'SER-22',
    'I',
    'STK-R25, RG-07 (retest on the phone)',
    'range refused inside the row sheet',
    'SN-1::50000000, Create, editor in a bottom sheet',
    'the message shows above the sheet, no serial added',
    (tester) async {
      final entries = <SbEntry>[];
      await tester.binding.setSurfaceSize(null);
      await pumpInApp(
        tester,
        Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => SerialBatchEditor(
                entries: entries,
                hasSerial: true,
                hasBatch: false,
                incoming: true,
                formats: ref.read(formatsProvider),
                onChanged: () {},
              ),
            ),
            child: const Text('Row'),
          ),
        ),
        wrap: (child) => ProviderScope(child: child),
      );
      await tester.tap(find.text('Row'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Serial Numbers from Range'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Range'), 'SN-1::50000000');
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(
        find
            .textContaining('Type a range such as SN-01::10, of at most 1,000')
            .hitTestable(),
        findsOneWidget,
      );
      expect(entries, isEmpty);
    },
  );

  screen(
    'SER-25',
    'I',
    'P-37 (owner 2026-12-11)',
    'a second range past the cap of a line',
    'SN-1::1000, then SN-1001::1001',
    'the second is refused with its message; 1,000 entries stay',
    (tester) async {
      final entries = <SbEntry>[];
      await tester.binding.setSurfaceSize(null);
      await pumpInApp(
        tester,
        Consumer(
          builder: (context, ref, _) => SingleChildScrollView(
            child: SerialBatchEditor(
              entries: entries,
              hasSerial: true,
              hasBatch: false,
              incoming: true,
              formats: ref.read(formatsProvider),
              onChanged: () {},
            ),
          ),
        ),
        wrap: (child) => ProviderScope(child: child),
      );
      for (final range in ['SN-1::1000', 'SN-1001::1001']) {
        await tester.tap(find.text('Create Serial Numbers from Range'));
        await tester.pumpAndSettle();
        await tester.enterText(field('Range'), range);
        await tester.tap(find.text('Create'));
        await tester.pumpAndSettle();
      }
      expect(
        find.textContaining('More than 1,000 serial numbers').hitTestable(),
        findsOneWidget,
      );
      expect(entries, hasLength(1000));
    },
  );

  // ---- RG-17 (D6): a rotation keeps Checkout (TM-PAY) ------------------------------

  screen(
    'PAY-14',
    'I',
    'RG-17 (D6), SCN-16',
    'the phone turned during Checkout',
    'cash typed as 100.00 for 25.00, window 400 -> 1000 wide',
    'Checkout stays, cash 100.00 and change 75.00 kept',
    (tester) async {
      await pumpPos(tester);
      await tester.tap(find.text('Open'));
      await settle(tester);
      await tester.enterText(find.byType(SearchBar), '4800');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester);
      await tester.tap(find.text('Total Quantity: 1.000'));
      await settle(tester);
      await tester.tap(find.text('Checkout'));
      await settle(tester);
      await tester.tap(find.text('Cash'));
      await settle(tester);
      for (final k in '100'.split('')) {
        await tester.tap(find.text(k).hitTestable());
      }
      await settle(tester);
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(find.text('₱ 100.00'), findsWidgets);

      tester.view.physicalSize = const Size(1000, 900);
      await settle(tester);
      expect(find.text('Complete Order'), findsOneWidget);
      expect(find.text('₱ 100.00'), findsWidgets);
      expect(find.text('₱ 75.00'), findsWidgets);
    },
  );

  // ---- TM-CSV: the uploads inside stock forms -------------------------------

  for (final (n, qty) in [('67', 'abc'), ('68', '1e3'), ('69', '-5')]) {
    screen(
      'CSV-$n',
      'I',
      'STK-R27 (Q4 of the fix session)',
      'batch upload with a bad Qty',
      'Qty=$qty',
      'refused by row, the entries as they were',
      (tester) async {
        final entries = await editor(tester);
        pick('b.csv', utf8.encode('Serial Number,Batch,Qty\n,B9,$qty\n'));
        await tester.tap(find.text('Upload'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Row 2:'), findsOneWidget);
        expect((entries.single.batchNo, entries.single.qty), ('B1', 2));
      },
    );
  }
  screen(
    'CSV-70',
    'I',
    'STK-R42 (Q4 of the fix session)',
    'Stock Count upload with a bad Unit Cost',
    'TEA, Main Store, 5, Unit Cost=abc',
    'refused by row, nothing loaded',
    (tester) async {
      await pumpStock(
        tester,
        width: 1200,
        height: 2000,
        before: (db) => newItem(db, 'TEA'),
      );
      app(tester).read(routerProvider).go('/stock/stock-reconciliation/new');
      await settle(tester);
      pick(
        'c.csv',
        utf8.encode(
          'Item Code,Location,Quantity,Unit Cost\nTEA,Main Store,5,abc\n',
        ),
      );
      await tester.tap(find.text('Upload'));
      await settle(tester);
      expect(find.textContaining('Row 2:'), findsOneWidget);
    },
  );

  // ---- TM-RST, TM-STO: on a store in a real file ------------------------------

  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('rx_fix_ui_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
  });
  tearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows still holds a store file the app had open.
    }
  });

  /// The Stores grid with Cafe 67, which has one backup, its database opened
  /// as the app opens it: anew each time the provider is refreshed.
  Future<void> grid(
    WidgetTester tester,
    double width, {
    bool registerOpen = false,
    void Function(File file)? damage,
  }) async {
    tester.view.physicalSize = Size(width, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final db = AppDatabase(NativeDatabase(storeFile(dir, '1')));
      await db.completeSetup(
        country: philippines,
        storeName: 'Cafe 67',
        abbr: 'C67',
      );
      await db.takeBackup(
        dir: Directory('${dir.path}/backups/1')..createSync(recursive: true),
      );
      if (registerOpen) {
        await db.openSessionWith({
          await idOf(db, 'mode_of_payment', 'Cash'): 0,
        });
      }
      await db.close();
      writeRegistry(dir, const Registry().touched('1', DateTime.now()));
      damage?.call(storeFile(dir, '1'));
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDirectoryProvider.overrideWith((ref) async => dir),
          appDatabaseProvider.overrideWith((ref) {
            final id = ref.watch(currentStoreProvider);
            final db = AppDatabase(
              DatabaseConnection(
                id == null
                    ? NativeDatabase.memory()
                    : NativeDatabase.createInBackground(storeFile(dir, id)),
                closeStreamsSynchronously: true,
              ),
              storeId: id,
            );
            ref.onDispose(() => releaseFile(db).ignore());
            return db;
          }),
        ],
        child: const App(),
      ),
    );
    await realTime(tester);
  }

  const notABackup = 'This file is damaged or is not a backup';
  for (final (n, item, width, registerOpen, bytes, message) in [
    ('23', 'register open, phone', 400.0, true, 'x', 'register'),
    ('24', 'register open, tablet', 1300.0, true, 'x', 'register'),
    ('25', 'a text file, phone', 400.0, false, 'hello', notABackup),
    ('26', 'a text file, tablet', 1300.0, false, 'hello', notABackup),
    ('27', 'storage full, phone', 400.0, false, null, "couldn't be completed"),
  ]) {
    screen(
      'RST-$n',
      'I',
      'SET-R18 (D1), D-5',
      'a refused restore: $item',
      'Backups, Restore from File',
      'a message; the Backups page stays',
      (tester) async {
        await grid(tester, width, registerOpen: registerOpen);
        await tester.tap(find.text('Cafe 67'));
        await realTime(tester);
        app(tester).read(routerProvider).go('/setup/backups');
        await realTime(tester);
        pick('b.sqlite', bytes == null ? null : utf8.encode(bytes));
        await tester.tap(find.text('Restore from File'));
        await realTime(tester);
        await tester.tap(find.text('Restore').last);
        await realTime(tester);
        expect(find.textContaining(message), findsOneWidget);
        await tester.tap(find.text('OK'));
        await realTime(tester);
        expect(find.text('Restore from File').hitTestable(), findsOneWidget);
      },
    );
  }

  for (final (n, device, width) in [
    ('28', 'phone', 400.0),
    ('29', 'tablet', 1300.0),
  ]) {
    screen(
      'STO-$n',
      'I',
      'SET-R19 (D1), RG-19',
      "a damaged store's card, $device",
      'tap the card, its backup, Restore',
      'a card with a message; then the store is back',
      (tester) async {
        await grid(
          tester,
          width,
          damage: (f) => f.writeAsStringSync('damaged'),
        );
        expect(find.text('Cafe 67'), findsOneWidget);
        expect(find.textContaining("This store can't be read"), findsOneWidget);
        await tester.longPress(find.text('Cafe 67'));
        await tester.pumpAndSettle();
        expect(find.text('Restore a Backup'), findsOneWidget);
        expect(find.text('Edit Store'), findsNothing);
        await tester.tapAt(Offset.zero);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Cafe 67'));
        await realTime(tester);
        await tester.tap(find.byIcon(Icons.description_rounded));
        await realTime(tester);
        await tester.tap(find.text('Restore').last);
        // The copy is checked on another isolate, in real time.
        for (var i = 0; i < 20 && !damagedCopy(dir, '1').existsSync(); i++) {
          await realTime(tester);
        }
        await realTime(tester);
        expect(find.textContaining("This store can't be read"), findsNothing);
        expect(find.textContaining('0 Items'), findsOneWidget);
        expect(damagedCopy(dir, '1').readAsStringSync(), 'damaged');
      },
    );
  }
}
