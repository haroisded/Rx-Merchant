import 'dart:convert';
import 'dart:io';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app_database.dart';
import 'singles.dart';

// Several stores on one device (Store Creation plan, Q1): each store is its
// own SQLite file, `store-<id>.sqlite` in the app's documents folder, so no
// table carries a store id. `stores.json` beside them keeps what no single
// store owns: when each was last opened and the app-wide Language and
// Increase Contrast (Q10). A store's name, photo and figures stay in its own
// file, so Store Profile remains their only source.

/// One store in the registry.
typedef StoreEntry = ({String id, DateTime lastOpened});

class Registry {
  const Registry({
    this.language,
    this.increaseContrast = false,
    this.stores = const [],
  });

  factory Registry.fromJson(Map<String, Object?> json) => Registry(
    language: json['language'] as String?,
    increaseContrast: json['increase_contrast'] == true,
    stores: [
      for (final s in (json['stores'] as List?) ?? const [])
        if (s case {'id': final String id, 'last_opened': final String at})
          (id: id, lastOpened: DateTime.parse(at)),
    ],
  );

  /// Null follows the device.
  final String? language;
  final bool increaseContrast;

  /// Last opened first (Q18).
  final List<StoreEntry> stores;

  Map<String, Object?> toJson() => {
    'language': language,
    'increase_contrast': increaseContrast,
    'stores': [
      for (final s in stores)
        {'id': s.id, 'last_opened': s.lastOpened.toIso8601String()},
    ],
  };

  Registry _with(List<StoreEntry> stores) => Registry(
    language: language,
    increaseContrast: increaseContrast,
    stores: [...stores]..sort((a, b) => b.lastOpened.compareTo(a.lastOpened)),
  );

  /// [id] registered, or moved to the front, as opened at [at].
  Registry touched(String id, DateTime at) =>
      _with([...without(id).stores, (id: id, lastOpened: at)]);

  Registry without(String id) => _with([
    for (final s in stores)
      if (s.id != id) s,
  ]);

  Registry withAppearance({String? language, bool? increaseContrast}) =>
      Registry(
        language: language ?? this.language,
        increaseContrast: increaseContrast ?? this.increaseContrast,
        stores: stores,
      );
}

File storeFile(Directory dir, String id) =>
    File('${dir.path}/store-$id.sqlite');

/// What SQLite may keep beside a database file.
const sideFiles = ['-wal', '-shm', '-journal'];

/// A damaged store's file, kept beside the backup restored in its place.
File damagedCopy(Directory dir, String id) =>
    File('${storeFile(dir, id).path}.damaged');

File _registryFile(Directory dir) => File('${dir.path}/stores.json');

final _storeFile = RegExp(r'^store-(\d+)\.sqlite$');

/// What a restore that was cut short left behind.
final _unfinished = RegExp(r'^store-(\d+)\.sqlite\.new');

/// A new store's id: the time, to the millisecond.
String newStoreId() => '${DateTime.now().millisecondsSinceEpoch}';

Registry readRegistry(Directory dir) {
  final file = _registryFile(dir);
  if (!file.existsSync()) return const Registry();
  try {
    return Registry.fromJson(
      jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
    );
  } on FormatException {
    // syncStores finds every finished store again.
    return const Registry();
  } on TypeError {
    // Valid JSON of the wrong shape: the same.
    return const Registry();
  }
}

/// Written to a temporary file and renamed over the old one, so a crash
/// never leaves half a registry.
void writeRegistry(Directory dir, Registry registry) {
  final tmp = File('${_registryFile(dir).path}.tmp')
    ..writeAsStringSync(jsonEncode(registry.toJson()), flush: true);
  tmp.renameSync(_registryFile(dir).path);
}

/// [read] on the store file [file], opened read-only; null when the file is
/// not a readable SQLite database.
T? _peek<T extends Object>(File file, T? Function(Database db) read) {
  try {
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      return read(db);
    } finally {
      db.close();
    }
  } on SqliteException {
    return null;
  }
}

String? _single(Database db, String doctype, String field) =>
    db.select('SELECT value FROM singles WHERE doctype = ? AND field = ?', [
          doctype,
          field,
        ]).firstOrNull?['value']
        as String?;

/// The file's `setup_complete`: '' when unset, null when the file cannot
/// be read at all.
String? _setupFlag(File file) => _peek(
  file,
  (db) => _single(db, SystemSettings.doctype, 'setup_complete') ?? '',
);

/// True when [file] can be read and its setup is finished. It is only read:
/// opening an empty file as a store would fill it with a blank one (RG-19).
bool isSetUp(File file) =>
    SystemSettings({'setup_complete': ?_setupFlag(file)}).setupComplete;

/// The registry matched to the files in [dir]: a finished store missing
/// from it is added back (a lost or damaged registry loses no store); an
/// unregistered file whose setup never finished, left by a wizard that was
/// cancelled or killed (Q16), is deleted; an entry without its file is
/// dropped. A file that cannot be read is left alone. [open] is the store
/// open right now, never touched.
Registry syncStores(Directory dir, Registry registry, {String? open}) {
  var out = registry;
  final found = <String>{};
  bool registered(String id) => registry.stores.any((s) => s.id == id);
  for (final f in dir.listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last;
    if (_unfinished.firstMatch(name)?[1] case final id? when id != open) {
      f.deleteSync();
    }
    final id = _storeFile.firstMatch(name)?[1];
    if (id == null || id == open) continue;
    final flag = _setupFlag(f);
    if (SystemSettings({'setup_complete': ?flag}).setupComplete) {
      found.add(id);
      if (!registered(id)) out = out.touched(id, f.lastModifiedSync());
    } else if (flag == null || registered(id)) {
      found.add(id);
    } else {
      deleteStoreFiles(dir, id);
    }
  }
  for (final s in registry.stores) {
    if (s.id != open && !found.contains(s.id)) out = out.without(s.id);
  }
  return out;
}

/// Deletes the store's file and what is kept beside it; its backups stay.
void deleteStoreFiles(Directory dir, String id) {
  for (final suffix in ['', ...sideFiles, '.new', '.damaged']) {
    final f = File('${storeFile(dir, id).path}$suffix');
    if (f.existsSync()) f.deleteSync();
  }
}

/// The store name in each of [ids]' files, cleaned and lower-cased, for
/// Q21's duplicate check.
Set<String> storeNames(Directory dir, Iterable<String> ids) => {
  for (final id in ids)
    if (storeNameIn(storeFile(dir, id).path) case final n?) _nameKey(n),
};

String _nameKey(String name) => StoreProfile.clean(name).toLowerCase();

/// Q21: true when a store in [registry] other than [except] is named
/// [name], case and extra spaces ignored (RG-16).
bool nameTaken(
  Directory dir,
  Registry registry,
  String name, {
  String? except,
}) => storeNames(dir, [
  for (final s in registry.stores)
    if (s.id != except) s.id,
]).contains(_nameKey(name));

/// The store name inside the backup or store file at [path].
String? storeNameIn(String path) =>
    _peek(File(path), (db) => _single(db, StoreProfile.doctype, 'store_name'));

// ---- Providers ----------------------------------------------------------------

/// Where the stores and the registry live; tests override it.
final appDirectoryProvider = FutureProvider<Directory>(
  (ref) => getApplicationDocumentsDirectory(),
);

final storesProvider = AsyncNotifierProvider<StoresNotifier, Registry>(
  StoresNotifier.new,
);

class StoresNotifier extends AsyncNotifier<Registry> {
  @override
  Future<Registry> build() async =>
      readRegistry(await ref.watch(appDirectoryProvider.future));

  Future<void> _save(Registry Function(Registry) change) async {
    final dir = await ref.read(appDirectoryProvider.future);
    final next = change(await future);
    writeRegistry(dir, next);
    state = AsyncData(next);
  }

  /// Registers [id], or stamps it as opened now.
  Future<void> touch(String id, {DateTime? now}) =>
      _save((r) => r.touched(id, now ?? DateTime.now()));

  Future<void> remove(String id) => _save((r) => r.without(id));

  Future<void> setAppearance({String? language, bool? increaseContrast}) =>
      _save(
        (r) => r.withAppearance(
          language: language,
          increaseContrast: increaseContrast,
        ),
      );

  /// [syncStores] on the files, saved when it changed anything.
  Future<void> sync() async {
    final dir = await ref.read(appDirectoryProvider.future);
    final before = await future;
    final after = syncStores(dir, before, open: ref.read(currentStoreProvider));
    if (jsonEncode(after.toJson()) != jsonEncode(before.toJson())) {
      await _save((_) => after);
    }
  }
}

/// The store open now; null on the Stores grid, where every launch starts
/// (Q8). Each store's register session is its own (Q19), so switching
/// closes nothing but the file.
final currentStoreProvider = NotifierProvider<CurrentStore, String?>(
  CurrentStore.new,
);

class CurrentStore extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String id) => state = id;

  void close() => state = null;
}

/// Closes [db]'s connection, which frees its file, then its watch streams.
/// Only the first is awaited: closing a stream waits on its listener, and
/// Riverpod 3 pauses a provider's stream when nothing watches it, so that
/// wait may never end (restore hung on it).
Future<void> releaseFile(AppDatabase db) async {
  await db.executor.close();
  db.close().ignore();
}

/// The store's file, opened on a background isolate.
AppDatabase openStore(String id) =>
    AppDatabase(driftDatabase(name: 'store-$id'), storeId: id);
