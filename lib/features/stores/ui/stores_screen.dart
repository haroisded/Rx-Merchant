import 'dart:io' show Directory;
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/providers.dart';
import '../../../core/db/stores.dart';
import '../../../core/numbers/format.dart';
import '../../../core/widgets/back_menu_anchor.dart';
import '../../../core/widgets/large_title_scaffold.dart';
import '../../../core/widgets/spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../pos/ui/pos_providers.dart' show posPath;
import '../../setup/data/backup.dart' show storeBackups;
import '../../setup/data/refusal.dart';
import '../../setup/ui/data_pages.dart' show chooseBackup;
import '../../setup/ui/form_kit.dart';
import '../data/stores_db.dart';
import 'store_switch.dart';

const storesPath = '/stores';

/// The cards, read from each store's own file once no store is open.
final _cardsProvider = FutureProvider.autoDispose<List<StoreSummary>>((
  ref,
) async {
  final dir = await ref.watch(appDirectoryProvider.future);
  final registry = await ref.watch(storesProvider.future);
  final now = DateTime.now();
  return [for (final e in registry.stores) ?await readSummary(dir, e, now)];
});

/// Q21: refuses [name] when another store on the device has it; used by the
/// wizard, Store Profile and restore.
Future<void> refuseTakenStoreName(WidgetRef ref, String? name) async {
  if (name == null) return;
  final taken = nameTaken(
    await ref.read(appDirectoryProvider.future),
    await ref.read(storesProvider.future),
    name,
    except: ref.read(currentStoreProvider),
  );
  if (taken) throw RefusedException(Refusal.storeNameTaken, name.trim());
}

/// "Opened 6 hours ago"; a date after a month.
String openedText(AppLocalizations l, DateTime at, DateTime now) {
  final ago = now.difference(at);
  return switch (ago) {
    // "1 minute ago" also for the first minute.
    _ when ago.inHours < 1 => l.openedMinutesAgo(math.max(1, ago.inMinutes)),
    _ when ago.inDays < 1 => l.openedHoursAgo(ago.inHours),
    _ when ago.inDays < 30 => l.openedDaysAgo(ago.inDays),
    _ => l.storeOpened(formatDate(at)),
  };
}

/// The Stores grid (Store Creation plan): shown on every launch (Q8) and by
/// Switch Store. A dashed New Store tile first (Q15), then a card per store,
/// last opened first (Q18). A card opens its store (Q5); its More menu and a
/// long-press offer Edit Store, Back Up and Delete Store.
class StoresScreen extends ConsumerStatefulWidget {
  const StoresScreen({super.key});

  @override
  ConsumerState<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends ConsumerState<StoresScreen> {
  var _ready = false;

  @override
  void initState() {
    super.initState();
    // After Switch Store or a cancelled wizard the store is still open: the
    // grid closes it once it shows, so nothing reads a closed store, then
    // matches the registry to the files (a cancelled wizard's file goes).
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(currentStoreProvider.notifier).close();
      final closing = storeClosing;
      storeClosing = null;
      await closing;
      await ref.read(storesProvider.notifier).sync();
      if (mounted) setState(() => _ready = true);
    });
  }

  void _enter(String id, [String to = posPath]) {
    ref.read(currentStoreProvider.notifier).open(id);
    context.go(to);
  }

  Future<void> _backUp(StoreSummary s) async {
    final dir = await ref.read(appDirectoryProvider.future);
    if (!mounted) return;
    await attempt(
      context,
      () => backUpStore(dir, s.id),
      done: AppLocalizations.of(context).backedUp,
    );
  }

  /// Q13: refused while its register is open; otherwise the owner chooses
  /// to back up first or not.
  Future<void> _delete(StoreSummary s) async {
    final l = AppLocalizations.of(context);
    final dir = await ref.read(appDirectoryProvider.future);
    if (!mounted) return;
    if (s.damaged) return _deleteDamaged(dir, s);
    if (!await attempt(context, () => refuseOpenRegister(dir, s.id)) ||
        !mounted) {
      return;
    }
    final backUp = await chooseDestructive(
      context,
      title: l.deleteStoreTitle(s.name),
      body: l.deleteStoreBody,
      actions: [(l.backUpAndDelete, true), (l.deleteWithoutBackup, false)],
    );
    if (backUp == null || !mounted) return;
    await attempt(context, () async {
      await deleteStore(dir, s.id, backUp: backUp);
      await ref.read(storesProvider.notifier).remove(s.id);
    }, done: l.storeDeleted(s.name));
  }

  Future<void> _deleteDamaged(Directory dir, StoreSummary s) async {
    final l = AppLocalizations.of(context);
    final name = s.name.isEmpty ? l.unnamedStore : s.name;
    if (!await confirm(
          context,
          title: l.deleteDamagedTitle(name),
          body: l.deleteDamagedBody,
          action: l.deleteStore,
          destructive: true,
        ) ||
        !mounted) {
      return;
    }
    await attempt(context, () async {
      await deleteStore(dir, s.id, backUp: false, damaged: true);
      await ref.read(storesProvider.notifier).remove(s.id);
    }, done: l.storeDeleted(name));
  }

  /// RG-19: a damaged store's card offers its backups.
  Future<void> _restoreDamaged(StoreSummary s) async {
    final l = AppLocalizations.of(context);
    final dir = await ref.read(appDirectoryProvider.future);
    if (!mounted) return;
    final path = await chooseBackup(
      context,
      storeBackups(backupFolder(dir, s.id)),
    );
    if (path == null ||
        !mounted ||
        !await confirm(
          context,
          title: l.restoreTitle,
          body: l.restoreDamagedBody,
          action: l.restore,
          destructive: true,
        ) ||
        !mounted) {
      return;
    }
    await attempt(context, () async {
      final registry = await ref.read(storesProvider.future);
      await restoreDamaged(dir, registry, s.id, path);
      ref.invalidate(_cardsProvider);
    }, done: l.restored);
  }

  List<Widget> _menu(StoreSummary s) {
    final l = AppLocalizations.of(context);
    return [
      if (s.damaged)
        MenuItemButton(
          leadingIcon: const Icon(Icons.restore_rounded),
          onPressed: () => _restoreDamaged(s),
          child: Text(l.restoreBackup),
        )
      else ...[
        MenuItemButton(
          leadingIcon: const Icon(Icons.edit_rounded),
          onPressed: () => _enter(s.id, '/setup/store-profile'),
          child: Text(l.editStore),
        ),
        MenuItemButton(
          leadingIcon: const Icon(Icons.backup_rounded),
          onPressed: () => _backUp(s),
          child: Text(l.backUp),
        ),
      ],
      MenuItemButton(
        leadingIcon: Icon(
          Icons.delete_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        onPressed: () => _delete(s),
        child: Text(
          l.deleteStore,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cards = _ready ? ref.watch(_cardsProvider) : null;
    final now = DateTime.now();
    final tiles = <Widget>[
      _NewStoreTile(onTap: () => _enter(newStoreId())),
      for (final s in cards?.value ?? const <StoreSummary>[])
        _StoreCard(
          summary: s,
          opened: openedText(l, s.lastOpened, now),
          onOpen: () => s.damaged ? _restoreDamaged(s) : _enter(s.id),
          menu: () => _menu(s),
        ),
    ];
    return LargeTitleScaffold(
      title: l.stores,
      backgroundColor: Theme.of(context).colorScheme.surfaceDim,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, box) {
                // As many 300dp cards as fit; one on a phone in portrait.
                final columns = math.max(1, box.maxWidth ~/ 300);
                return Column(
                  spacing: AppSpacing.md,
                  children: [
                    for (var i = 0; i < tiles.length; i += columns)
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.md,
                          children: [
                            for (var j = i; j < i + columns; j++)
                              Expanded(
                                child: j < tiles.length
                                    ? tiles[j]
                                    : const SizedBox.shrink(),
                              ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
        if (cards case AsyncError())
          sliverCentered(Text(l.unexpectedError))
        else if (cards == null || cards.isLoading)
          sliverCentered(const CircularProgressIndicator()),
      ],
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    required this.summary,
    required this.opened,
    required this.onOpen,
    required this.menu,
  });

  final StoreSummary summary;
  final String opened;
  final VoidCallback onOpen;
  final List<Widget> Function() menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final label2 = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final s = summary;
    final name = s.name.isEmpty ? l.unnamedStore : s.name;
    final figures = s.damaged
        ? l.storeDamaged
        : l.storeFigures(s.items, s.todaySales);
    return BackMenuAnchor(
      menuChildren: menu(),
      builder: (context, longPress, _) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Semantics(
              button: true,
              label: '$name. $opened. $figures',
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                onLongPress: longPress.open,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: StoreCover(name: name, image: s.image),
                    ),
                    Padding(
                      // Room on the right for More.
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md + kMinInteractiveDimension,
                        AppSpacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [
                          Text(name, style: theme.textTheme.titleLarge),
                          Text(opened, style: label2),
                          Text(
                            figures,
                            style: s.damaged
                                ? label2?.copyWith(
                                    color: theme.colorScheme.error,
                                  )
                                : label2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              end: AppSpacing.xs,
              bottom: AppSpacing.xs,
              child: BackMenuAnchor(
                menuChildren: menu(),
                builder: (context, more, _) => IconButton(
                  tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                  onPressed: () => more.isOpen ? more.close() : more.open(),
                  icon: const Icon(Icons.more_horiz_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dashed New Store tile, always first (Q15).
class _NewStoreTile extends StatelessWidget {
  const _NewStoreTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const radius = BorderRadius.all(Radius.circular(12));
    return CustomPaint(
      foregroundPainter: _DashedBorder(theme.colorScheme.outline),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  Icons.add_circle_rounded,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                Text(
                  l.newStore,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  l.newStoreHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.75),
          const Radius.circular(12),
        ),
      );
    for (final m in outline.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
