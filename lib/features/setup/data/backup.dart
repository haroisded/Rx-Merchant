import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/singles.dart';
import '../../../core/db/stores.dart';
import 'refusal.dart';
import 'setup_queries.dart';

/// Store [id]'s file, where `openStore` opens it.
Future<String> databasePath(String id) async =>
    storeFile(await getApplicationDocumentsDirectory(), id).path;

/// Store [id]'s backup folder (SET-R17), `backups/<id>/`. It outlives the
/// store: Delete Store leaves it (Q13).
Future<Directory> backupDirectory(String id) async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/backups/$id')
        .create(recursive: true);

final _stamp = RegExp(r'-backup-(\d{8}-\d{6})\.sqlite$');
final _stampFormat = DateFormat('yyyyMMdd-HHmmss', 'en_US');

/// Backups in [dir], newest first, with the time in their name. An empty
/// file, left by a backup that failed before NI-09 was fixed, is none.
List<({File file, DateTime taken})> listBackups(Directory dir) {
  final out = [
    for (final f in dir.listSync().whereType<File>())
      if (_stamp.firstMatch(f.path) case final m? when f.lengthSync() > 0)
        (file: f, taken: DateTime.parse(m[1]!.replaceFirst('-', 'T'))),
  ];
  return out..sort((a, b) => b.taken.compareTo(a.taken));
}

/// A backup with the store name inside it.
typedef NamedBackup = ({File file, DateTime taken, String? store});

/// The backups in one store's [folder], newest first.
List<NamedBackup> storeBackups(Directory folder) => [
  if (folder.existsSync())
    for (final b in listBackups(folder))
      (file: b.file, taken: b.taken, store: storeNameIn(b.file.path)),
];

/// Every store's backups in [root] (`backups/`), newest first: what the
/// wizard can restore as a new store (Q14), also a deleted store's (Q13).
List<NamedBackup> deviceBackups(Directory root) => [
  if (root.existsSync())
    for (final folder in root.listSync().whereType<Directory>())
      ...storeBackups(folder),
]..sort((a, b) => b.taken.compareTo(a.taken));

/// The folder holding every store's backup folder.
Future<Directory> backupsRoot() async =>
    Directory('${(await getApplicationDocumentsDirectory()).path}/backups');

extension Backups on AppDatabase {
  /// SET-R17: one consistent file made with `VACUUM INTO` while the app runs,
  /// named `{abbr}-backup-{YYYYMMDD-HHMMSS}.sqlite`. It is made under another
  /// name first, so a backup that fails or is cut short leaves none. Only
  /// Number of Backups files are kept: always the new one, then the newest;
  /// one dated after it was made under a wrong clock and goes first (NI-08).
  Future<File> takeBackup({Directory? dir, DateTime? now}) async {
    final folder = dir ?? await backupDirectory(storeId!);
    final abbr = StoreProfile(await readSingle(StoreProfile.doctype)).abbr
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    final keep = SystemSettings(await readSingle(SystemSettings.doctype))
        .numberOfBackups;
    final at = now ?? DateTime.now();
    final name = '$abbr-backup-${_stampFormat.format(at)}.sqlite';
    final making = File('${folder.path}/backup.tmp');
    if (making.existsSync()) making.deleteSync();
    try {
      await customStatement('VACUUM INTO ?', [making.path]);
    } catch (_) {
      if (making.existsSync()) making.deleteSync();
      rethrow;
    }
    // Two backups in the same second: the later one replaces the first.
    final file = making.renameSync('${folder.path}/$name');
    final others = [
      for (final b in listBackups(folder))
        if (b.file.uri.pathSegments.last != name) b,
    ];
    for (final old in [
      ...others.where((b) => !b.taken.isAfter(at)),
      ...others.where((b) => b.taken.isAfter(at)),
    ].skip(math.max(keep, 1) - 1)) {
      old.file.deleteSync();
    }
    return file;
  }
}

/// SET-R18, the quick checks: [path] must be a SQLite database holding
/// `singles`, from a schema version no newer than [schemaVersion]. Null when
/// it passes; [prepareRestore] then checks all of it.
Refusal? checkRestorable(String path, int schemaVersion) {
  try {
    final db = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      final hasSingles = db
          .select(
            "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'singles'",
          )
          .isNotEmpty;
      if (!hasSingles) return Refusal.notABackup;
      return db.userVersion > schemaVersion ? Refusal.backupTooNew : null;
    } finally {
      db.close();
    }
  } on SqliteException {
    return Refusal.notABackup;
  }
}

/// SET-R18: copies the backup at [source] beside the store file [target], as
/// `<target>.new`, brings it to this schema version and checks all of it.
/// The store itself is not touched: [putInPlace] swaps the copy in. Refused
/// when the copy is damaged, is not this app's, or never finished its setup;
/// a failure leaves no copy.
Future<File> prepareRestore(String source, String target) async {
  if (checkRestorable(source, AppDatabase.version) case final reason?) {
    throw RefusedException(reason);
  }
  final ready = File('$target.new');
  try {
    await File(source).copy(ready.path);
    final db = AppDatabase(NativeDatabase.createInBackground(ready));
    try {
      // The first query migrates it.
      if (!await db._isWhole()) {
        throw const RefusedException(Refusal.notABackup);
      }
    } finally {
      await db.close();
    }
    // On the disk before it takes the store's place.
    final raw = await ready.open(mode: FileMode.append);
    await raw.flush();
    await raw.close();
    return ready;
  } catch (e) {
    _deleteSideFiles(ready.path);
    if (ready.existsSync()) ready.deleteSync();
    // A general error (a missing table), a damaged page, not a database.
    // Any other, such as a full storage, says nothing about the backup.
    if (const {1, 11, 26}.contains(sqliteCause(e)?.resultCode)) {
      throw const RefusedException(Refusal.notABackup);
    }
    rethrow;
  }
}

extension on AppDatabase {
  Future<bool> _isWhole() async {
    final check = await customSelect('PRAGMA integrity_check').get();
    if (check.first.data.values.first != 'ok') return false;
    for (final t in allTables) {
      // A missing table or column throws. In brackets: SQLite reads an
      // unknown name in double quotes as text.
      final columns = t.$columns.map((c) => '[${c.name}]').join(', ');
      await customSelect('SELECT $columns FROM [${t.actualTableName}] LIMIT 0')
          .get();
    }
    return SystemSettings(await readSingle(SystemSettings.doctype))
        .setupComplete;
  }
}

void _deleteSideFiles(String path) {
  for (final suffix in sideFiles) {
    final f = File('$path$suffix');
    if (f.existsSync()) f.deleteSync();
  }
}

/// Renames [ready] over the closed store file [target]: at every moment the
/// store is the old file or the new one, whole (RG-18).
void putInPlace(File ready, String target) {
  _deleteSideFiles(target);
  ready.renameSync(target);
}

/// SET-R18: replaces the database with the backup at [source]. Refused while
/// a POS session is open or when the backup fails its checks; the current
/// data is backed up first, unless setup was never finished (a fresh install,
/// restored from the wizard), which holds nothing to keep. Nothing is
/// replaced until the new file is ready. [onRelease] is called once [db]'s
/// file is let go: from then on the caller must reopen the database.
/// [target] and [backupDir] default to the app's own; tests pass others.
Future<void> restoreDatabase(
  AppDatabase db,
  String source, {
  String? target,
  Directory? backupDir,
  void Function()? onRelease,
}) async {
  if (await db.sessionOpen()) {
    throw const RefusedException(Refusal.sessionOpen);
  }
  target ??= await databasePath(db.storeId!);
  final ready = await prepareRestore(source, target);
  try {
    if (SystemSettings(await db.readSingle(SystemSettings.doctype))
        .setupComplete) {
      await db.takeBackup(dir: backupDir);
    }
    onRelease?.call();
    await releaseFile(db);
    putInPlace(ready, target);
  } catch (_) {
    if (ready.existsSync()) ready.deleteSync();
    rethrow;
  }
}
