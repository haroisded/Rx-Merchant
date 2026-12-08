import 'package:drift/drift.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/providers.dart';
import '../../../core/db/singles.dart';
import '../../../l10n/app_localizations.dart';
import 'cover_photo.dart';
import 'stores_screen.dart' show storesPath;

// Q12: the ways back to the Stores grid from inside a store. Android Back
// at a destination's root does not leave the store.

/// A store's cover photo, or its initials on the accent tint when it has
/// none (Q11). Fills the space it is given.
class StoreCover extends StatelessWidget {
  const StoreCover({super.key, required this.name, this.image, this.style});

  final String name;
  final Uint8List? image;

  /// The initials' style; `displaySmall` when null.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (image case final bytes?) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Text(
          StoreProfile({'store_name': name}).abbr,
          style: (style ?? Theme.of(context).textTheme.displaySmall)?.copyWith(
            color: scheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

String _storeName(WidgetRef ref) => StoreProfile(
  ref.watch(singleProvider(StoreProfile.doctype)).value ?? const {},
).storeName;

/// Setup's first row: the store's photo and name, then Switch Store.
class StoreSwitchTile extends ConsumerWidget {
  const StoreSwitchTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final name = _storeName(ref);
    final image = ref.watch(storeImageProvider).value;
    return ListTile(
      leading: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: SizedBox.square(
          dimension: 48,
          child: StoreCover(
            name: name,
            image: image,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      title: Text(name),
      subtitle: Text(l.switchStore),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () => context.go(storesPath),
    );
  }
}

/// The Register's title: the store's name, which opens the Stores grid.
class StoreTitle extends ConsumerWidget {
  const StoreTitle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Tooltip(
      message: l.switchStore,
      child: InkWell(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        onTap: () => context.go(storesPath),
        child: Semantics(
          button: true,
          hint: l.switchStore,
          // A 48dp target (plan 00 section 7.2), though the text is shorter.
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(_storeName(ref), overflow: TextOverflow.ellipsis),
                ),
                const Icon(Icons.unfold_more_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
