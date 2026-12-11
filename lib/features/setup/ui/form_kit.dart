import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/db/providers.dart';
import '../../../core/numbers/formats.dart';
import '../../../core/widgets/child_table.dart';
import '../../../core/widgets/large_title_scaffold.dart';
import '../../../core/widgets/spacing.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/window_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../stock/logic/stock_documents.dart';
import '../data/refusal.dart';

// The pieces every Setup page is built from (00-overview, section 7.1).

/// Blocking validation errors: an AlertDialog listing each problem. The form
/// behind it keeps its contents. Focus leaves the field first, so closing
/// the dialog does not reopen the keyboard. [detail] (an unexpected error's
/// raw text) stays folded under "Details" (finding 15).
Future<void> showProblems(
  BuildContext context,
  List<String> problems, {
  String? detail,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(AppLocalizations.of(context).problemsTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in problems)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text('• $p'),
              ),
            if (detail != null)
              ExpansionTile(
                title: Text(AppLocalizations.of(context).details),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                expandedAlignment: AlignmentDirectional.centerStart,
                children: [SelectableText(detail)],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
}

String refusalText(AppLocalizations l, RefusedException e, Formats f) {
  final d = e.detail ?? '';
  final a = e.args;
  String when(Object? at) => at == null
      ? ''
      : '${f.date(DateTime.parse('$at'))} ${f.time(DateTime.parse('$at'))}';
  return switch (e.reason) {
    Refusal.duplicateName => l.refusedDuplicateName,
    Refusal.referenced => l.refusedReferenced,
    Refusal.defaultPriceList => l.refusedDefaultPriceList,
    Refusal.seriesBelowUsed => l.refusedSeriesBelowUsed(d),
    Refusal.notABackup => l.refusedNotABackup,
    Refusal.backupTooNew => l.refusedBackupTooNew,
    Refusal.sessionOpen => l.refusedSessionOpen,
    Refusal.storeNameTaken => l.refusedStoreNameTaken(d),
    Refusal.storeRegisterOpen => l.refusedStoreRegisterOpen(d),
    Refusal.negativeStock => l.refusedNegativeStock(
      '${a[0]}',
      '${a[1]}',
      f.number(a[2]! as num),
      f.number(a[3]! as num),
      when(a[4]),
      '${a[5]}',
    ),
    Refusal.negativeBatch => l.refusedNegativeBatch(
      '${a[0]}',
      '${a[1]}',
      '${a[2]}',
      when(a[3]),
      '${a[4]}',
    ),
    Refusal.stockFrozen => l.refusedStockFrozen(
      d.isEmpty ? d : f.date(DateTime.parse(d)),
    ),
    Refusal.frozenField => l.lockedAfterStock,
    Refusal.hasVariantsLocked => l.refusedHasVariantsLocked,
    Refusal.template => l.refusedTemplate(d),
    Refusal.unitInUse => l.refusedUnitInUse(d),
    Refusal.barcodeTaken => l.refusedBarcodeTaken(d),
    Refusal.badBarcode => l.refusedBadBarcode(d),
    Refusal.overlappingPrice => l.importOverlappingPrice,
    Refusal.defaultWarehouse => l.refusedDefaultWarehouse,
    Refusal.warehouseHasLedger => l.refusedWarehouseHasLedger,
    Refusal.lineProblem => lineProblemMessage(
      l,
      a[0]! as int,
      a[1]! as LineProblem,
    ),
    Refusal.batchRequired => l.refusedBatchRequired(d),
    Refusal.serialRequired => l.refusedSerialRequired(d),
    Refusal.notEnoughEntries => l.refusedNotEnoughEntries(d),
    Refusal.expiredBatch => l.refusedExpiredBatch(d),
    Refusal.batchNotFound => l.refusedBatchNotFound(d),
    Refusal.expiryRequired => l.refusedExpiryRequired(d),
    Refusal.serialNotAvailable => l.refusedSerialNotAvailable(d),
    Refusal.serialExists => l.refusedSerialExists(d),
    Refusal.serialMovedSince => l.refusedSerialMovedSince(d),
    Refusal.docstatus => l.refusedDocstatus,
    Refusal.noOpenSession => l.refusedNoOpenSession,
    Refusal.anotherSessionOpen => l.refusedAnotherSessionOpen,
    Refusal.negativeOpeningAmount => l.refusedNegativeOpeningAmount,
    Refusal.emptyCart => l.refusedEmptyCart,
    Refusal.itemUnavailable => l.refusedItemUnavailable(
      '${a[0]}',
      '${a[1]}',
      f.number(a[2]! as num),
      f.number(a[3]! as num),
    ),
    Refusal.paymentShort => l.refusedPaymentShort(
      f.money(a[0]! as num),
      f.money(a[1]! as num),
    ),
    Refusal.nonCashOverpaid => l.refusedNonCashOverpaid,
    Refusal.notLatestClosing => l.refusedNotLatestClosing,
    Refusal.returnOriginal => l.refusedReturnOriginal,
    Refusal.nothingToReturn => l.refusedNothingToReturn,
    Refusal.returnTooMuch => l.refusedReturnTooMuch(
      a[0]! as int,
      f.number(a[1]! as num),
    ),
    Refusal.returnRate => l.refusedReturnRate(a[0]! as int),
    Refusal.returnEntries => l.refusedReturnEntries(a[0]! as int),
    Refusal.refundNotEqual => l.refusedRefundNotEqual(
      f.money(a[0]! as num),
      f.money(a[1]! as num),
    ),
    Refusal.modeDisabled => l.refusedModeDisabled(d),
    Refusal.cancelSessionClosed => l.refusedCancelSessionClosed,
    Refusal.cancelHasReturns => l.refusedCancelHasReturns,
    Refusal.negativeAmount => l.refusedNegativeAmount,
    Refusal.negativeTax => l.refusedNegativeTax,
    Refusal.saleDiscount => l.refusedSaleDiscount,
    Refusal.tooLarge => l.refusedTooLarge,
    Refusal.closingBeforeOpening => l.refusedClosingBeforeOpening,
  };
}

/// A line problem with its row; a fraction in ERPNext's own words (STK-R3).
String lineProblemMessage(AppLocalizations l, int row, LineProblem p) =>
    p == LineProblem.fraction
    ? l.lineFractionAt(row)
    : l.rowProblem(row, lineProblemText(l, p));

/// STK-R3, R6, R14, R23, R33, R38, R42: what is wrong with a document line.
String lineProblemText(AppLocalizations l, LineProblem p) => switch (p) {
  LineProblem.missingItem => l.lineMissingItem,
  LineProblem.qtyNotPositive => l.lineQtyNotPositive,
  LineProblem.sourceRequired => l.lineSourceRequired,
  LineProblem.targetRequired => l.lineTargetRequired,
  LineProblem.sameWarehouse => l.lineSameWarehouse,
  LineProblem.groupWarehouse => l.lineGroupWarehouse,
  LineProblem.fraction => l.lineFraction,
  LineProblem.itemDisabled => l.lineItemDisabled,
  LineProblem.itemEndOfLife => l.lineItemEndOfLife,
  LineProblem.itemTemplate => l.lineItemTemplate,
  LineProblem.itemNotStock => l.lineItemNotStock,
  LineProblem.zeroRate => l.lineZeroRate,
  LineProblem.serialCount => l.lineSerialCount,
  LineProblem.duplicateSerial => l.lineDuplicateSerial,
  LineProblem.entriesQty => l.lineEntriesQty,
  LineProblem.batchOrSerialItem => l.lineBatchOrSerialItem,
  LineProblem.duplicateRow => l.lineDuplicateRow,
  LineProblem.notSalesItem => l.lineNotSalesItem,
  LineProblem.discountAboveMax => l.lineDiscountAboveMax,
  LineProblem.belowValuationRate => l.lineBelowValuationRate,
  LineProblem.rateNegative => l.lineRateNegative,
  LineProblem.discountNegative => l.lineDiscountNegative,
  LineProblem.costNegative => l.lineCostNegative,
  LineProblem.tooManySerials => l.lineTooManySerials,
};

/// The error for an amount that must be 0 or more (D2), or null.
String? belowZero(AppLocalizations l, double v) =>
    v < 0 ? l.notBelowZero : null;

/// Runs [action]. A refusal is shown with [showProblems]; on success the
/// [done] message, if any, is shown in a SnackBar; any other error is shown
/// in the same dialog. True when it succeeded.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action, {
  String? done,
}) async {
  final l = AppLocalizations.of(context);
  final formats = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(formatsProvider);
  try {
    await action();
  } on RefusedException catch (e) {
    // A refusal is felt as well as read (finding 22).
    HapticFeedback.vibrate();
    if (context.mounted) {
      await showProblems(context, [refusalText(l, e, formats)]);
    }
    return false;
  } on RefusedAll catch (e) {
    HapticFeedback.vibrate();
    if (context.mounted) {
      await showProblems(context, [
        for (final x in e.all) refusalText(l, x, formats),
      ]);
    }
    return false;
  } catch (e) {
    // Anything else is shown too, so a failed save never passes silently.
    if (context.mounted) {
      await showProblems(context, [l.unexpectedError], detail: '$e');
    }
    return false;
  }
  if (done != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
  }
  return true;
}

/// Asks to confirm [action]; true when confirmed, false when cancelled or
/// dismissed. A [destructive] action never gets the primary role (buttons.md,
/// Role; Q13): see [chooseDestructive].
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  bool destructive = false,
}) async {
  if (destructive) {
    return await chooseDestructive(
          context,
          title: title,
          body: body,
          actions: [(action, true)],
        ) ??
        false;
  }
  final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}

/// Offers one or more destructive [actions], each a label and the value it
/// returns; null when cancelled or dismissed. On a phone they are the red
/// rows of an action sheet (alerts.md, Mobile), on wider windows red
/// TextButtons beside Cancel, which has the focus.
Future<T?> chooseDestructive<T>(
  BuildContext context, {
  required String title,
  required String body,
  required List<(String, T)> actions,
}) {
  final cancel = MaterialLocalizations.of(context).cancelButtonLabel;
  final error = Theme.of(context).colorScheme.error;
  if (WindowSize.of(context) == WindowSize.compact) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          for (final (label, value) in actions) ...[
            const Divider(height: 1),
            ListTile(
              title: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(color: error),
              ),
              onTap: () => Navigator.pop(context, value),
            ),
          ],
          const Divider(height: 1),
          ListTile(
            title: Text(cancel, textAlign: TextAlign.center),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context),
          child: Text(cancel),
        ),
        for (final (label, value) in actions)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: error),
            onPressed: () => Navigator.pop(context, value),
            child: Text(label),
          ),
      ],
    ),
  );
}

/// P-10: a form that checks its fields before saving and asks before Back
/// throws away changes. A change is a typed field (`Form.onChanged`) or a row
/// edited in a [ChildTable] ([FormChanged]).
// ponytail: a switch or dropdown alone does not count as a change (they are
// not FormFields); track them too if losing one tap ever matters.
mixin DiscardGuard<T extends StatefulWidget> on State<T> {
  GlobalKey<FormState> get formKey;
  var _dirty = false;

  /// [AutovalidateMode.always] once a Save is refused, so each field's error
  /// clears as it is fixed, as ERPNext clears a missing field's highlight
  /// (bug report 10 #4).
  var _autovalidate = AutovalidateMode.disabled;

  /// The fields in error since a refused Save, shown in the banner; it is
  /// recounted on every change until it reaches 0.
  var _errors = 0;

  void _changed() {
    final errors = _errors > 0
        ? formKey.currentState!.validateGranularly().length
        : 0;
    if (!_dirty || errors != _errors) {
      setState(() {
        _dirty = true;
        _errors = errors;
      });
    }
  }

  /// Saves through [save] once every field is valid. A field that is not
  /// (such as "Not a number.") stops it with no dialog (Q9): the fields show
  /// their errors, a banner counts them, and, as ERPNext's scroll_to_field,
  /// the first is brought into view on its [FormTab]. True from [save]
  /// clears the changes.
  Future<void> validateAndSave(Future<bool> Function() save) async {
    final invalid = formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      setState(() {
        _autovalidate = AutovalidateMode.always;
        _errors = invalid.length;
      });
      final field = invalid.first.context;
      if (field.findAncestorWidgetOfExactType<FormTab>() case final tab?) {
        DefaultTabController.of(field).animateTo(tab.index);
      }
      // Once the banner is laid out; only the field's own list scrolls, so a
      // tab switch in progress is left alone.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!field.mounted) return;
        Scrollable.maybeOf(field)?.position
            .ensureVisible(field.findRenderObject()!);
      });
      return;
    }
    if (await save() && mounted) setState(() => _dirty = false);
  }

  /// [child] wrapped in the form. With [editable] false (a submitted
  /// document) Back never asks.
  Widget guard(Widget child, {bool editable = true}) => PopScope(
    canPop: !_dirty || !editable,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final l = AppLocalizations.of(context);
      if (await confirm(
            context,
            title: l.unsavedChangesTitle,
            body: l.unsavedFormBody,
            action: l.discardChanges,
            destructive: true,
          ) &&
          mounted) {
        Navigator.of(context).pop();
      }
    },
    child: Column(
      children: [
        if (_errors > 0) _FixBanner(_errors),
        Expanded(
          child: NotificationListener<FormChanged>(
            onNotification: (_) {
              _changed();
              return true;
            },
            child: Form(
              key: formKey,
              autovalidateMode: _autovalidate,
              onChanged: _changed,
              child: child,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The count of fields to fix, above a refused form (Q9; feedback.md:
/// "Consider integrating status feedback into your interface"). TalkBack
/// reads each change.
class _FixBanner extends StatelessWidget {
  const _FixBanner(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(Icons.error_rounded, color: scheme.error),
              Expanded(
                child: Text(
                  AppLocalizations.of(context).fixFieldsToSave(count),
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tab [index] of a form in a TabBarView. It stays built while another tab
/// shows, so Save checks its fields too, and Save opens it when one of them
/// is in error.
class FormTab extends StatefulWidget {
  const FormTab({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<FormTab> createState() => _FormTabState();
}

class _FormTabState extends State<FormTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// A form view: the title and a Save FilledButton in the app bar, and the
/// sections as grouped inset sections ([groupedChildren]) in a scrolling
/// list, ending with a red "Delete {[thing]}" row when [onDelete] is set
/// (Q14). [onSave] runs only when every field is valid and answers whether
/// it saved. [status] shows as a chip above the sections, as Invoice detail
/// shows it: in the app bar it left the title no room at text size 2.0 (bug
/// report 10 #3).
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.children,
    this.onSave,
    this.onDelete,
    this.thing,
    this.formKey,
    this.actions = const [],
    this.status,
  }) : assert(onDelete == null || thing != null);

  final String title;
  final List<Widget> children;
  final Future<bool> Function()? onSave;
  final VoidCallback? onDelete;

  /// What the record is, such as "Mode of Payment", for the Delete row.
  final String? thing;
  final GlobalKey<FormState>? formKey;
  final List<Widget> actions;
  final String? status;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> with DiscardGuard {
  @override
  late final GlobalKey<FormState> formKey =
      widget.formKey ?? GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final onSave = widget.onSave;
    final grouped = Theme.of(context).colorScheme.surfaceDim;
    return Scaffold(
      backgroundColor: grouped,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: grouped,
        actions: [
          ...widget.actions,
          if (onSave != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: FilledButton(
                onPressed: () => validateAndSave(onSave),
                child: Text(l.save),
              ),
            ),
        ],
      ),
      body: guard(
        editable: onSave != null,
        ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (widget.status case final status?) ...[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusChip(status),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            ...groupedChildren(widget.children),
            if (widget.onDelete case final delete?)
              DeleteRow(thing: widget.thing!, onDelete: delete),
          ],
        ),
      ),
    );
  }
}

/// A record's red "Delete {[thing]}" row, in its own section at the end of
/// the form (Q14); [onDelete] confirms first.
class DeleteRow extends StatelessWidget {
  const DeleteRow({super.key, required this.thing, required this.onDelete});

  final String thing;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => GroupedSection(
    children: [
      ListTile(
        title: Text(
          AppLocalizations.of(context).deleteThing(thing),
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        onTap: onDelete,
      ),
    ],
  );
}

/// [children] as grouped inset sections (Q15): each [SectionHeading] starts
/// a section and becomes its header; what comes before the first heading is
/// a section with none. A [DeleteRow] is already a section of its own.
List<Widget> groupedChildren(List<Widget> children) {
  final out = <Widget>[];
  String? header;
  var run = <Widget>[];
  void close() {
    if (run.isNotEmpty) {
      out.add(
        GroupedSection(
          header: header,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: run,
              ),
            ),
          ],
        ),
      );
    }
    run = [];
  }

  for (final c in children) {
    switch (c) {
      case SectionHeading(:final text):
        close();
        header = text;
      case DeleteRow():
        close();
        header = null;
        out.add(c);
      default:
        run.add(c);
    }
  }
  close();
  return out;
}

/// A grouped inset section (lists-and-tables.md; Q15, Q29): an optional
/// [header], then rounded cells on the grouped background, with inset
/// separators between them.
class GroupedSection extends StatelessWidget {
  const GroupedSection({super.key, this.header, required this.children});

  final String? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header case final h?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  h,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Material(
            color: theme.colorScheme.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, c) in children.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: AppSpacing.md),
                  c,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The body of a row editor: fields, then Delete and Done, which stay below
/// the scrolling fields so Done is always on screen (bug report 6 #3). Done
/// checks the fields, then pops the sheet with true after [onDone]; a null
/// [onDone] disables it. A field in error stops Done as it stops Save: the
/// field is scrolled into view (bug report 8 #1) and a banner counts the
/// fields to fix, with no dialog (Q9). From then on the fields are checked as
/// they are typed, as after a refused Save (bug report 10 #4).
class RowEditorBody extends StatefulWidget {
  const RowEditorBody({
    super.key,
    required this.children,
    required this.onDone,
    this.onDelete,
    this.title,
  });

  final List<Widget> children;
  final VoidCallback? onDone;
  final VoidCallback? onDelete;
  final String? title;

  @override
  State<RowEditorBody> createState() => _RowEditorBodyState();
}

class _RowEditorBodyState extends State<RowEditorBody> {
  final _form = GlobalKey<FormState>();
  var _autovalidate = AutovalidateMode.disabled;
  var _errors = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final RowEditorBody(:children, :onDone, :onDelete, :title) = widget;
    return Form(
      key: _form,
      autovalidateMode: _autovalidate,
      onChanged: () {
        if (_errors > 0) {
          setState(
            () => _errors = _form.currentState!.validateGranularly().length,
          );
        }
      },
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_errors > 0) _FixBanner(_errors),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  0,
                ),
                children: [
                  if (title case final t?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(
                        t,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  for (final c in children)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: c,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  if (onDelete case final delete?)
                    TextButton.icon(
                      onPressed: () {
                        delete();
                        Navigator.pop(context, true);
                      },
                      icon: const Icon(Icons.delete_rounded),
                      label: Text(l.delete),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: onDone == null
                        ? null
                        : () {
                            final invalid = _form.currentState!
                                .validateGranularly();
                            if (invalid.isNotEmpty) {
                              setState(() {
                                _autovalidate = AutovalidateMode.always;
                                _errors = invalid.length;
                              });
                              Scrollable.ensureVisible(invalid.first.context);
                              return;
                            }
                            onDone();
                            Navigator.pop(context, true);
                          },
                    child: Text(l.done),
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

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Form fields in two columns when the pane is 600dp or wider (Medium and
/// up, 00-overview 7.2), in one column otherwise.
class FieldGrid extends StatelessWidget {
  const FieldGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final two = constraints.maxWidth >= 600;
      final width = two
          ? (constraints.maxWidth - AppSpacing.md) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// A locked field's reason: a lock icon and one line (01-setup, section 5).
class LockNote extends StatelessWidget {
  const LockNote(this.reason, {super.key});

  final String reason;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Row(
      children: [
        Icon(
          Icons.lock_rounded,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(child: Text(reason)),
      ],
    ),
  );
}

/// The list view of a master: a large title, "+" in the toolbar (Q12), a
/// search bar, the records, and an empty state that offers the same action.
class MasterList<T> extends StatefulWidget {
  const MasterList({
    super.key,
    required this.title,
    required this.rows,
    required this.labelOf,
    required this.onOpen,
    required this.onAdd,
    this.subtitleOf,
    this.isDisabled,
    this.trailingOf,
  });

  final String title;
  final AsyncValue<List<T>> rows;
  final String Function(T) labelOf;
  final String? Function(T)? subtitleOf;
  final bool Function(T)? isDisabled;

  /// A trailing widget, such as a document's status chip.
  final Widget Function(T)? trailingOf;
  final ValueChanged<T> onOpen;
  final VoidCallback onAdd;

  @override
  State<MasterList<T>> createState() => _MasterListState<T>();
}

class _MasterListState<T> extends State<MasterList<T>> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = widget.rows.value ?? [];
    final shown = [
      for (final r in rows)
        if (widget.labelOf(r).toLowerCase().contains(_query.toLowerCase())) r,
    ];
    return LargeTitleScaffold(
      title: widget.title,
      actions: [
        IconButton(
          onPressed: widget.onAdd,
          tooltip: l.addThing(widget.title),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
      slivers: switch (widget.rows) {
        AsyncError() => [sliverCentered(Text(l.unexpectedError))],
        AsyncData() when rows.isEmpty => [
          sliverCentered(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.emptyThing(widget.title)),
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.addThing(widget.title)),
                ),
              ],
            ),
          ),
        ],
        _ => [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: SearchBar(
                hintText: l.search,
                leading: const Icon(Icons.search_rounded),
                onChanged: (q) => setState(() => _query = q),
              ),
            ),
          ),
          SliverList.list(
            children: [
              for (final r in shown)
                ListTile(
                  title: Text(widget.labelOf(r)),
                  subtitle: switch (widget.subtitleOf?.call(r)) {
                    final s? => Text(s),
                    null => null,
                  },
                  trailing: (widget.isDisabled?.call(r) ?? false)
                      ? Chip(label: Text(l.disabled))
                      : widget.trailingOf?.call(r),
                  onTap: () => widget.onOpen(r),
                ),
            ],
          ),
        ],
      },
    );
  }
}
