import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/widgets/child_table.dart';
import 'package:rx_merchant/features/setup/ui/form_kit.dart';

import 'pump.dart';

void main() {
  Widget table({bool readOnly = false}) => ChildTable<String>(
    rows: const ['Row A', 'Row B'],
    readOnly: readOnly,
    rowBuilder: (context, row) => ListTile(title: Text(row)),
    editorBuilder: (context, row) => SizedBox.expand(
      key: const Key('editor'),
      child: Text(row == null ? 'EDITING NEW' : 'EDITING $row'),
    ),
  );

  testWidgets('lists every row', (tester) async {
    await pumpInApp(tester, table());

    expect(find.text('Row A'), findsOneWidget);
    expect(find.text('Row B'), findsOneWidget);
  });

  testWidgets('compact: tapping a row opens its editor in a bottom sheet', (
    tester,
  ) async {
    await pumpInApp(tester, table());

    await tester.tap(find.text('Row B'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('EDITING Row B'), findsOneWidget);
  });

  testWidgets('wider: tapping a row opens its editor in a side sheet', (
    tester,
  ) async {
    await pumpInApp(tester, table(), width: 900);

    await tester.tap(find.text('Row A'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('EDITING Row A'), findsOneWidget);
    final sheet = tester.getRect(find.byKey(const Key('editor')));
    expect(sheet.right, 900, reason: 'the sheet sits on the trailing edge');
    expect(sheet.width, lessThanOrEqualTo(400));
  });

  testWidgets('Add Row opens the editor with no row', (tester) async {
    await pumpInApp(tester, table());

    await tester.tap(find.text('Add Row'));
    await tester.pumpAndSettle();

    expect(find.text('EDITING NEW'), findsOneWidget);
  });

  // Bug report 6 #3: on a small phone the sheet ended at the tab bar, Done
  // was below the fold, and a tab tap dropped the open sheet.
  testWidgets('compact: the sheet covers the tab bar and Done needs no '
      'scrolling', (tester) async {
    await pumpInApp(
      tester,
      width: 360,
      height: 640,
      Scaffold(
        // The destination's own navigator, as in the app's shell.
        body: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (_) => Scaffold(
              body: ChildTable<String>(
                rows: const ['Row A'],
                rowBuilder: (context, row) => ListTile(title: Text(row)),
                editorBuilder: (context, row) => RowEditorBody(
                  title: 'Row 1',
                  onDone: () {},
                  children: [
                    for (var i = 0; i < 12; i++)
                      TextField(
                        decoration: InputDecoration(labelText: 'Field $i'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'One'),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'Two',
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.text('Row A'));
    await tester.pumpAndSettle();

    expect(find.text('Done').hitTestable(), findsOneWidget);
    expect(find.text('Field 11').hitTestable(), findsNothing);
    expect(find.text('Two').hitTestable(), findsNothing);
  });

  testWidgets('read-only hides Add Row but rows still open', (tester) async {
    await pumpInApp(tester, table(readOnly: true));

    expect(find.text('Add Row'), findsNothing);

    await tester.tap(find.text('Row A'));
    await tester.pumpAndSettle();
    expect(find.text('EDITING Row A'), findsOneWidget);
  });
}
