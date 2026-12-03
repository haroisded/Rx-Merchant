import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/app.dart';
import 'package:rx_merchant/features/setup/ui/form_kit.dart';

import '../../../core/widgets/pump.dart';

/// A button that asks [confirm] and records the answer in [answer].
Widget _asker(List<bool?> answer, {required bool destructive}) => Builder(
  builder: (context) => TextButton(
    onPressed: () async => answer.add(
      await confirm(
        context,
        title: 'Delete?',
        body: 'Delete Cash? This cannot be undone.',
        action: 'Delete',
        destructive: destructive,
      ),
    ),
    child: const Text('Ask'),
  ),
);

void main() {
  final error = AppTheme.light.colorScheme.error;

  // Q13, audit finding 6: a destructive action never gets the primary role.
  testWidgets('a phone confirms a destructive action in an action sheet', (
    tester,
  ) async {
    final answer = <bool?>[];
    await pumpInApp(tester, _asker(answer, destructive: true));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.widget<Text>(find.text('Delete')).style?.color, error);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(answer, [false]);

    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(answer, [false, true]);
  });

  testWidgets('a tablet confirms it in a dialog with a red TextButton', (
    tester,
  ) async {
    final answer = <bool?>[];
    await pumpInApp(tester, _asker(answer, destructive: true), width: 1000);
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    final delete = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Delete'),
    );
    expect(delete.style?.foregroundColor?.resolve({}), error);
    // A tap outside is Cancel.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(answer, [false]);
  });

  testWidgets('a non-destructive action stays the FilledButton', (
    tester,
  ) async {
    final answer = <bool?>[];
    await pumpInApp(tester, _asker(answer, destructive: false));
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Delete'), findsOneWidget);
  });

  // Q9, audit finding 7: field errors are shown in the form, not in a dialog.
  testWidgets('a refused Save counts the fields to fix in a banner', (
    tester,
  ) async {
    var saved = 0;
    String? required(String? v) => v!.isEmpty ? 'Required.' : null;
    await pumpInApp(
      tester,
      FormPage(
        title: 'Brand',
        thing: 'Brand',
        onSave: () async {
          saved++;
          return true;
        },
        onDelete: () {},
        children: [
          TextFormField(validator: required),
          TextFormField(validator: required),
        ],
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Fix 2 fields to save.'), findsOneWidget);
    expect(find.text('Required.'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).first, 'a');
    await tester.pump();
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, 'b');
    await tester.pump();
    expect(find.textContaining('to save.'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, 1);
  });

  // Q14, audit finding 10: Delete is a red row at the end, not in the bar.
  testWidgets('Delete is the last row of the form', (tester) async {
    var deleted = false;
    await pumpInApp(
      tester,
      FormPage(
        title: 'Cash',
        thing: 'Mode of Payment',
        onSave: () async => true,
        onDelete: () => deleted = true,
        children: const [SectionHeading('Details'), Text('A field')],
      ),
    );
    expect(find.byTooltip('Delete'), findsNothing);
    expect(
      tester.widget<Text>(find.text('Delete Mode of Payment')).style?.color,
      error,
    );
    expect(
      tester.getTopLeft(find.text('Delete Mode of Payment')).dy,
      greaterThan(tester.getTopLeft(find.text('A field')).dy),
    );
    await tester.tap(find.text('Delete Mode of Payment'));
    expect(deleted, isTrue);
  });

  // Q11, Q12: a large title, and Add in the toolbar instead of a FAB.
  for (final (scale, large) in [(1.0, true), (2.0, false)]) {
    testWidgets('a master list at text $scale: "+" in the bar, '
        '${large ? 'large' : 'standard'} title', (tester) async {
      await pumpInApp(
        tester,
        ProviderScope(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: MasterList<String>(
              title: 'Brand',
              rows: const AsyncData(['Acme']),
              labelOf: (s) => s,
              onOpen: (_) {},
              onAdd: () {},
            ),
          ),
        ),
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byTooltip('Add Brand'), findsOneWidget);
      // The expanded large title pushes the list below a 64dp bar.
      final top = tester.getTopLeft(find.byType(SearchBar)).dy;
      expect(top > 100, large);
      expect(tester.takeException(), isNull);
    });
  }
}
