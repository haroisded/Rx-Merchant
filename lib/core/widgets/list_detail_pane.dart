import 'package:material_ui/material_ui.dart';

import 'window_size.dart';

const double _listWidth = 360;

/// List view and form view of one record type (00-overview, section 7.2).
///
/// On an expanded window the [list] sits on the left and the [detail] on the
/// right. On smaller windows there is one pane: the [detail] when a record is
/// open, otherwise the [list]. Pass `detail: null` when nothing is selected;
/// the route decides, so Back returns from the detail to the list.
class ListDetailPane extends StatelessWidget {
  const ListDetailPane({super.key, required this.list, this.detail});

  final Widget list;
  final Widget? detail;

  /// True in a list shown beside its open record. Its AppBar leaves Back to
  /// the record's, which pops the same route (bug report 4: two arrows).
  static bool besideDetail(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BesideDetail>()?.value ??
      false;

  @override
  Widget build(BuildContext context) {
    if (WindowSize.of(context) != WindowSize.expanded) return detail ?? list;
    return Row(
      children: [
        SizedBox(
          width: _listWidth,
          // Always wrapped, so opening a record keeps the list's state.
          child: _BesideDetail(value: detail != null, child: list),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: detail ?? const SizedBox.shrink()),
      ],
    );
  }
}

class _BesideDetail extends InheritedWidget {
  const _BesideDetail({required this.value, required super.child});

  final bool value;

  @override
  bool updateShouldNotify(_BesideDetail oldWidget) => value != oldWidget.value;
}
