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
});

/// Reads [entry]'s card from its file in [dir]; the file is open only for
/// these reads. Null when the file cannot be read.
Future<StoreSummary?> readSummary(
  Directory dir,
  StoreEntry entry,
  DateTime now,
) async {
  if (!storeFile(dir, entry.id).existsSync()) return null;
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
      );
    });
  } on Exception {
    return null;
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
/// [backUp]; the backups stay. Refused while its register is open.
Future<void> deleteStore(
  Directory dir,
  String id, {
  required bool backUp,
  Directory? backupDir,
}) async {
  await _withStore(dir, id, (db) async {
    await _refuseOpenRegister(db);
    if (backUp) await db.takeBackup(dir: backupDir);
  });
  deleteStoreFiles(dir, id);
}
