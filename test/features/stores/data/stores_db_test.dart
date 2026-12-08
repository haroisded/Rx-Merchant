import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/core/numbers/format.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/setup/data/backup.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/stores/data/stores_db.dart';

import '../../dashboard/data/dashboard_db_test.dart' show refund;
import '../../pos/data/pos_db_test.dart' show cart, invoice, paid, receipt;
import '../../setup/data/setup_db_test.dart' show philippines, refused;
import '../../stock/data/stock_db_test.dart' show idOf, move, newItem;

void main() {
  late Directory dir;
  late Directory backups;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('stores_db_test');
    backups = Directory('${dir.path}/backups/1')..createSync(recursive: true);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// Store '1', "Cafe 67", set up in its own file; [body] runs on it open.
  Future<void> cafe([Future<void> Function(AppDatabase db)? body]) async {
    final db = AppDatabase(NativeDatabase(storeFile(dir, '1')));
    await db.completeSetup(
      country: philippines,
      storeName: 'Cafe 67',
      abbr: 'C67',
    );
    await body?.call(db);
    await db.close();
  }

  final entry = (id: '1', lastOpened: DateTime(2026, 12, 8, 9));

  test('a card reads the name, the items and today\'s net sales, in the '
      "store's currency", () async {
    await cafe((db) async {
      final soap = await newItem(db, 'SOAP');
      await newItem(db, 'TOWEL');
      await move(db, receipt, soap, 10, rate: 10);
      await db.openSessionWith({await idOf(db, 'mode_of_payment', 'Cash'): 0});
      final name = await db.submitSale(
        await paid(db, await cart(db, [(soap, 2, 1500)])),
      );
      // One unit back today: the card counts it as the Dashboard does.
      await refund(
        db,
        await invoice(db, name),
        at: toStorage(DateTime.now()),
        net: 1500,
        tax: 0,
        cost: 10,
      );
    });
    final card = (await readSummary(dir, entry, DateTime.now()))!;
    expect((card.name, card.items, card.image), ('Cafe 67', 2, null));
    expect(card.todaySales, '₱ 1,500.00');
    expect(card.lastOpened, entry.lastOpened);
  });

  test('a missing file reads as no card', () async {
    expect(await readSummary(dir, entry, DateTime.now()), isNull);
  });

  test('the cover photo is kept in the store and can be removed', () async {
    await cafe((db) async {
      await saveStoreImage(db, Uint8List.fromList([1, 2, 3]));
      await saveStoreImage(db, Uint8List.fromList([4, 5]));
    });
    expect((await readSummary(dir, entry, DateTime.now()))!.image, [4, 5]);
    final db = AppDatabase(NativeDatabase(storeFile(dir, '1')));
    await saveStoreImage(db, null);
    await db.close();
    expect((await readSummary(dir, entry, DateTime.now()))!.image, isNull);
  });

  group('Delete Store (Q13)', () {
    test('is refused while its register is open', () async {
      await cafe(
        (db) async =>
            db.openSessionWith({await idOf(db, 'mode_of_payment', 'Cash'): 0}),
      );
      await expectLater(
        deleteStore(dir, '1', backUp: true, backupDir: backups),
        refused(Refusal.storeRegisterOpen),
      );
      expect(storeFile(dir, '1').existsSync(), isTrue);
      expect(listBackups(backups), isEmpty);
    });

    test('Back Up First leaves a backup; the file is gone', () async {
      await cafe();
      await deleteStore(dir, '1', backUp: true, backupDir: backups);
      expect(storeFile(dir, '1').existsSync(), isFalse);
      expect(listBackups(backups), hasLength(1));
      // Q13, Q14: the wizard offers it to restore the store.
      final kept = deviceBackups(Directory('${dir.path}/backups')).single;
      expect(kept.store, 'Cafe 67');
    });

    test('Delete Without Backup leaves none', () async {
      await cafe();
      await deleteStore(dir, '1', backUp: false, backupDir: backups);
      expect(storeFile(dir, '1').existsSync(), isFalse);
      expect(listBackups(backups), isEmpty);
    });
  });

  test("the grid's Back Up writes into the store's folder", () async {
    await cafe();
    await backUpStore(dir, '1', backupDir: backups);
    expect(listBackups(backups).single.file.path, contains('C67-backup-'));
  });
}
