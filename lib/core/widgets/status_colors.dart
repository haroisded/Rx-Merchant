import 'package:material_ui/material_ui.dart';

/// The theme's chart series colours (P-22); series i keeps colour i.
List<Color> chartColors(BuildContext context) => StatusColors.of(context).chart;

/// Status colours: success and warning (error is in the ColorScheme), and
/// the chart series. Green, orange and red mean status only; blue is for
/// actions, selection and links (Apple Design Overhaul 00, section 4).
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.warning,
    required this.successContainer,
    required this.warningContainer,
    required this.chart,
  });

  final Color success;
  final Color warning;

  /// Tints for a chip or banner; text on them is the label colour.
  final Color successContainer;
  final Color warningContainer;

  /// Chart series, in fixed order: no accent and no status hue.
  final List<Color> chart;

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>()!;

  @override
  StatusColors copyWith({
    Color? success,
    Color? warning,
    Color? successContainer,
    Color? warningContainer,
    List<Color>? chart,
  }) => StatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    successContainer: successContainer ?? this.successContainer,
    warningContainer: warningContainer ?? this.warningContainer,
    chart: chart ?? this.chart,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          success: Color.lerp(success, other.success, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
          successContainer: Color.lerp(
            successContainer,
            other.successContainer,
            t,
          )!,
          warningContainer: Color.lerp(
            warningContainer,
            other.warningContainer,
            t,
          )!,
          chart: [
            for (final (i, c) in chart.indexed)
              Color.lerp(c, other.chart[i], t)!,
          ],
        );
}
