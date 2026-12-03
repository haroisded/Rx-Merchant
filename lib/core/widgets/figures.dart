import 'package:material_ui/material_ui.dart';

/// [style] with tabular figures, so money and quantities line up digit for
/// digit in columns and totals (Apple Design Overhaul S4-4). Without a
/// [style] it only adds the feature to the inherited text style.
TextStyle tabular([TextStyle? style]) => (style ?? const TextStyle()).copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);
