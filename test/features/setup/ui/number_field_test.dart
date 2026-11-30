import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rx_merchant/core/db/singles.dart';
import 'package:rx_merchant/core/numbers/formats.dart';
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
}
