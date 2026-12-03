import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../features/stock/data/batch_table.dart';

part 'app_database.g.dart';

/// The app's only data store. Schema version 1 is every table in section 8 of
/// the overview plan; each table is defined once, in its feature's `.drift`
/// file. Version 2 changes no table: it renames the records the setup wizard
/// seeded with ERPNext's words (P-23).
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
  /// Pass an executor in tests (`NativeDatabase.memory()`).
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'rx_merchant'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await _renameSeeds();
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
