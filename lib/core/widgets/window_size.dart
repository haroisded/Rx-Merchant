import 'package:material_ui/material_ui.dart';

/// The Material 3 window size classes every layout switches on
/// (00-overview, section 7.2).
enum WindowSize {
  /// Under 600dp: bottom NavigationBar, one pane.
  compact,

  /// 600 to 839dp: NavigationRail with labels, one wide pane.
  medium,

  /// 840dp and up: NavigationRail with labels, two panes.
  expanded;

  /// Read from the app window, never from the device type or orientation.
  static WindowSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return compact;
    if (width < 840) return medium;
    return expanded;
  }
}

/// Text scale 1.5 or more (Apple Design Overhaul 00, section 4): layouts
/// stack, wrap or use fewer grid columns. Measured on 14sp because Android
/// scales text nonlinearly.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) >= 21;
