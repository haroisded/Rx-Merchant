import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';

import '../../features/setup/data/setup_db_test.dart' show philippines;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('stores_test'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// A store file in [dir]; [finished] runs the wizard's seed into it.
  Future<void> store(String id, {String? name}) async {
    final db = AppDatabase(NativeDatabase(storeFile(dir, id)));
    if (name != null) {
      await db.completeSetup(country: philippines, storeName: name, abbr: 'X');
    } else {
      await db.writeSingle(StoreProfile.doctype, {'store_name': 'Half'});
    }
    await db.close();
  }

  group('registry', () {
    test('keeps the stores last opened first, and the app-wide settings', () {
      final r = const Registry()
          .touched('1', DateTime(2026, 1, 1))
          .touched('2', DateTime(2026, 1, 3))
          .touched('3', DateTime(2026, 1, 2))
          .withAppearance(language: 'en', increaseContrast: true);
      expect([for (final s in r.stores) s.id], ['2', '3', '1']);

      // Opening a store again moves it to the front.
      final again = r.touched('1', DateTime(2026, 1, 4));
      expect([for (final s in again.stores) s.id], ['1', '2', '3']);

      writeRegistry(dir, again.without('3'));
      final read = readRegistry(dir);
      expect([for (final s in read.stores) s.id], ['1', '2']);
      expect(read.stores.first.lastOpened, DateTime(2026, 1, 4));
      expect((read.language, read.increaseContrast), ('en', true));
      expect(File('${dir.path}/stores.json.tmp').existsSync(), isFalse);
    });

    test('a missing or damaged registry reads as empty', () {
      expect(readRegistry(dir).stores, isEmpty);
      File('${dir.path}/stores.json').writeAsStringSync('{not json');
      expect(readRegistry(dir).stores, isEmpty);
      File('${dir.path}/stores.json').writeAsStringSync('[]');
      expect(readRegistry(dir).stores, isEmpty);
    });
  });

  group('syncStores', () {
    test(
      'finds a finished store again and deletes an unfinished one',
      () async {
        await store('1', name: 'Cafe 67');
        await store('2');
        final r = syncStores(dir, const Registry());
        expect([for (final s in r.stores) s.id], ['1']);
        expect(storeFile(dir, '1').existsSync(), isTrue);
        expect(storeFile(dir, '2').existsSync(), isFalse);
      },
    );

    test('drops an entry whose file is gone, and never touches the open '
        'store', () async {
      await store('2');
      final r = syncStores(
        dir,
        const Registry().touched('1', DateTime(2026)),
        open: '2',
      );
      expect(r.stores, isEmpty);
      expect(storeFile(dir, '2').existsSync(), isTrue);
    });
  });

  test('a store file that cannot be read is never deleted, and stays '
      'registered', () async {
    storeFile(dir, '3').writeAsStringSync('not a database');
    final r = syncStores(dir, const Registry().touched('3', DateTime(2026)));
    expect(storeFile(dir, '3').existsSync(), isTrue);
    expect([for (final s in r.stores) s.id], ['3']);
  });

  test('nameTaken ignores case, spaces and the store itself', () async {
    await store('1', name: 'Cafe 67');
    final r = const Registry().touched('1', DateTime(2026));
    expect(nameTaken(dir, r, ' CAFE 67 '), isTrue);
    expect(nameTaken(dir, r, 'Cafe 67', except: '1'), isFalse);
    expect(nameTaken(dir, r, 'Bakery'), isFalse);
  });

  test('storeNames reads each store file, lower-cased', () async {
    await store('1', name: 'Cafe 67');
    await store('2', name: 'Pandesal Bakery');
    expect(storeNames(dir, ['1', '2', '9']), {'cafe 67', 'pandesal bakery'});
    expect(storeNameIn(storeFile(dir, '1').path), 'Cafe 67');
  });

  test('two stores are separate files: an item in one is not in the '
      'other', () async {
    await store('1', name: 'A');
    await store('2', name: 'B');
    final a = AppDatabase(NativeDatabase(storeFile(dir, '1')));
    final b = AppDatabase(NativeDatabase(storeFile(dir, '2')));
    addTearDown(a.close);
    addTearDown(b.close);
    await a.customStatement(
      "INSERT INTO item (item_code, item_name, item_group_id, stock_uom_id) "
      "VALUES ('SOAP', 'Soap', 1, 1)",
    );
    Future<int> items(AppDatabase db) async =>
        (await db.select(db.item).get()).length;
    expect((await items(a), await items(b)), (1, 0));
  });

  test('deleteStoreFiles removes the file and its side files', () async {
    await store('1', name: 'A');
    File('${storeFile(dir, '1').path}-wal').writeAsStringSync('');
    deleteStoreFiles(dir, '1');
    expect(dir.listSync(), isEmpty);
  });
}
