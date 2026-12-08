import 'package:drift/drift.dart' show Uint8List;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/providers.dart';
import '../../../core/db/singles.dart';
import '../../../core/db/stores.dart';
import '../../../core/widgets/spacing.dart';
import '../../../core/widgets/window_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../stores/data/stores_db.dart' show saveStoreImage;
import '../../stores/ui/cover_photo.dart';
import '../../stores/ui/stores_screen.dart'
    show refuseTakenStoreName, storesPath;
import '../data/backup.dart';
import '../data/country_info.dart';
import '../data/seed.dart';
import 'data_pages.dart';
import 'form_kit.dart';
import 'settings_pages.dart';

const _steps = 4;

/// The new store's wizard (SET-R1, SET-B1): Language, Region, Store, Done.
/// Finishing writes every seed record in one transaction; the router then
/// registers the store and leaves the wizard for the destination named in
/// `?next=`. Cancel goes back to the Stores grid, which deletes the
/// unfinished file (Q16).
class WizardScreen extends ConsumerStatefulWidget {
  const WizardScreen({super.key});

  @override
  ConsumerState<WizardScreen> createState() => _WizardScreenState();
}

class _WizardScreenState extends ConsumerState<WizardScreen> {
  var _step = 0;
  // App-wide (Q10): the language already chosen, if any.
  late var _language =
      ref.read(storesProvider).value?.language ?? languageCodes.first;
  Uint8List? _cover;
  CountryInfo? _country;
  final _storeName = TextEditingController();
  final _abbr = TextEditingController();
  var _abbrEdited = false;
  var _busy = false;

  @override
  void dispose() {
    _storeName.dispose();
    _abbr.dispose();
    super.dispose();
  }

  bool get _canGoOn => switch (_step) {
    1 => _country != null,
    2 => _storeName.text.trim().isNotEmpty,
    _ => true,
  };

  /// Restores a backup instead of setting up: one kept on this device,
  /// also a deleted store's (Q13, Q14), or a file. With setup complete in
  /// the restored data, the router registers the store and leaves the
  /// wizard by itself.
  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    final formats = ref.read(formatsProvider);
    final kept = deviceBackups(await backupsRoot());
    if (!mounted) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          if (kept.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: SectionHeading(l.backupsOnDevice),
            ),
          for (final b in kept)
            ListTile(
              leading: const Icon(Icons.description_rounded),
              title: Text(b.store ?? b.file.uri.pathSegments.last),
              subtitle: Text(
                '${formats.date(b.taken)} ${formats.time(b.taken)}',
              ),
              onTap: () => Navigator.pop(context, b.file.path),
            ),
          ListTile(
            leading: const Icon(Icons.folder_open_rounded),
            title: Text(l.chooseFile),
            onTap: () async {
              final path = await pickBackupCopy();
              if (context.mounted) Navigator.pop(context, path);
            },
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _busy = true);
    final ok = await attempt(
      context,
      () => restoreAndReopen(ref, picked),
      done: l.restored,
    );
    if (!ok && mounted) setState(() => _busy = false);
  }

  /// Q21: a name another store has is refused before the last step.
  Future<void> _next() async {
    if (_step == 2 &&
        !await attempt(
          context,
          () => refuseTakenStoreName(ref, _storeName.text),
        )) {
      return;
    }
    if (mounted) setState(() => _step++);
  }

  Future<void> _finish(String next) async {
    setState(() => _busy = true);
    context.go('/wizard?next=$next');
    final db = ref.read(appDatabaseProvider);
    final ok = await attempt(context, () async {
      await ref
          .read(storesProvider.notifier)
          .setAppearance(language: _language);
      // Before the seed: setting it up is what lets the router enter.
      if (_cover case final cover?) await saveStoreImage(db, cover);
      await db.completeSetup(
        country: _country!,
        storeName: _storeName.text.trim(),
        abbr: _abbr.text.trim(),
      );
    });
    if (!ok && mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final countries = ref.watch(countryInfoProvider);
    // Preselects the device's country once the list is read: the
    // Philippines or the United States, else the United States (D-138).
    if (countries.value case final list? when _country == null) {
      final code =
          WidgetsBinding.instance.platformDispatcher.locale.countryCode;
      final here =
          list.where((c) => c.code == code).firstOrNull ??
          list.firstWhere((c) => c.code == 'US');
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => setState(() => _country = here),
      );
    }

    final step = switch (_step) {
      0 => _languageStep(l),
      1 => _regionStep(l, countries.value ?? []),
      2 => _storeStep(l),
      _ => _doneStep(l),
    };
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.stepOf(_step + 1, _steps),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        // The "Step n of 4" text above says it; a bare percentage would not.
        ExcludeSemantics(
          child: LinearProgressIndicator(value: (_step + 1) / _steps),
        ),
        const SizedBox(height: AppSpacing.lg),
        Flexible(child: SingleChildScrollView(child: step)),
        const SizedBox(height: AppSpacing.lg),
        if (_step < _steps - 1)
          Row(
            children: [
              if (_step > 0)
                TextButton(
                  onPressed: () => setState(() => _step--),
                  child: Text(l.back),
                ),
              const Spacer(),
              FilledButton(
                onPressed: _canGoOn && !_busy ? _next : null,
                child: Text(l.next),
              ),
            ],
          ),
      ],
    );

    final compact = WindowSize.of(context) == WindowSize.compact;
    // Q16: back to the grid; nothing of this store is kept.
    final cancel = TextButton(
      onPressed: _busy ? null : () => context.go(storesPath),
      child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
    );
    return Scaffold(
      appBar: compact
          ? AppBar(
              title: Text(l.wizardTitle),
              automaticallyImplyLeading: false,
              actions: [cancel],
            )
          : null,
      body: SafeArea(
        child: compact
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: content,
              )
            : Center(
                child: SizedBox(
                  width: 560,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.wizardTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),
                              cancel,
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Flexible(child: content),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _languageStep(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l.wizardLanguage, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AppSpacing.md),
      for (final code in languageCodes)
        ListTile(
          title: Text(languageName(code)),
          selected: code == _language,
          trailing: code == _language ? const Icon(Icons.check_rounded) : null,
          onTap: () => setState(() => _language = code),
        ),
      // A new device can take an old store's data instead of setting up
      // again (SET-R18). Setup is behind the wizard gate, so it starts here.
      const SizedBox(height: AppSpacing.lg),
      const Divider(),
      const SizedBox(height: AppSpacing.md),
      Text(l.wizardRestoreHint),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton.icon(
        onPressed: _busy ? null : _restore,
        icon: const Icon(Icons.restore_rounded),
        label: Text(l.restoreFromBackup),
      ),
    ],
  );

  Widget _regionStep(AppLocalizations l, List<CountryInfo> countries) {
    final country = _country;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.wizardRegion, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        // Two countries (D-138): a plain dropdown, no search (D-20).
        DropdownMenu<CountryInfo>(
          label: Text('${l.country} *'),
          initialSelection: country,
          expandedInsets: EdgeInsets.zero,
          onSelected: (c) => setState(() => _country = c),
          dropdownMenuEntries: [
            for (final c in countries)
              DropdownMenuEntry(value: c, label: c.name),
          ],
        ),
        // The currency is the country's; there is nothing to pick.
        if (country != null) ...[
          const SizedBox(height: AppSpacing.md),
          InputDecorator(
            decoration: InputDecoration(labelText: l.currency),
            child: Text(country.currencyLabel),
          ),
        ],
      ],
    );
  }

  Widget _storeStep(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l.wizardStore, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AppSpacing.md),
      TextField(
        controller: _storeName,
        decoration: InputDecoration(labelText: '${l.storeName} *'),
        textCapitalization: TextCapitalization.words,
        onChanged: (name) => setState(() {
          // Suggested from the initials until the owner edits it.
          if (!_abbrEdited) {
            _abbr.text = StoreProfile({'store_name': name}).abbr;
          }
        }),
      ),
      const SizedBox(height: AppSpacing.md),
      TextField(
        controller: _abbr,
        decoration: InputDecoration(labelText: l.abbreviation),
        onChanged: (_) => _abbrEdited = true,
      ),
      const SizedBox(height: AppSpacing.md),
      CoverPhotoField(
        image: _cover,
        onChanged: (image) => setState(() => _cover = image),
      ),
    ],
  );

  Widget _doneStep(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(l.wizardDone, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: AppSpacing.sm),
      Text(l.wizardDoneBody(_storeName.text.trim())),
      const SizedBox(height: AppSpacing.lg),
      FilledButton.icon(
        onPressed: _busy ? null : () => _finish('/pos'),
        icon: const Icon(Icons.point_of_sale_rounded),
        label: Text(l.openCashRegister),
      ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton.icon(
        onPressed: _busy ? null : () => _finish('/stock/item/new'),
        icon: const Icon(Icons.inventory_2_rounded),
        label: Text(l.addFirstItem),
      ),
      const SizedBox(height: AppSpacing.sm),
      TextButton(
        onPressed: _busy ? null : () => setState(() => _step--),
        child: Text(l.back),
      ),
    ],
  );
}
