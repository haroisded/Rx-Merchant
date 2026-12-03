import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/widgets/report_table.dart';

import 'pump.dart';

void main() {
  group('toCsv', () {
    test('writes a header line, then one line per row', () {
      expect(
        toCsv(
          ['Item', 'Qty'],
          [
            ['Paracetamol', 2],
            ['Bandage', 10.5],
          ],
        ).split(RegExp(r'\r?\n')).where((line) => line.isNotEmpty),
        ['Item,Qty', 'Paracetamol,2', 'Bandage,10.5'],
      );
    });

    test('quotes a cell holding a comma or a quote', () {
      expect(
        toCsv(
          ['Item', 'Qty'],
          [
            ['A, "x"', 2],
          ],
        ),
        contains('"A, ""x""",2'),
      );
    });

    test('an empty cell stays empty', () {
      expect(
        toCsv(
          ['Item', 'Batch', 'Qty'],
          [
            ['A', null, 1],
          ],
        ),
        contains('A,,1'),
      );
    });

    test('P-23 a stored value exports in the app words, numbers stay '
        'raw, and carried values are left out', () {
      final table = ReportTable(
        columns: const ['Type', 'In or Out', 'Qty'],
        rows: const [
          ['Stock Entry', 1, 2.5, 'carried'],
        ],
        exportName: 'x',
        cell: (c, v) => switch ((c, v)) {
          (0, 'Stock Entry') => 'Stock Movement',
          (1, 1) => 'In',
          _ => 'shown $v',
        },
        exportAsShown: const {0, 1},
      );
      expect(
        reportCsv(table).split(RegExp(r'\r?\n')).where((l) => l.isNotEmpty),
        ['Type,In or Out,Qty', 'Stock Movement,In,2.5'],
      );
    });

    test('DSH-R11 the filters are written above the header', () {
      expect(
        toCsv(
          ['Item', 'Qty'],
          [
            ['A', 1],
          ],
          [
            ['From Date', '2026-03-01'],
            ['To Date', '2026-03-31'],
          ],
        ).split(RegExp(r'\r?\n')).where((line) => line.isNotEmpty),
        ['From Date,2026-03-01', 'To Date,2026-03-31', 'Item,Qty', 'A,1'],
      );
    });
  });

  group('ReportTable', () {
    Widget report() => ReportTable(
      columns: const ['Item', 'Qty'],
      rows: const [
        ['Paracetamol', 2],
        ['Bandage', 10.5],
      ],
      filters: const Text('FILTERS'),
      exportName: 'stock-balance',
    );

    testWidgets('shows filters, headers, cells and a CSV export action', (
      tester,
    ) async {
      await pumpInApp(tester, report());

      expect(find.text('FILTERS'), findsOneWidget);
      expect(find.text('Item'), findsOneWidget);
      expect(find.text('Paracetamol'), findsOneWidget);
      expect(find.text('10.5'), findsOneWidget);
      expect(find.byTooltip('Export CSV'), findsOneWidget);
    });

    testWidgets('the first column stays put while the rest scroll sideways', (
      tester,
    ) async {
      await pumpInApp(tester, report());

      Finder sideways(String text) => find.ancestor(
        of: find.text(text),
        matching: find.byWidgetPredicate(
          (w) =>
              w is SingleChildScrollView &&
              w.scrollDirection == Axis.horizontal,
        ),
      );
      expect(sideways('Qty'), findsOneWidget);
      expect(sideways('Item'), findsNothing);
    });

    testWidgets('rows beyond the columns are hidden; a totals row; row tap', (
      tester,
    ) async {
      List<Object?>? tapped;
      await pumpInApp(
        tester,
        ReportTable(
          columns: const ['Item', 'Qty'],
          rows: const [
            ['Paracetamol', 2, 'hidden'],
          ],
          totals: const ['Total', 2],
          cell: (c, v) => c == 1 && v is num ? '$v pcs' : '${v ?? ''}',
          exportName: 'x',
          onRowTap: (row) => tapped = row,
        ),
      );
      expect(find.text('hidden'), findsNothing);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('2 pcs'), findsNWidgets(2));
      await tester.tap(find.text('Paracetamol'));
      expect(tapped, ['Paracetamol', 2, 'hidden']);
    });

    // Bug report 6 #1: the Item-wise Sales Invoice column cut
    // "ACC-SINV-2026-000…", so two sales looked the same.
    testWidgets('a column is as wide as its text: an invoice is not cut', (
      tester,
    ) async {
      // The test font's letters are about twice as wide as Roboto's.
      await pumpInApp(
        tester,
        width: 800,
        ReportTable(
          columns: const ['Date', 'Invoice', 'Qty'],
          rows: const [
            ['2026-11-30', 'ACC-SINV-2026-00001', 1],
            ['2026-11-30', 'ACC-SINV-2026-00002', 2],
          ],
          exportName: 'x',
        ),
      );
      final oneLine = tester.getSize(find.text('2026-11-30').first).height;
      for (final name in ['ACC-SINV-2026-00001', 'ACC-SINV-2026-00002']) {
        expect(tester.getSize(find.text(name)).height, oneLine);
      }
    });

    // Bug report 6 #1: at text size 2.0 a fixed 48dp row cut the text in
    // half.
    testWidgets('rows grow with the text size', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpInApp(tester, report());

      // Room for two lines: a cell wraps to two.
      final line = tester.getSize(find.text('Item')).height;
      for (final text in ['Item', 'Paracetamol', '10.5']) {
        final cell = find
            .ancestor(of: find.text(text), matching: find.byType(Container))
            .first;
        expect(tester.getSize(cell).height, greaterThanOrEqualTo(2 * line));
      }
    });

    // Bug report 7 #3 (kenji 35): columns sized to their text left the table
    // ending at 60% of the phone, an empty strip beside it.
    testWidgets('narrow columns stretch to the edge of the window', (
      tester,
    ) async {
      await pumpInApp(tester, report());
      final last = find
          .ancestor(of: find.text('Qty'), matching: find.byType(Container))
          .first;
      expect(tester.getTopRight(last).dx, 400);
    });
  });

  // Bug report 7 #1 (mehmet 44, 46): the phone's Filters sheet was 200dp
  // wide, centred, with no scroll.
  testWidgets('a phone Filters sheet: full-width fields in a scroll', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      ReportFilters(
        fields: (_) => Builder(
          builder: (context) => Wrap(
            children: [
              for (final label in ['From Date', 'To Date', 'Group By'])
                ReportFilters.field(
                  context,
                  TextField(decoration: InputDecoration(labelText: label)),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    final from = find.widgetWithText(TextField, 'From Date');
    expect(tester.getSize(from).width, 400 - 2 * 16);
    expect(
      find.ancestor(of: from, matching: find.byType(SingleChildScrollView)),
      findsOneWidget,
    );
  });
}
