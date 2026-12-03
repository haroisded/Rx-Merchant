import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/db/providers.dart';
import 'core/widgets/status_colors.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';

/// One appearance's colour tokens (Apple Design Overhaul 00, section 4):
/// solid values, contrast checked in test/app_theme_test.dart.
class _Tokens {
  const _Tokens({
    required this.brightness,
    required this.grouped,
    required this.cell,
    required this.cell2,
    required this.label,
    required this.label2,
    required this.separator,
    required this.accent,
    required this.onFill,
    required this.inverseAccent,
    required this.error,
    required this.success,
    required this.warning,
    required this.chart2,
    required this.chart3,
    required this.tints,
  });

  final Brightness brightness;
  final Color grouped, cell, cell2, label, label2, separator;
  final Color accent;

  /// Text and icons on a filled accent, error or chart colour.
  final Color onFill;

  /// The other appearance's accent, on the inverse surface (snack bars).
  final Color inverseAccent;
  final Color error, success, warning;

  /// Chart hues that carry no status.
  final Color chart2, chart3;
  final _Tints tints;
}

/// Container tints; the label colour is drawn on them.
typedef _Tints = ({
  Color accent,
  Color error,
  Color success,
  Color warning,
  Color chart3,
});

const _lightTints = (
  accent: Color(0xFFE3ECFB),
  error: Color(0xFFFDE7E7),
  success: Color(0xFFE1F3E8),
  warning: Color(0xFFFDF0DC),
  chart3: Color(0xFFF1E6F7),
);
const _darkTints = (
  accent: Color(0xFF1B2E4F),
  error: Color(0xFF4A1C1C),
  success: Color(0xFF173A27),
  warning: Color(0xFF3D2C0F),
  chart3: Color(0xFF3A2547),
);

/// The app's four themes: light and dark, each with an increased-contrast
/// variant. Widgets take every colour from `Theme.of(context).colorScheme`
/// or [StatusColors]; the tokens below are the only colour values.
abstract final class AppTheme {
  static final light = _from(
    const _Tokens(
      brightness: Brightness.light,
      grouped: Color(0xFFF2F2F7),
      cell: Colors.white,
      cell2: Color(0xFFF7F7F9),
      label: Colors.black,
      label2: Color(0xFF636366),
      separator: Color(0xFFC6C6C8),
      accent: Color(0xFF1A5FD0),
      onFill: Colors.white,
      inverseAccent: Color(0xFF5E9CFF),
      error: Color(0xFFC62828),
      success: Color(0xFF1B7A4B),
      warning: Color(0xFF9A5B00),
      chart2: Color(0xFF5856D6),
      chart3: Color(0xFF8944AB),
      tints: _lightTints,
    ),
  );

  // White on the dark accent is 2.9:1, so text on fills is black.
  static final dark = _from(
    const _Tokens(
      brightness: Brightness.dark,
      grouped: Colors.black,
      cell: Color(0xFF1C1C1E),
      cell2: Color(0xFF2C2C2E),
      label: Colors.white,
      label2: Color(0xFF98989F),
      separator: Color(0xFF38383A),
      accent: Color(0xFF5E9CFF),
      onFill: Colors.black,
      inverseAccent: Color(0xFF1A5FD0),
      error: Color(0xFFFF6B6B),
      success: Color(0xFF4CD08A),
      warning: Color(0xFFFFB340),
      chart2: Color(0xFF8E8CFF),
      chart3: Color(0xFFD18CF0),
      tints: _darkTints,
    ),
  );

  static final hcLight = _from(
    const _Tokens(
      brightness: Brightness.light,
      grouped: Color(0xFFE5E5EA),
      cell: Colors.white,
      cell2: Color(0xFFF2F2F7),
      label: Colors.black,
      label2: Color(0xFF3A3A3C),
      separator: Color(0xFF8E8E93),
      accent: Color(0xFF0B3F91),
      onFill: Colors.white,
      inverseAccent: Color(0xFFA9C9FF),
      error: Color(0xFF8E1B1B),
      success: Color(0xFF0E5A35),
      warning: Color(0xFF6B3F00),
      chart2: Color(0xFF3634A3),
      chart3: Color(0xFF5E2A78),
      tints: _lightTints,
    ),
  );

  static final hcDark = _from(
    const _Tokens(
      brightness: Brightness.dark,
      grouped: Colors.black,
      cell: Color(0xFF1C1C1E),
      cell2: Color(0xFF2C2C2E),
      label: Colors.white,
      label2: Color(0xFFD1D1D6),
      separator: Color(0xFF636366),
      accent: Color(0xFFA9C9FF),
      onFill: Colors.black,
      inverseAccent: Color(0xFF0B3F91),
      error: Color(0xFFFFA3A3),
      success: Color(0xFF8BE3B4),
      warning: Color(0xFFFFD08A),
      chart2: Color(0xFFB8B7FF),
      chart3: Color(0xFFE6BDF7),
      tints: _darkTints,
    ),
  );

  static ThemeData _from(_Tokens t) {
    const clear = Colors.transparent;
    // Every role is set: no seed, so no generated tint leaks in.
    final scheme = ColorScheme(
      brightness: t.brightness,
      primary: t.accent,
      onPrimary: t.onFill,
      primaryContainer: t.tints.accent,
      onPrimaryContainer: t.label,
      // The selection tint: chips, segmented buttons, the chosen payment.
      secondaryContainer: t.tints.accent,
      onSecondaryContainer: t.label,
      secondary: t.chart2,
      onSecondary: t.onFill,
      tertiary: t.chart3,
      onTertiary: t.onFill,
      tertiaryContainer: t.tints.chart3,
      onTertiaryContainer: t.label,
      error: t.error,
      onError: t.onFill,
      errorContainer: t.tints.error,
      onErrorContainer: t.label,
      surface: t.cell,
      onSurface: t.label,
      onSurfaceVariant: t.label2,
      surfaceDim: t.grouped,
      surfaceBright: t.cell,
      surfaceContainerLowest: t.cell,
      surfaceContainerLow: t.cell,
      surfaceContainer: t.cell2,
      surfaceContainerHigh: t.cell2,
      surfaceContainerHighest: t.grouped,
      // Field borders and switch outlines need 3:1; the separator is for
      // dividers only.
      outline: t.label2,
      outlineVariant: t.separator,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: t.label,
      onInverseSurface: t.cell,
      inversePrimary: t.inverseAccent,
      surfaceTint: clear,
    );
    final theme = ThemeData(
      colorScheme: scheme,
      extensions: [
        StatusColors(
          success: t.success,
          warning: t.warning,
          successContainer: t.tints.success,
          warningContainer: t.tints.warning,
        ),
      ],
      // Form fields are outlined everywhere (section 7.1, "Form view").
      // An error wraps instead of ending in "…" on a narrow phone.
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        errorMaxLines: 3,
      ),
    );
    // textTheme has colours but no sizes until Theme.of merges in the
    // typography's sizes; the same merge is done here.
    TextStyle sized(TextStyle? Function(TextTheme) pick, Color color) =>
        pick(theme.typography.englishLike)!
            .merge(pick(theme.textTheme))
            .copyWith(color: color);
    // [on] when selected, [off] otherwise; a disabled state keeps
    // Material's default.
    WidgetStateProperty<T?> bySelection<T>(T on, T off) =>
        WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? null
              : s.contains(WidgetState.selected)
              ? on
              : off,
        );

    return theme.copyWith(
      scaffoldBackgroundColor: t.cell,
      // A chevron for Back (Q16).
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const Icon(Icons.arrow_back_ios_new_rounded),
      ),
      // Material 3 draws a list row's trailing text (a line amount, a
      // quantity) in labelSmall; it reads at body size, like the totals.
      listTileTheme: ListTileThemeData(
        leadingAndTrailingTextStyle: sized((x) => x.bodyMedium, t.label),
      ),
      // Solid bars, no indicator pill: the accent marks the selection.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: t.cell,
        surfaceTintColor: clear,
        elevation: 0,
        indicatorColor: clear,
        iconTheme: bySelection(
          IconThemeData(color: t.accent),
          IconThemeData(color: t.label2),
        ),
        labelTextStyle: bySelection(
          sized((x) => x.labelMedium, t.accent),
          sized((x) => x.labelMedium, t.label2),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: t.cell,
        elevation: 0,
        useIndicator: false,
        selectedIconTheme: IconThemeData(color: t.accent),
        unselectedIconTheme: IconThemeData(color: t.label2),
        selectedLabelTextStyle: sized((x) => x.labelMedium, t.accent),
        unselectedLabelTextStyle: sized((x) => x.labelMedium, t.label2),
      ),
      // Flat, with a hairline edge; each Card variant keeps its own fill.
      cardTheme: CardThemeData(
        elevation: 0,
        surfaceTintColor: clear,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          side: BorderSide(color: t.separator),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.cell2,
        modalBackgroundColor: t.cell2,
        surfaceTintColor: clear,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.cell2,
        surfaceTintColor: clear,
      ),
      // Accent track, no thumb icon.
      switchTheme: SwitchThemeData(
        trackColor: bySelection(t.accent, t.grouped),
        thumbColor: bySelection(t.onFill, t.label2),
      ),
      dividerTheme: DividerThemeData(color: t.separator),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: _MotionAwareTransitions()},
      ),
    );
  }
}

/// Android's default page transition, or a plain fade when "Remove
/// animations" is on (finding 18; accessibility.md › Cognitive: "Replacing
/// transitions in x-, y-, and z-axes with fades to avoid motion").
class _MotionAwareTransitions extends PageTransitionsBuilder {
  const _MotionAwareTransitions();

  static const _android = PredictiveBackPageTransitionsBuilder();

  @override
  DelegatedTransitionBuilder? get delegatedTransition {
    final android = _android.delegatedTransition;
    if (android == null) return null;
    return (context, animation, secondary, allowSnapshotting, child) =>
        MediaQuery.disableAnimationsOf(context)
        ? child
        : android(context, animation, secondary, allowSnapshotting, child);
  }

  @override
  Duration get transitionDuration => _android.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _android.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.disableAnimationsOf(context)
      ? FadeTransition(opacity: animation, child: child)
      : _android.buildTransitions(
          route,
          context,
          animation,
          secondaryAnimation,
          child,
        );
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final system = ref.watch(systemSettingsProvider).value;
    // Android never sets Flutter's high-contrast flag, so System Settings'
    // Increase Contrast switches the themes too.
    final contrast = system?.increaseContrast ?? false;
    return MaterialApp.router(
      routerConfig: ref.watch(routerProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: contrast ? AppTheme.hcLight : AppTheme.light,
      darkTheme: contrast ? AppTheme.hcDark : AppTheme.dark,
      highContrastTheme: AppTheme.hcLight,
      highContrastDarkTheme: AppTheme.hcDark,
      // System Settings' Language; the device language until it is read.
      locale: switch (system?.language) {
        final code? => Locale(code),
        null => null,
      },
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
