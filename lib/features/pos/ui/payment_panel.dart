import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/providers.dart';
import '../../../core/widgets/spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../setup/ui/form_kit.dart';
import '../../setup/ui/simple_masters.dart' show modesOfPaymentProvider;
import '../logic/sale.dart';
import '../logic/totals.dart';
import 'pos_providers.dart';
import 'pos_widgets.dart';

/// POS-R15: the Default Mode of Payment of POS Settings, else the first
/// enabled mode of Type Cash (SET-R14).
ModeOfPaymentData? defaultMode(List<ModeOfPaymentData> enabled, String name) =>
    enabled.where((m) => m.name == name).firstOrNull ??
    enabled.where((m) => m.type == 'Cash').firstOrNull ??
    enabled.firstOrNull;

/// The payment panel (POS-R15): one card per enabled Mode of Payment (a tap
/// opens a number pad for it), Grand Total, Paid Amount, To Be Paid or
/// Change, and Complete Order. [onDone] gets the submitted sale and name.
class PaymentPanel extends ConsumerStatefulWidget {
  const PaymentPanel({super.key, required this.onDone, this.onBack});

  final ValueChanged<Submitted> onDone;
  final VoidCallback? onBack;

  @override
  ConsumerState<PaymentPanel> createState() => _PaymentPanelState();
}

class _PaymentPanelState extends ConsumerState<PaymentPanel> {
  int? _mode;
  var _typed = '';
  var _prefilled = false;

  /// Set Grand Total to Default Payment Method: the default mode starts
  /// with the amount to pay, unless another mode already holds an amount.
  void _prefill(List<ModeOfPaymentData> modes, Sale sale, Totals totals) {
    if (_prefilled || modes.isEmpty) return;
    _prefilled = true;
    final mode = defaultMode(
      modes,
      ref.read(posSettingsProvider).defaultModeOfPayment,
    );
    _mode = mode?.id;
    if (mode == null ||
        !ref.read(posSettingsProvider).setGrandTotalToDefaultMop ||
        sale.payments.entries.any((p) => p.key != mode.id && p.value != 0)) {
      return;
    }
    Future.microtask(
      () => ref.read(cartProvider.notifier).setPayment(mode.id, totals.toPay),
    );
  }

  /// Selecting an empty mode fills it with what is still due, then opens
  /// the number pad for it in a bottom sheet, so Checkout itself fits a
  /// small phone.
  Future<void> _select(ModeOfPaymentData mode, Sale sale, double due) async {
    setState(() {
      _mode = mode.id;
      _typed = '';
    });
    if ((sale.payments[mode.id] ?? 0) == 0 && due > 0) {
      ref.read(cartProvider.notifier).setPayment(mode.id, due);
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Consumer(
            builder: (context, ref, _) {
              final formats = ref.watch(formatsProvider);
              final paid = ref.watch(cartProvider).value?.payments[mode.id];
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TotalRow(mode.name, formats.money(paid ?? 0), strong: true),
                  const SizedBox(height: AppSpacing.sm),
                  NumberPad(onKey: _key),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      MaterialLocalizations.of(context).okButtonLabel,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _key(String k) {
    final mode = _mode;
    if (mode == null) return;
    _typed = padInput(_typed, k);
    ref
        .read(cartProvider.notifier)
        .setPayment(mode, double.tryParse(_typed) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sale = ref.watch(cartProvider).value;
    final totals = ref.watch(cartTotalsProvider);
    final formats = ref.watch(formatsProvider);
    final modes = [
      for (final m
          in ref.watch(modesOfPaymentProvider).value ??
              const <ModeOfPaymentData>[])
        if (m.enabled == 1) m,
    ];
    if (sale == null || totals == null) {
      return const Center(child: CircularProgressIndicator());
    }
    _prefill(modes, sale, totals);
    final paid = settle(
      totals.toPay,
      [
        for (final m in modes)
          (amount: sale.payments[m.id] ?? 0, cash: m.type == 'Cash'),
      ],
      precision: formats.system.currencyPrecision,
      method: formats.rounding,
    );
    final due = totals.toPay - paid.paid;
    final scheme = Theme.of(context).colorScheme;
    // Complete Order sits below the scrolling part, so it is always on
    // screen; the width cap keeps the panel readable on a tablet's wide pane.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Row(
                    children: [
                      if (widget.onBack != null)
                        IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed: widget.onBack,
                          icon: const Icon(Icons.arrow_back),
                        ),
                      Flexible(
                        child: Text(
                          l.checkout,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final m in modes)
                    Card(
                      color: m.id == _mode ? scheme.secondaryContainer : null,
                      // The icon tells the selected mode apart without
                      // relying on the card's colour.
                      child: ListTile(
                        selected: m.id == _mode,
                        leading: Icon(
                          m.id == _mode
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                        ),
                        title: Text(m.name),
                        trailing: Text(
                          formats.money(sale.payments[m.id] ?? 0),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        onTap: () => _select(m, sale, due),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  TotalRow(
                    l.grandTotal,
                    formats.money(totals.grandTotal),
                    strong: !totals.rounded,
                  ),
                  if (totals.rounded)
                    TotalRow(
                      l.roundedTotal,
                      formats.money(totals.roundedTotal),
                      strong: true,
                    ),
                  TotalRow(l.paidAmount, formats.money(paid.paid)),
                  if (paid.change > 0)
                    TotalRow(
                      l.changeAmount,
                      formats.money(paid.change),
                      strong: true,
                    )
                  else
                    TotalRow(l.toBePaid, formats.money(due > 0 ? due : 0)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Beside the button it disables, so it is never scrolled
                  // away (bug report 6 #2), in at most a third of the screen (a
                  // longer one scrolls); an icon, not only the colour,
                  // marks it.
                  if (paid.nonCashOver)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height / 3,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          spacing: AppSpacing.sm,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline, color: scheme.error),
                            Expanded(
                              child: Text(
                                l.refusedNonCashOverpaid,
                                style: TextStyle(color: scheme.error),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: paid.short || paid.nonCashOver
                        ? null
                        : () async {
                            Submitted? done;
                            final ok = await attempt(context, () async {
                              done = await ref
                                  .read(cartProvider.notifier)
                                  .submit();
                            });
                            if (ok && done != null) widget.onDone(done!);
                          },
                    child: Text(l.completeOrder),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
