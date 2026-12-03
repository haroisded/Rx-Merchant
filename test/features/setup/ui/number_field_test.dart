import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/numbers/formats.dart';
import 'package:rx_merchant/features/setup/ui/form_kit.dart';
import 'package:rx_merchant/features/setup/ui/tax_template_pages.dart';

import '../../../core/widgets/pump.dart';

void main() {
  // Bug report 5 #2: a blank number field reads as 0, as ERPNext's flt()
  // does; only a mandatory one refuses it.
  testWidgets('blank reads as 0; a mandatory field refuses it', (tester) async {
    const formats = Formats(
      system: SystemSettings({}),
      defaults: GlobalDefaults({}),
    );
    double? optional;
    await pumpInApp(
      tester,
      Form(
        child: Column(
          children: [
            NumberField(
              label: 'Max Discount (%)',
              value: 10,
              formats: formats,
              onChanged: (v) => optional = v,
            ),
            NumberField(
              label: 'Rate',
              mandatory: true,
              value: 5,
              formats: formats,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    expect(find.text('Rate *'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, ' ');
    await tester.enterText(find.byType(TextFormField).last, '');
    await tester.pump();
    expect(optional, 0);
    expect(find.textContaining('Not a number'), findsNothing);
    expect(find.text('This field is mandatory.'), findsOneWidget);
  });

  // Bug report 8 #1 (anna 24, ravi, mehmet): Done refused an invalid Qty
  // with nothing new on screen. It now answers as Save does: since S2 (Q9)
  // with a banner over the fields instead of the "Cannot Save" dialog.
  testWidgets('a refused Done shows the banner and keeps the row', (
    tester,
  ) async {
    const formats = Formats(
      system: SystemSettings({}),
      defaults: GlobalDefaults({}),
    );
    var done = false;
    await pumpInApp(
      tester,
      RowEditorBody(
        onDone: () => done = true,
        children: [
          NumberField(
            label: 'Qty',
            value: 1,
            formats: formats,
            check: (v) => v <= 0 ? 'Quantity must be above zero.' : null,
            onChanged: (_) {},
          ),
        ],
      ),
    );
    await tester.enterText(find.byType(TextFormField), '-5');
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Cannot Save'), findsNothing);
    expect(find.text('Fix 1 field to save.'), findsOneWidget);
    expect(done, isFalse);
    await tester.enterText(find.byType(TextFormField), '5');
    await tester.pump();
    expect(find.text('Fix 1 field to save.'), findsNothing);
  });
}
