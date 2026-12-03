import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'window_size.dart';

// Material 3 modal side sheet: at most 400dp wide, large corner on its
// leading edge.
const double _sideSheetWidth = 400;
const double _sideSheetRadius = 16;

/// Opens a row editor the way ERPNext's pencil icon does (00-overview,
/// section 7.1, "Child table"): a bottom sheet on a compact window, a side
/// sheet on the trailing edge otherwise, or on the [leading] edge when what
/// stays visible is on the trailing side (the Cash Register's cart).
/// Completes with the value the editor pops, or null when dismissed.
///
/// With [detent], the bottom sheet opens at half height and drags up to
/// full (sheets.md › Mobile, the medium detent); the editor's primary
/// scroll view and the grabber drive the drag ([_DetentSheet]).
Future<R?> showRowEditor<R>(
  BuildContext context,
  WidgetBuilder builder, {
  bool leading = false,
  bool detent = false,
}) {
  if (WindowSize.of(context) == WindowSize.compact) {
    // Keeps the editor's fields above the on-screen keyboard, and its
    // buttons above the system navigation bar.
    Widget body(BuildContext context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: builder(context)),
    );
    return showModalBottomSheet<R>(
      context: context,
      // Over the tab bar, as the side sheet is over the rail: the sheet gets
      // the whole height, and a tab cannot be tapped while it is open (bug
      // report 6 #3).
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      // The modal handle only drags down; a detent sheet has its own.
      showDragHandle: !detent,
      // No slide up when "Remove animations" is on (finding 18).
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: detent ? (context) => _DetentSheet(builder: body) : body,
    );
  }
  // Flutter's Material library has no side sheet widget.
  return showGeneralDialog<R>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    pageBuilder: (context, _, _) => Align(
      alignment: leading
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: leading
              ? const BorderRadiusDirectional.horizontal(
                  end: Radius.circular(_sideSheetRadius),
                )
              : const BorderRadiusDirectional.horizontal(
                  start: Radius.circular(_sideSheetRadius),
                ),
        ),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          child: SizedBox(
            width: _sideSheetWidth,
            height: double.infinity,
            child: builder(context),
          ),
        ),
      ),
    ),
    // A fade when "Remove animations" is on (finding 18).
    transitionBuilder: (context, animation, _, child) =>
        MediaQuery.disableAnimationsOf(context)
        ? FadeTransition(opacity: animation, child: child)
        : SlideTransition(
            position:
                Tween(
                  begin: Offset(leading ? -1 : 1, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            textDirection: Directionality.of(context),
            child: child,
          ),
  );
}

/// A bottom sheet with a medium detent: half height, or full. The content
/// scrolling or the grabber resizes it (sheets.md: "drag the grabber … tap
/// it to cycle through the detents"); a drag snaps to the nearer height and
/// a tap on the grabber switches between the two.
class _DetentSheet extends StatefulWidget {
  const _DetentSheet({required this.builder});

  final WidgetBuilder builder;

  @override
  State<_DetentSheet> createState() => _DetentSheetState();
}

class _DetentSheetState extends State<_DetentSheet> {
  static const _half = 0.5;
  final _sheet = DraggableScrollableController();

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  bool get _full => _sheet.isAttached && _sheet.size > (1 + _half) / 2;

  void _snap(double to) => _sheet.animateTo(
    to,
    duration: MediaQuery.disableAnimationsOf(context)
        ? const Duration(milliseconds: 1)
        : const Duration(milliseconds: 200),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final m = MaterialLocalizations.of(context);
    final grabber = ListenableBuilder(
      listenable: _sheet,
      builder: (context, _) => Semantics(
        button: true,
        label: _full ? m.expandedIconTapHint : m.collapsedIconTapHint,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _snap(_full ? _half : 1),
          onVerticalDragUpdate: (d) => _sheet.jumpTo(
            (_sheet.size - d.primaryDelta! / _sheet.sizeToPixels(1)).clamp(
              _half,
              1.0,
            ),
          ),
          onVerticalDragEnd: (_) => _snap(_full ? 1 : _half),
          child: SizedBox(
            height: 48,
            child: Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return DraggableScrollableSheet(
      controller: _sheet,
      expand: false,
      initialChildSize: _half,
      minChildSize: _half,
      snap: true,
      // Back at half height is a detent, not a dismissal.
      shouldCloseOnMinExtent: false,
      builder: (context, scroll) => Column(
        children: [
          grabber,
          Expanded(
            child: PrimaryScrollController(
              controller: scroll,
              child: widget.builder(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sent up from a [ChildTable] when a row editor changed a row, so the form
/// around it knows it has unsaved changes.
class FormChanged extends Notification {
  const FormChanged();
}

/// The rows that belong to one parent record, shown inside its form.
///
/// Tapping a row opens it in [showRowEditor]; "Add Row" opens the editor with
/// no row. The editor saves through the form's own callbacks and pops itself,
/// with true when it changed the rows (then [FormChanged] is sent).
/// [readOnly] is for a submitted or cancelled document: rows still open (the
/// editor shows them read-only) but none can be added.
class ChildTable<T> extends StatelessWidget {
  const ChildTable({
    super.key,
    required this.rows,
    required this.rowBuilder,
    required this.editorBuilder,
    this.readOnly = false,
  });

  final List<T> rows;
  final Widget Function(BuildContext context, T row) rowBuilder;

  /// Builds the row editor. `row` is null for a new row.
  final Widget Function(BuildContext context, T? row) editorBuilder;
  final bool readOnly;

  Future<void> _edit(BuildContext context, T? row) async {
    final changed = await showRowEditor<bool>(
      context,
      (context) => editorBuilder(context, row),
    );
    if (changed == true && context.mounted) {
      const FormChanged().dispatch(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final row in rows)
          InkWell(
            onTap: () => _edit(context, row),
            child: rowBuilder(context, row),
          ),
        if (!readOnly)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _edit(context, null),
              icon: const Icon(Icons.add_rounded),
              label: Text(AppLocalizations.of(context).addRow),
            ),
          ),
      ],
    );
  }
}
