import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A [MenuAnchor] that Back closes (D-10): Back never reached an open
/// menu, so it went to the page under it, and on the Stores grid left the
/// app. While open, the menu goes first in the Router's Back order.
class BackMenuAnchor extends StatefulWidget {
  const BackMenuAnchor({
    super.key,
    required this.builder,
    required this.menuChildren,
  });

  final MenuAnchorChildBuilder builder;
  final List<Widget> menuChildren;

  @override
  State<BackMenuAnchor> createState() => _BackMenuAnchorState();
}

class _BackMenuAnchorState extends State<BackMenuAnchor> {
  final _menu = MenuController();
  ChildBackButtonDispatcher? _back;

  void _opened() {
    final root = Router.maybeOf(context)?.backButtonDispatcher;
    if (root == null) return;
    _back = ChildBackButtonDispatcher(root)
      ..addCallback(() {
        _menu.close();
        return SynchronousFuture(true);
      })
      ..takePriority();
  }

  void _closed() {
    if (_back case final back?) back.parent.forget(back);
    _back = null;
  }

  @override
  void dispose() {
    _closed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MenuAnchor(
    controller: _menu,
    onOpen: _opened,
    onClose: _closed,
    builder: widget.builder,
    menuChildren: widget.menuChildren,
  );
}
