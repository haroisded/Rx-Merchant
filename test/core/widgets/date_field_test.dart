import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/numbers/formats.dart';
import 'package:rx_merchant/core/widgets/date_field.dart';

import 'pump.dart';

void main() {
  // Bug report 7 #5 (mehmet 47-49): the field and the picker disagreed.
  // Formats are locked (D-138): a stored dd.mm.yyyy / Monday is ignored.
  testWidgets('the picker reads mm/dd/yyyy and starts on Sunday', (
    tester,
  ) async {
    String? picked;
    await pumpInApp(
      tester,
      DateField(
        label: 'From Date',
        value: '2026-12-01',
        formats: const Formats(
          system: SystemSettings({
            'date_format': 'dd.mm.yyyy',
            'first_day_of_week': 'Monday',
          }),
          defaults: GlobalDefaults({}),
        ),
        onChanged: (v) => picked = v,
      ),
    );
    await tester.tap(find.text('12/01/2026'));
    await tester.pumpAndSettle();
    // Sunday first: one S column (Sunday) is left of M, one (Saturday) right.
    final monday = tester.getTopLeft(find.text('M')).dx;
    final s = [
      for (final e in find.text('S').evaluate())
        tester.getTopLeft(find.byElementPredicate((x) => x == e)).dx,
    ]..sort();
    expect(s.first, lessThan(monday));
    expect(s.last, greaterThan(monday));

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('mm/dd/yyyy'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '12/31/2026');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, '2026-12-31');
  });

  testWidgets('the time picker is 12-hour on a 24-hour device', (tester) async {
    tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
    await pumpInApp(
      tester,
      DateField(
        label: 'Posting',
        value: '2026-12-01 15:45:00',
        withTime: true,
        formats: const Formats(
          system: SystemSettings({}),
          defaults: GlobalDefaults({}),
        ),
        onChanged: (_) {},
      ),
    );
    expect(find.text('12/01/2026 3:45 PM'), findsOneWidget);
    await tester.tap(find.text('12/01/2026 3:45 PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('PM'), findsOneWidget);
  });

  // Bug report 9 #3 (kenji 43-44, mehmet 24-27): an impossible date in the
  // right format said "Invalid format.".
  testWidgets('an impossible typed date says it is not a valid date', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      DateField(
        label: 'From Date',
        value: '2026-12-01',
        formats: const Formats(
          system: SystemSettings({}),
          defaults: GlobalDefaults({}),
        ),
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('12/01/2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '02/31/2026');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    // Bug report 10 #1 (felipe 31): with the format added it wrapped to three
    // lines and overflowed the range dialog; the hint already shows it.
    expect(find.text('Invalid date.'), findsOneWidget);
  });

  // Bug report 10 #1 (felipe 31): the range dialog has a fixed height; with
  // the keyboard up a wrapped error overflowed it.
  for (final scale in [1.15, 2.0]) {
    testWidgets('the range dialog fits an invalid date at text size $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.viewInsets = const FakeViewPadding(bottom: 330);
      addTearDown(tester.view.resetViewInsets);
      await pumpInApp(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showDateRangePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
              initialEntryMode: DatePickerEntryMode.input,
              builder: systemDates,
            ),
            child: const Text('Range'),
          ),
        ),
        width: 411,
      );
      await tester.tap(find.text('Range'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '02/31/2026');
      await tester.enterText(find.byType(TextField).last, '03/05/2026');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Invalid date.'), findsOneWidget);
    });
  }
}
