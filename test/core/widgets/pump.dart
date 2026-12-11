import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/core/db/providers.dart';
import 'package:rx_merchant/core/db/stores.dart';
import 'package:rx_merchant/l10n/app_localizations.dart';

/// Pumps [child] with the app's theme and localisation in a window [width] by
/// [height] dp.
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  double width = 400,
  double height = 900,
  Widget Function(Widget app)? wrap,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
  await tester.pumpWidget(wrap == null ? app : wrap(app));
  await tester.pumpAndSettle();
}

/// A store that is open from the start: what entering a store from the
/// Stores grid leaves.
class _OpenStore extends CurrentStore {
  @override
  String? build() => 'test';
}

/// The overrides that run the app on [db] as the open store, with the
/// app-wide [registry] in a temporary folder.
List<Override> storeOverrides(
  AppDatabase db, {
  Registry registry = const Registry(),
}) {
  final dir = Directory.systemTemp.createTempSync('rx_store');
  addTearDown(() => dir.deleteSync(recursive: true));
  writeRegistry(dir, registry);
  return [
    appDatabaseProvider.overrideWithValue(db),
    currentStoreProvider.overrideWith(_OpenStore.new),
    appDirectoryProvider.overrideWith((ref) async => dir),
  ];
}
