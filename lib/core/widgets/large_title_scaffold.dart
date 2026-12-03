import 'package:material_ui/material_ui.dart';

import 'list_detail_pane.dart';
import 'window_size.dart';

/// A top-level or list screen whose large title collapses into the bar as
/// [slivers] scroll (toolbars.md, Phone: "Use a large title to help people
/// stay oriented as they navigate and scroll"; Q11).
///
/// At large text the bar is the standard one: the expanded title has a fixed
/// height, so a long title would be cut (Q25). Beside an open record it
/// implies no Back, which the record's own bar has (D-95).
class LargeTitleScaffold extends StatelessWidget {
  const LargeTitleScaffold({
    super.key,
    required this.title,
    required this.slivers,
    this.actions = const [],
    this.backgroundColor,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget> actions;

  /// The screen's and the bar's colour; the theme's when null.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final back = !ListDetailPane.besideDetail(context);
    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          if (largeText(context))
            SliverAppBar(
              pinned: true,
              title: Text(title),
              actions: actions,
              automaticallyImplyLeading: back,
              backgroundColor: backgroundColor,
            )
          else
            SliverAppBar.large(
              title: Text(title),
              actions: actions,
              automaticallyImplyLeading: back,
              backgroundColor: backgroundColor,
            ),
          ...slivers,
        ],
      ),
    );
  }
}

/// [child] centred in the space left below the bar: an empty, loading or
/// error state.
Widget sliverCentered(Widget child) =>
    SliverFillRemaining(hasScrollBody: false, child: Center(child: child));
