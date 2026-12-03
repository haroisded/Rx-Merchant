import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/core/widgets/status_colors.dart';

/// WCAG contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  // Apple Design Overhaul 00, section 4: every pair at least 4.5:1, measured
  // on the real colours.
  final themes = {
    'light': AppTheme.light,
    'dark': AppTheme.dark,
    'high-contrast light': AppTheme.hcLight,
    'high-contrast dark': AppTheme.hcDark,
  };

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test('$name: text pairs are at least 4.5:1, with no tint', () {
      final s = theme.colorScheme;
      final status = theme.extension<StatusColors>()!;
      final pairs = {
        'label on cell': (s.onSurface, s.surface),
        'label on grouped background': (s.onSurface, s.surfaceDim),
        'label 2 on cell': (s.onSurfaceVariant, s.surface),
        'label 2 on cell 2': (s.onSurfaceVariant, s.surfaceContainer),
        'accent on cell': (s.primary, s.surface),
        'text on accent': (s.onPrimary, s.primary),
        'error on cell': (s.error, s.surface),
        'success on cell': (status.success, s.surface),
        'warning on cell': (status.warning, s.surface),
        'label on a status tint': (s.onSurface, status.successContainer),
        'snack bar action': (s.inversePrimary, s.inverseSurface),
      };
      for (final MapEntry(key: pair, value: (fg, bg)) in pairs.entries) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: pair);
      }
      expect(s.surfaceTint.a, 0);
    });
  }

  test('the contrast formula matches a known value', () {
    expect(
      contrast(const Color(0xFF636366), const Color(0xFFFFFFFF)),
      closeTo(5.99, 0.01),
    );
  });

  // Hard Audit finding 18: "Remove animations" gets a fade, no movement.
  for (final reduced in [false, true]) {
    testWidgets('a new page ${reduced ? 'fades in' : 'moves in'} when '
        '"Remove animations" is ${reduced ? 'on' : 'off'}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduced);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const Text('Next')),
              ),
              child: const Text('Go'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final moving = find.ancestor(
        of: find.text('Next'),
        matching: find.byWidgetPredicate(
          (w) =>
              w is SlideTransition ||
              w is ScaleTransition ||
              (w is Transform && !w.transform.isIdentity()),
        ),
      );
      expect(moving, reduced ? findsNothing : findsWidgets);
      expect(
        find.ancestor(
          of: find.text('Next'),
          matching: find.byType(FadeTransition),
        ),
        findsWidgets,
      );
    });
  }
}
