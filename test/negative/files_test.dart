import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/features/pos/data/pos_db.dart';
import 'package:rx_merchant/features/setup/data/backup.dart';
import 'package:rx_merchant/features/setup/data/data_import_db.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/data/seed.dart';
import 'package:rx_merchant/features/setup/logic/data_import.dart';
import 'package:rx_merchant/features/stock/data/stock_masters.dart';
import 'package:rx_merchant/features/stores/data/stores_db.dart';
import 'package:sqlite3/sqlite3.dart';

import '../features/pos/data/pos_db_test.dart' show receipt;
import '../features/setup/data/setup_db_test.dart' show philippines, seeded;
import '../features/stock/data/stock_db_test.dart' show idOf, move, newItem;
import 'support.dart';

// Models TM-CSV, TM-RST and TM-STO (02-test-models.md): what a CSV import, a
// restore and the Stores grid refuse.

void main() {
  // ---- TM-CSV: one data row ------------------------------------------------

  /// Checks and imports [row] the way the Data Import page does: the import
  /// runs only when no row has a problem (SET-R16). The store has TEA, in
  /// stock, with a price and barcode 4800.
  void csv(
    String n,
    String tech,
    String basis,
    String item,
    ImportRecordType type,
    Map<String, String> row,
    ImportProblemKind? problem, {
    ImportType mode = ImportType.insert,
    int copies = 1,
    bool anyRefusal = false,
    bool template = false,
  }) {
    final id = 'CSV-$n';
    final refusedCase = problem != null || anyRefusal;
    test(
      caseName(
        id,
        tech,
        refusedCase ? 'I' : 'V',
        'H',
        basis,
        item,
        '${type.label}, ${mode.name}: ${row.entries.map((e) => '${e.key}=${e.value}').join(', ')}${copies > 1 ? ' x$copies' : ''}',
        refusedCase
            ? 'refused${problem == null ? '' : ' (${problem.name})'}, nothing saved'
            : 'imported',
      ),
      () async {
        final db = await seeded();
        final tea = await newItem(db, 'TEA');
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
        if (template) {
          await editItem(db, tea, const ItemCompanion(hasVariants: Value(1)));
          await db.delete(db.itemPrice).go();
        }
        final rows = [for (var i = 0; i < copies; i++) row];
        Future<void> run() async {
          final problems = validateImport(
            type,
            mode,
            rows,
            await db.importLookups(),
          );
          if (problems.isNotEmpty) {
            throw RefusedException(Refusal.lineProblem, null, [
              for (final p in problems) p.kind,
            ]);
          }
          await db.runImport(type, mode, rows);
        }

        refusedCase
            ? await expectRefused(db, run, problem?.name ?? '')
            : await expectAccepted(run);
      },
      skip: runKnown ? null : known[id],
    );
  }

  const items = ImportRecordType.item;
  const prices = ImportRecordType.itemPrice;
  const codes = ImportRecordType.itemBarcode;
  const soap = {
    Col.itemCode: 'SOAP',
    Col.itemGroup: 'Products',
    Col.stockUom: 'Nos',
  };
  const price = {
    Col.itemCode: 'TEA',
    Col.priceList: 'Standard Prices',
    Col.rate: '90',
  };
  const code = {Col.itemCode: 'TEA', Col.barcode: '4006381333931'};

  csv('01', ep, 'SET-R16', 'a valid new item', items, soap, null);
  for (final (n, column) in [
    ('02', Col.itemCode),
    ('03', Col.itemGroup),
    ('04', Col.stockUom),
  ]) {
    csv(n, ep, 'SET-R16', 'no $column', items, {
      ...soap,
      column: '',
    }, ImportProblemKind.missing);
  }
  csv('05', ep, 'SET-R16', 'an Item Code in use', items, {
    ...soap,
    Col.itemCode: 'TEA',
  }, ImportProblemKind.duplicate);
  csv(
    '06',
    ep,
    'SET-R16',
    'an Item Code twice in the file',
    items,
    soap,
    ImportProblemKind.duplicate,
    copies: 2,
  );
  for (final (n, column) in [
    ('07', Col.itemGroup),
    ('08', Col.stockUom),
    ('09', Col.brand),
    ('10', Col.itemTaxTemplate),
  ]) {
    csv(n, ep, 'SET-R16', 'unknown $column', items, {
      ...soap,
      column: 'Nowhere',
    }, ImportProblemKind.unknownLink);
  }
  for (final (n, item, value) in [
    ('11', 'm1 number: letters', 'abc'),
    ('12', 'm4 number: thousands comma', '1,000'),
    ('13', 'm4 number: currency symbol', '₱5'),
    ('14', 'm1 number: NaN', 'NaN'),
    ('15', 'number at the limit', '1000000000000'),
  ]) {
    csv(
      n,
      item.startsWith('m') ? syn : bva,
      'SET-R16, sys-doc 6.6',
      item,
      items,
      {...soap, Col.standardRate: value},
      ImportProblemKind.badNumber,
    );
  }
  csv('16', bva, 'sys-doc 6.6', 'number just below the limit', items, {
    ...soap,
    Col.standardRate: '999999999999.99',
  }, null);
  csv('57', bva, 'sys-doc 6.6', 'number two steps below the limit', items, {
    ...soap,
    Col.standardRate: '999999999999.98',
  }, null);
  for (final (n, column, value, ok) in [
    ('17', Col.standardRate, '-0.01', false),
    ('18', Col.standardRate, '0', true),
    ('19', Col.standardRate, '0.01', true),
    ('20', Col.valuationRate, '-0.01', false),
    ('21', Col.valuationRate, '0', true),
    ('22', Col.valuationRate, '0.01', true),
  ]) {
    csv(
      n,
      bva,
      ok ? 'SET-R16' : 'SET-R16 silent, Q6',
      '$column $value',
      items,
      {...soap, column: value},
      null,
      anyRefusal: !ok,
    );
  }
  for (final (n, value, ok) in [
    ('23', '-0.01', false),
    ('24', '0', true),
    ('25', '0.01', true),
    ('26', '99.99', true),
    ('27', '100', true),
    ('28', '100.01', false),
  ]) {
    csv(n, bva, 'sys-doc issue 8', 'Max Discount (%) $value', items, {
      ...soap,
      Col.maxDiscount: value,
    }, ok ? null : ImportProblemKind.badValue);
  }
  csv('29', syn, 'SET-R16', 'm1 yes or no: a word', items, {
    ...soap,
    Col.maintainStock: 'yes',
  }, ImportProblemKind.badValue);
  csv('30', syn, 'SET-R16', 'm1 yes or no: 2', items, {
    ...soap,
    Col.maintainStock: '2',
  }, ImportProblemKind.badValue);
  csv('31', ep, 'STK-R8', "another item's barcode", items, {
    ...soap,
    Col.barcode: '4800',
  }, ImportProblemKind.duplicate);
  csv(
    '32',
    ep,
    'SET-R16',
    'update an item that does not exist',
    items,
    {Col.itemCode: 'SOAP', Col.itemName: 'Soap'},
    ImportProblemKind.notFound,
    mode: ImportType.update,
  );
  csv(
    '33',
    eg,
    'STK-R7',
    'update the Default Unit of an item with stock',
    items,
    {Col.itemCode: 'TEA', Col.stockUom: 'Kg'},
    null,
    mode: ImportType.update,
    anyRefusal: true,
  );
  csv(
    '34',
    eg,
    'STK-R7',
    'switch Maintain Stock off for an item with stock',
    items,
    {Col.itemCode: 'TEA', Col.maintainStock: '0'},
    null,
    mode: ImportType.update,
    anyRefusal: true,
  );

  csv('35', ep, 'SET-R16', 'a valid later price', prices, {
    ...price,
    Col.uom: 'Box',
  }, null);
  csv('36', ep, 'SET-R16', 'no Rate', prices, {
    ...price,
    Col.uom: 'Box',
    Col.rate: '',
  }, ImportProblemKind.missing);
  for (final (n, rate, ok) in [
    ('37', '-0.01', false),
    ('38', '0', true),
    ('39', '0.01', true),
  ]) {
    csv(
      n,
      bva,
      ok ? 'SET-R16' : 'SET-R16 silent, Q6',
      'Rate $rate',
      prices,
      {...price, Col.uom: 'Box', Col.rate: rate},
      null,
      anyRefusal: !ok,
    );
  }
  for (final (n, item, value) in [
    ('40', 'm2 date: month first', '12/10/2026'),
    ('41', 'm1 date: letters', 'soon'),
    ('42', 'm3 date: no day', '2026-12'),
    ('43', 'm1 date: February 31', '2026-02-31'),
    ('44', 'm1 date: month 13', '2026-13-01'),
    ('45', 'm1 date: day 0', '2026-12-00'),
  ]) {
    csv(
      n,
      item.startsWith('m') ? syn : bva,
      'SET-R16, sys-doc 11',
      item,
      prices,
      {...price, Col.uom: 'Box', Col.validFrom: value},
      ImportProblemKind.badDate,
    );
  }
  csv('46', bva, 'STK-R10', 'Valid Upto a day before Valid From', prices, {
    ...price,
    Col.uom: 'Box',
    Col.validFrom: '2026-12-10',
    Col.validUpto: '2026-12-09',
  }, ImportProblemKind.badDate);
  for (final (n, item, upto) in [
    ('55', 'Valid Upto the same day as Valid From', '2026-12-10'),
    ('56', 'Valid Upto a day after Valid From', '2026-12-11'),
  ]) {
    csv(n, bva, 'STK-R10', item, prices, {
      ...price,
      Col.uom: 'Box',
      Col.validFrom: '2026-12-10',
      Col.validUpto: upto,
    }, null);
  }
  csv(
    '47',
    ep,
    'STK-R10',
    'a price that overlaps another',
    prices,
    price,
    ImportProblemKind.overlappingPrice,
  );
  csv(
    '48',
    eg,
    'STK-R10',
    'the same overlap with the stock unit named',
    prices,
    {...price, Col.uom: 'Nos'},
    null,
    anyRefusal: true,
  );
  csv(
    '49',
    eg,
    'STK-R14',
    'a price for a template',
    prices,
    price,
    null,
    anyRefusal: true,
    template: true,
  );
  csv('50', ep, 'SET-R16', 'a valid barcode', codes, code, null);
  csv('51', ep, 'SET-R16', 'a barcode in use', codes, {
    ...code,
    Col.barcode: '4800',
  }, ImportProblemKind.duplicate);
  csv('52', syn, 'STK-R8', 'm1 an EAN with a wrong check digit', codes, {
    ...code,
    Col.barcode: '4006381333932',
    Col.barcodeType: 'EAN',
  }, ImportProblemKind.badBarcode);
  csv('53', ep, 'STK-R8', 'an unknown Barcode Type', codes, {
    ...code,
    Col.barcodeType: 'QR',
  }, ImportProblemKind.badValue);

  csv(
    '54',
    eg,
    'SET-R16',
    'update a barcode with no Item Code',
    codes,
    {Col.itemCode: '', Col.barcode: '4800'},
    null,
    mode: ImportType.update,
    anyRefusal: true,
  );

  // ---- TM-RST: the file given to Restore (DT-6) ----------------------------

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('rx_negative_'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// Restores [make]'s file over a store; whatever it accepts must then open
  /// and answer, or the owner is left without a store.
  void restore(
    String n,
    String tech,
    String basis,
    String item,
    Refusal? reason,
    Future<File> Function(AppDatabase db) make, {
    bool anyRefusal = false,
    bool registerOpen = false,
  }) {
    final id = 'RST-$n';
    final refusedCase = reason != null || anyRefusal;
    test(
      caseName(
        id,
        tech,
        refusedCase ? 'I' : 'V',
        'H',
        basis,
        item,
        'Restore from File',
        refusedCase
            ? 'refused${reason == null ? '' : ' (${reason.name})'}, store unchanged'
            : 'restored, store opens',
      ),
      () async {
        final db = await seeded();
        final file = await make(db);
        if (registerOpen) {
          await db.openSessionWith({
            await idOf(db, 'mode_of_payment', 'Cash'): 0,
          });
        }
        final target = File('${dir.path}/store.sqlite')
          ..writeAsStringSync('the store as it was');
        final result = await outcome(
          () => restoreDatabase(
            db,
            file.path,
            target: target.path,
            backupDir: Directory('${dir.path}/safety')..createSync(),
          ),
        );
        if (refusedCase) {
          expect(
            result,
            allOf(startsWith('refused: '), contains(reason?.name ?? '')),
          );
          expect(target.readAsStringSync(), 'the store as it was');
        } else {
          expect(result, 'accepted');
          final restored = AppDatabase(NativeDatabase(target));
          addTearDown(restored.close);
          expect(await outcome(() => snapshot(restored)), 'accepted');
        }
      },
      skip: runKnown ? null : known[id],
    );
  }

  Future<File> backup(AppDatabase db) => db.takeBackup(dir: dir);
  Future<File> raw(String text) async =>
      File('${dir.path}/picked.sqlite')..writeAsStringSync(text);

  /// A backup with [change] made to it.
  Future<File> changed(AppDatabase db, void Function(Database) change) async {
    final f = await backup(db);
    final copy = sqlite3.open(f.path);
    change(copy);
    copy.close();
    return f;
  }

  restore(
    '01',
    dt,
    'SET-R18, DT-6 rule 3',
    'a backup of this app',
    null,
    backup,
  );
  restore(
    '02',
    dt,
    'SET-R18, DT-6 rule 1',
    'a good backup, register open',
    Refusal.sessionOpen,
    backup,
    registerOpen: true,
  );
  restore(
    '03',
    ep,
    'SET-R18, DT-6 rule 2',
    'a text file',
    Refusal.notABackup,
    (_) => raw('hello, this is not a database at all'),
  );
  restore(
    '04',
    ep,
    'SET-R18',
    'an empty file',
    Refusal.notABackup,
    (_) => raw(''),
  );
  restore(
    '05',
    ep,
    'SET-R18',
    'a file that is gone',
    Refusal.notABackup,
    (_) async => File('${dir.path}/gone.sqlite'),
  );
  restore(
    '06',
    ep,
    'SET-R18',
    "another app's database",
    Refusal.notABackup,
    (db) => changed(db, (c) => c.execute('DROP TABLE singles')),
  );
  for (final (n, step, reason) in [
    ('07', -1, null),
    ('08', 0, null),
    ('09', 1, Refusal.backupTooNew),
  ]) {
    restore(
      n,
      bva,
      'SET-R18',
      'schema version of the app ${step < 0 ? '$step' : '+$step'}',
      reason,
      (db) => changed(db, (c) {
        // Version 3 added store_image; a version 2 backup has none.
        if (step < 0) c.execute('DROP TABLE store_image');
        c.userVersion = db.schemaVersion + step;
      }),
    );
  }
  restore(
    '10',
    eg,
    'SET-R18, Q6',
    'a database with only a singles table',
    null,
    (_) async {
      final f = File('${dir.path}/picked.sqlite');
      sqlite3.open(f.path)
        ..execute('CREATE TABLE singles (doctype, field, value)')
        ..userVersion = 3
        ..close();
      return f;
    },
    anyRefusal: true,
  );
  restore('11', eg, 'SET-R18, Q6', 'a backup cut in half', null, (db) async {
    final f = await backup(db);
    final bytes = f.readAsBytesSync();
    return f..writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
  }, anyRefusal: true);
  restore(
    '12',
    eg,
    'SET-R18, Q6',
    'a backup with a damaged middle, same size',
    null,
    (db) async {
      final f = await backup(db);
      final bytes = f.readAsBytesSync();
      final from = bytes.length ~/ 2;
      bytes.setRange(
        from,
        from + 40960,
        Uint8List(40960)..fillRange(0, 40960, 0x5A),
      );
      return f..writeAsBytesSync(bytes);
    },
    anyRefusal: true,
  );
  restore(
    '13',
    eg,
    'SET-R18, SET-R1, Q6',
    'a backup whose setup never finished',
    null,
    (db) => changed(
      db,
      (c) => c.execute("DELETE FROM singles WHERE field = 'setup_complete'"),
    ),
    anyRefusal: true,
  );

  restore(
    '14',
    eg,
    'SET-R18, Q6',
    'a backup with its last 4 KB damaged',
    null,
    (db) async {
      final f = await backup(db);
      final bytes = f.readAsBytesSync();
      bytes.fillRange(bytes.length - 4096, bytes.length, 0x5A);
      return f..writeAsBytesSync(bytes);
    },
    anyRefusal: true,
  );

  // ---- TM-BKP: which backups are kept (SCN-29, SCN-32) ---------------------

  for (final (n, item, stamps, size) in [
    ('01', 'three older backups', ['20261201', '20261202', '20261203'], 9),
    ('02', 'three dated a year ahead', ['20271201', '20271202', '20271203'], 9),
    (
      '03',
      'three left empty by a failure',
      ['20261207', '20261208', '20261209'],
      0,
    ),
  ]) {
    final id = 'BKP-$n';
    test(
      caseName(
        id,
        n == '01' ? ep : eg,
        n == '01' ? 'V' : 'I',
        'H',
        'SET-R17',
        item,
        'a real backup of 11/30, $item, then Back Up Now; 3 are kept',
        n == '03'
            ? 'the new one and the real one kept'
            : 'the backup just taken is kept',
      ),
      () async {
        final db = await seeded();
        final real = File('${dir.path}/RCS-backup-20261130-090000.sqlite')
          ..writeAsStringSync('real');
        for (final s in stamps) {
          File('${dir.path}/RCS-backup-$s-090000.sqlite')
              .writeAsStringSync('x' * size);
        }
        final made = await db.takeBackup(
          dir: dir,
          now: DateTime(2026, 12, 10, 9),
        );
        expect(made.existsSync(), isTrue, reason: 'the new backup is gone');
        if (n == '03') expect(real.existsSync(), isTrue);
      },
      skip: runKnown ? null : known[id],
    );
  }

  // ---- TM-STO: store names and Delete Store (DT-8) -------------------------

  Future<void> store(String id, String name, {bool open = false}) async {
    final db = AppDatabase(NativeDatabase(storeFile(dir, id)));
    await db.completeSetup(country: philippines, storeName: name, abbr: 'X');
    if (open) {
      await db.openSessionWith({await idOf(db, 'mode_of_payment', 'Cash'): 0});
    }
    await db.close();
  }

  for (final (n, item, name, taken) in [
    ('01', 'another name', 'Cafe 68', false),
    ('02', 'the same name', 'Cafe 67', true),
    ('03', 'the same name, other case', 'CAFE 67', true),
    ('04', 'the same name, outer spaces', '  Cafe 67 ', true),
    ('05', 'the same name, two inner spaces', 'Cafe  67', true),
  ]) {
    final id = 'STO-$n';
    test(
      caseName(
        id,
        ep,
        taken ? 'I' : 'V',
        'N',
        n == '05' ? 'SET-R19 silent, Q6' : 'SET-R19',
        item,
        '"$name" beside "Cafe 67"',
        taken ? 'refused' : 'accepted',
      ),
      () async {
        await store('1', 'Cafe 67');
        final registry = Registry().touched('1', DateTime(2026, 12, 9));
        expect(nameTaken(dir, registry, name), taken);
      },
      skip: runKnown ? null : known[id],
    );
  }
  for (final (n, item, open, backUp) in [
    ('06', 'DT-8 rule 1: register open', true, true),
    ('07', 'DT-8 rule 2: Back Up and Delete', false, true),
    ('08', 'DT-8 rule 3: Delete Without Backup', false, false),
  ]) {
    test(
      caseName(
        'STO-$n',
        dt,
        open ? 'I' : 'V',
        'H',
        'SET-R19',
        item,
        'Delete Store',
        open
            ? 'refused (storeRegisterOpen), store kept'
            : 'deleted, ${backUp ? 'one backup' : 'no backup'}',
      ),
      () async {
        await store('1', 'Cafe 67', open: open);
        final backups = Directory('${dir.path}/backups')..createSync();
        final result = await outcome(
          () => deleteStore(dir, '1', backUp: backUp, backupDir: backups),
        );
        expect(result, open ? 'refused: storeRegisterOpen' : 'accepted');
        expect(storeFile(dir, '1').existsSync(), open);
        expect(listBackups(backups), hasLength(!open && backUp ? 1 : 0));
      },
    );
  }
}
