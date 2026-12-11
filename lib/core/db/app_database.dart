import 'package:drift/drift.dart';

import '../../features/stock/data/batch_table.dart';

part 'app_database.g.dart';

/// One store's data store: each store is its own file (`stores.dart`).
/// Schema version 1 is every table in section 8 of the overview plan; each
/// table is defined once, in its feature's `.drift` file. Version 2 changes
/// no table: it renames the records the setup wizard seeded with ERPNext's
/// words (P-23). Version 3 adds `store_image`, the Stores grid's cover photo.
@DriftDatabase(
  tables: [Batches],
  include: {
    '../../features/setup/data/setup.drift',
    '../../features/stock/data/stock.drift',
    '../../features/pos/data/pos.drift',
    '../../features/invoices/data/invoices.drift',
  },
)
class AppDatabase extends _$AppDatabase {
  /// `openStore` (`stores.dart`) passes the store's file and [storeId];
  /// tests pass `NativeDatabase.memory()`.
  AppDatabase(super.executor, {this.storeId});

  /// The store this file belongs to, which names its backup folder; null in
  /// tests and on the Stores grid's short reads.
  final String? storeId;

  static const version = 3;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await _renameSeeds();
      if (from < 3) await m.createTable(storeImage);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// A seeded record still under its old name takes the new one, unless a
  /// record already has it; a setting that names it follows, as
  /// saveWarehouse and savePriceList do on a rename.
  Future<void> _renameSeeds() async {
    for (final (table, from, to, setting) in const [
      ('warehouse', 'All Warehouses', 'All Locations', null),
      (
        'warehouse',
        'Stores',
        'Main Store',
        ('Stock Settings', 'default_warehouse'),
      ),
      ('item_group', 'All Item Groups', 'All Categories', null),
      (
        'price_list',
        'Standard Selling',
        'Standard Prices',
        ('Selling Settings', 'selling_price_list'),
      ),
    ]) {
      await customStatement(
        "UPDATE $table SET name = ?, modified_at = strftime('%Y-%m-%d %H:%M:%S','now','localtime') "
        'WHERE name = ? AND NOT EXISTS (SELECT 1 FROM $table WHERE name = ?)',
        [to, from, to],
      );
      if (setting case (final doctype, final field)) {
        await customStatement(
          'UPDATE singles SET value = ? WHERE doctype = ? AND field = ? '
          'AND value = ? AND NOT EXISTS (SELECT 1 FROM $table WHERE name = ?)',
          [to, doctype, field, from, from],
        );
      }
    }
  }
}
