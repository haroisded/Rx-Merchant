import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/db/providers.dart';
import 'core/db/stores.dart';
import 'core/widgets/adaptive_shell.dart';
import 'core/widgets/window_size.dart';
import 'features/dashboard/ui/dashboard_providers.dart' show dashboardPath;
import 'features/dashboard/ui/dashboard_screen.dart';
import 'features/dashboard/ui/sales_report_pages.dart';
import 'features/invoices/ui/invoice_providers.dart' show invoicesPath;
import 'features/invoices/ui/invoices_screen.dart';
import 'features/pos/ui/pos_providers.dart' show posPath;
import 'features/pos/ui/pos_screen.dart';
import 'features/setup/ui/setup_screen.dart';
import 'features/stock/ui/stock_providers.dart';
import 'features/stock/ui/stock_screen.dart';
import 'features/setup/ui/wizard_screen.dart';
import 'features/stores/ui/stores_screen.dart';
import 'l10n/app_localizations.dart';

const _loading = '/loading';
const _wizard = '/wizard';
const _home = posPath;

/// The open store and its `setup_complete`; null while no store is open or
/// its System Settings is still being read (a store being switched to
/// reads as loading, not as the last store's value).
final _gateProvider = Provider<(String?, bool?)>((ref) {
  final store = ref.watch(currentStoreProvider);
  if (store == null) return (null, null);
  return (
    store,
    switch (ref.watch(systemSettingsProvider)) {
      AsyncData(:final value) => value.setupComplete,
      _ => null,
    },
  );
});

final routerProvider = Provider<GoRouter>((ref) {
  final gate = ValueNotifier<(String?, bool?)>((null, null));
  ref.listen(_gateProvider, (before, now) {
    gate.value = now;
    // A store is registered, or stamped as opened, once it is set up: the
    // wizard finished, a restore landed, or the owner entered it (Q16, Q18).
    if (now case (final id?, true) when before != now) {
      ref.read(storesProvider.notifier).touch(id);
    }
  }, fireImmediately: true);

  final router = GoRouter(
    initialLocation: _home,
    refreshListenable: gate,
    // The store gate, then the setup gate (SET-R1): with no store open only
    // the Stores grid shows (Q8); until a store's setup is complete only the
    // wizard; afterwards the wizard is unreachable.
    redirect: (context, state) {
      final at = state.matchedLocation;
      final store = ref.read(currentStoreProvider);
      final (gateStore, done) = gate.value;
      // Read now, so a store just opened is never taken for the last one.
      final setupComplete = gateStore == store ? done : null;
      final next = state.uri.queryParameters['next'];
      final target = switch (setupComplete) {
        _ when store == null => storesPath,
        // Switch Store: the grid closes the store once it shows.
        _ when at == storesPath => at,
        null when at == _loading => at,
        null => Uri(
          path: _loading,
          queryParameters: {'next': state.uri.toString()},
        ).toString(),
        false => _wizard,
        // The wizard's Done step and the loading screen name where to land
        // in `?next=`.
        true when at == _wizard || at == _loading => next ?? _home,
        true => at,
      };
      return target == at ? null : target;
    },
    routes: [
      GoRoute(path: storesPath, builder: (_, _) => const StoresScreen()),
      GoRoute(path: _loading, builder: (_, _) => const _LoadingScreen()),
      GoRoute(path: _wizard, builder: (_, _) => const WizardScreen()),
      StatefulShellRoute.indexedStack(
        // STK-R12: the low-stock count on the Stock destination.
        builder: (_, _, shell) => Consumer(
          builder: (_, ref, _) => AdaptiveShell(
            navigationShell: shell,
            stockBadge: ref.watch(stockSettingsProvider).autoIndent
                ? ref.watch(lowStockCountProvider).value ?? 0
                : 0,
          ),
        ),
        // The five destinations, in the order of 00-overview section 7.3.
        branches: [
          for (final route in [
            _workspaceRoute(posPath, (page, _, query) => posPage(page, query)),
            _workspaceRoute(
              invoicesPath,
              (page, id, query) =>
                  InvoicesScreen(page: page, id: id, query: query),
              recordChild: 'return',
            ),
            _workspaceRoute(
              stockPath,
              (page, id, query) =>
                  StockScreen(page: page, id: id, query: query),
            ),
            // Full width: the reports open over the dashboard.
            _workspaceRoute(
              dashboardPath,
              (page, _, query) =>
                  (page == null ? null : salesReportPage(page, query)) ??
                  const DashboardScreen(),
            ),
            _workspaceRoute(
              setupPath,
              (page, id, _) => SetupScreen(page: page, id: id),
            ),
          ])
            StatefulShellBranch(routes: [route]),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    gate.dispose();
  });
  return router;
});

/// A workspace destination: `[path]`, `[path]/:page` and `[path]/:page/:id`
/// (`id` is `new` for a new record; report filters come as query
/// parameters). On an expanded window the list stays put beside the page,
/// so moving between them does not animate. With [recordChild] a page
/// always has an id (`invoice/:id`): no id-less `[path]/:page` level sits
/// under it, so Back from a record reaches the list (D-3); and the page
/// [recordChild] (`invoice/:id/return`) sits on its record, so Back from it
/// reaches the record however it was opened (D-13).
GoRoute _workspaceRoute(
  String path,
  Widget Function(String? page, String? id, Map<String, String> query) build, {
  String? recordChild,
}) {
  // go_router hands every page of the stack the whole location's
  // parameters, so each level reads only its own: else the workspace under
  // `[path]/:page` built that page again and lost its list (bug report 4,
  // Setup scroll position).
  GoRouterPageBuilder level(int depth, [String? page]) => (context, state) {
    final params = state.pathParameters;
    final child = build(
      page ?? (depth > 0 ? params['page'] : null),
      depth > 1 ? params['id'] : null,
      state.uri.queryParameters,
    );
    return _WorkspacePage(key: state.pageKey, child: child);
  };

  return GoRoute(
    path: path,
    pageBuilder: level(0),
    routes: [
      if (recordChild != null)
        GoRoute(
          path: ':page/:id',
          pageBuilder: level(2),
          routes: [
            GoRoute(path: recordChild, pageBuilder: level(2, recordChild)),
          ],
        )
      else
        GoRoute(
          path: ':page',
          pageBuilder: level(1),
          routes: [GoRoute(path: ':id', pageBuilder: level(2))],
        ),
    ],
  );
}

/// A [MaterialPage] at every window size, not one page type per size: a
/// rotation that changes the size must not replace the page, or it loses
/// its state (RG-17). Only the transition follows the size.
class _WorkspacePage extends MaterialPage<void> {
  const _WorkspacePage({super.key, required super.child});

  @override
  Route<void> createRoute(BuildContext context) => _WorkspaceRoute(this);
}

class _WorkspaceRoute extends PageRoute<void>
    with MaterialRouteTransitionMixin<void> {
  _WorkspaceRoute(_WorkspacePage page) : super(settings: page);

  _WorkspacePage get _page => settings as _WorkspacePage;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => WindowSize.of(context) == WindowSize.expanded
      ? child
      : super.buildTransitions(context, animation, secondaryAnimation, child);
}

/// Shown for the moment it takes to open a store and read its System
/// Settings; blank unless the store's file cannot be opened.
class _LoadingScreen extends ConsumerWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(systemSettingsProvider).error;
    return Scaffold(
      body: error == null
          ? null
          : Center(
              child: Text(
                '${AppLocalizations.of(context).startupError}\n$error',
                textAlign: TextAlign.center,
              ),
            ),
    );
  }
}
