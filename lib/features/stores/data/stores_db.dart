import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/singles.dart';
import '../../../core/db/stores.dart';
import '../../../core/numbers/formats.dart';
import '../../dashboard/data/dashboard_db.dart';
import '../../dashboard/logic/periods.dart';
import '../../setup/data/backup.dart';
import '../../setup/data/refusal.dart';
import '../../setup/data/setup_queries.dart';

/// One card of the Stores grid (Q7).
typedef StoreSummary = ({
  String id,
  DateTime lastOpened,
  String name,
  Uint8List? image,
  int items,

  /// Today's Net Sales in the store's own currency, formatted: the
  /// Dashboard's figure, so returns count the same way (Q2, Q9).
  String todaySales,

  /// The file cannot be read (RG-19): the card keeps its place and offers
  /// the store's backups. [name] is then the newest backup's, or blank.
  bool damaged,
});

/// Store [id]'s backup folder in the app folder [dir].
Directory backupFolder(Directory dir, String id) =>
    Directory('${dir.path}/backups/$id');

/// Reads [entry]'s card from its file in [dir]; the file is open only for
/// these reads. Null when there is no file.
Future<StoreSummary?> readSummary(
  Directory dir,
  StoreEntry entry,
  DateTime now,
) async {
  final file = storeFile(dir, entry.id);
  if (!file.existsSync()) return null;
  StoreSummary damaged() => (
    id: entry.id,
    lastOpened: entry.lastOpened,
    name:
        storeBackups(backupFolder(dir, entry.id))
            .map((b) => b.store)
            .nonNulls
            .firstOrNull ??
        '',
    image: null,
    items: 0,
    todaySales: '',
    damaged: true,
  );
  if (!isSetUp(file)) return damaged();
  try {
    return await _withStore(dir, entry.id, (db) async {
      final profile = StoreProfile(await db.readSingle(StoreProfile.doctype));
      final code = profile.defaultCurrency;
      final formats = Formats(
        system: SystemSettings(await db.readSingle(SystemSettings.doctype)),
        defaults: GlobalDefaults(await db.readSingle(GlobalDefaults.doctype)),
        currency: code == null
            ? null
            : await (db.select(
                db.currency,
              )..where((c) => c.code.equals(code))).getSingleOrNull(),
      );
      final items = await db
          .customSelect('SELECT COUNT(*) AS n FROM item WHERE disabled = 0')
          .getSingle();
      final today = await db.figures(
        spanOf(Period.today, now, formats.system.firstDayOfWeek),
      );
      return (
        id: entry.id,
        lastOpened: entry.lastOpened,
        name: profile.storeName,
        image: (await db.select(db.storeImage).getSingleOrNull())?.image,
        items: items.read<int>('n'),
        todaySales: formats.money(today.netSales),
        damaged: false,
      );
    });
  } on Exception {
    return damaged();
  }
}

/// RG-19: puts the backup at [source] in the place of store [id]'s damaged
/// file, which is kept beside it until the store is deleted or restored this
/// way again. The damaged file stays until the new one is ready.
Future<void> restoreDamaged(
  Directory dir,
  Registry registry,
  String id,
  String source,
) async {
  final name = storeNameIn(source);
  if (name != null && nameTaken(dir, registry, name, except: id)) {
    throw RefusedException(Refusal.storeNameTaken, name.trim());
  }
  final file = storeFile(dir, id);
  final ready = await prepareRestore(source, file.path);
  try {
    await file.copy(damagedCopy(dir, id).path);
    putInPlace(ready, file.path);
  } catch (_) {
    if (ready.existsSync()) ready.deleteSync();
    rethrow;
  }
}

/// Writes the store's cover photo; null removes it (Q11, Q17).
Future<void> saveStoreImage(AppDatabase db, Uint8List? image) => image == null
    ? db.delete(db.storeImage).go()
    : db
          .into(db.storeImage)
          .insertOnConflictUpdate(
            StoreImageCompanion.insert(id: const Value(1), image: image),
          );

/// Runs [action] on store [id]'s file in [dir], opened for it alone.
Future<T> _withStore<T>(
  Directory dir,
  String id,
  Future<T> Function(AppDatabase db) action,
) async {
  final db = AppDatabase(NativeDatabase(storeFile(dir, id)), storeId: id);
  try {
    return await action(db);
  } finally {
    await db.close();
  }
}

/// The grid's Back Up (Q5): a backup into the store's own folder.
Future<File> backUpStore(Directory dir, String id, {Directory? backupDir}) =>
    _withStore(dir, id, (db) => db.takeBackup(dir: backupDir));

/// Q13: a store whose register is open is not deleted.
Future<void> _refuseOpenRegister(AppDatabase db) async {
  if (await db.sessionOpen()) {
    throw RefusedException(
      Refusal.storeRegisterOpen,
      StoreProfile(await db.readSingle(StoreProfile.doctype)).storeName,
    );
  }
}

/// Q13: checked before the owner is asked about a backup.
Future<void> refuseOpenRegister(Directory dir, String id) =>
    _withStore(dir, id, _refuseOpenRegister);

/// Q13: deletes store [id]'s file, after a backup into its own folder when
/// [backUp]; the backups stay. Refused while its register is open. A
/// [damaged] store can neither be asked nor backed up.
Future<void> deleteStore(
  Directory dir,
  String id, {
  required bool backUp,
  bool damaged = false,
  Directory? backupDir,
}) async {
  if (!damaged) {
    await _withStore(dir, id, (db) async {
      await _refuseOpenRegister(db);
      if (backUp) await db.takeBackup(dir: backupDir);
    });
  }
  deleteStoreFiles(dir, id);
}
