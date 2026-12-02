import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/numbers/formats.dart';
import 'package:rx_merchant/core/widgets/date_field.dart';

import 'pump.dart';

void main() {
  // Bug report 7 #5 (mehmet 47-49): the field showed dd.mm.yyyy, the picker
  // wanted mm/dd/yyyy and started on Sunday.
  testWidgets('the picker follows the Date Format and First Day of the Week', (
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
    await tester.tap(find.text('01.12.2026'));
    await tester.pumpAndSettle();
    // Monday first: both S columns (Saturday, Sunday) are right of M.
    final monday = tester.getTopLeft(find.text('M')).dx;
    for (final s in find.text('S').evaluate()) {
      expect(
        tester.getTopLeft(find.byElementPredicate((e) => e == s)).dx,
        greaterThan(monday),
      );
    }

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('dd.mm.yyyy'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '31.12.2026');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(picked, '2026-12-31');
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
          system: SystemSettings({'date_format': 'dd.mm.yyyy'}),
          defaults: GlobalDefaults({}),
        ),
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('01.12.2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '31.02.2026');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Not a valid date. Use dd.mm.yyyy.'), findsOneWidget);
  });
}
