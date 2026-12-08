import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../numbers/formats.dart';
import 'app_database.dart';
import 'singles.dart';
import 'stores.dart';

/// The open store's database (`stores.dart`). Tests override it with an
/// in-memory database. A restore or a store switch invalidates it, which
/// closes the old connection ([storeClosing]) and opens the new file
/// (SET-R18). With no store open (the Stores grid, which has its own short
/// reads) it is an empty in-memory stand-in, so a provider read in passing,
/// such as the formats of a refusal message, gets defaults, not an error.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final id = ref.watch(currentStoreProvider);
  if (id == null) {
    final none = AppDatabase(NativeDatabase.memory());
    ref.onDispose(none.close);
    return none;
  }
  final db = openStore(id);
  ref.onDispose(() => storeClosing = releaseFile(db));
  return db;
});

/// The last store connection's close, until the Stores grid awaits it
/// before it reads, deletes or replaces a store's file.
// ponytail: one global future, fine for one open store at a time.
Future<void>? storeClosing;

/// Emits after every write, so an open report reloads and never shows rows
/// from before a sale or entry made elsewhere (bug report 10 #2).
// ponytail: any table; narrow to each report's tables if reloads ever show
// in a profile.
final dbTickProvider = StreamProvider(
  (ref) => ref.watch(appDatabaseProvider).tableUpdates(),
);

/// The stored fields of one settings page, re-emitted on every change.
final singleProvider = StreamProvider.family<Map<String, String>, String>(
  (ref, doctype) => ref.watch(appDatabaseProvider).watchSingle(doctype),
);

/// System Settings, re-emitted whenever a setting changes.
final systemSettingsProvider = StreamProvider<SystemSettings>(
  (ref) => ref
      .watch(appDatabaseProvider)
      .watchSingle(SystemSettings.doctype)
      .map(SystemSettings.new),
);

/// The Currency record of the store's Default Currency.
final storeCurrencyProvider = StreamProvider<CurrencyData?>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final code = StoreProfile(
    ref.watch(singleProvider(StoreProfile.doctype)).value ?? const {},
  ).defaultCurrency;
  if (code == null) return Stream.value(null);
  return (db.select(
    db.currency,
  )..where((c) => c.code.equals(code))).watchSingleOrNull();
});

/// The formats in force; defaults while the settings load.
final formatsProvider = Provider<Formats>(
  (ref) => Formats(
    system: ref.watch(systemSettingsProvider).value ?? const SystemSettings({}),
    defaults: GlobalDefaults(
      ref.watch(singleProvider(GlobalDefaults.doctype)).value ?? const {},
    ),
    currency: ref.watch(storeCurrencyProvider).value,
  ),
);
