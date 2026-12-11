import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/numbers/flt.dart';
import 'package:rx_merchant/core/numbers/format.dart';
import 'package:rx_merchant/features/pos/logic/sale.dart';
import 'package:rx_merchant/features/pos/logic/totals.dart';
import 'package:rx_merchant/features/setup/data/backup.dart';
import 'package:rx_merchant/features/setup/data/data_import_db.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';
import 'package:rx_merchant/features/setup/logic/data_import.dart';
import 'package:rx_merchant/features/setup/logic/tax_template.dart';
import 'package:rx_merchant/features/stock/logic/serials.dart';

import '../features/setup/data/setup_db_test.dart' show seeded;
import 'support.dart';

// Random testing, model TM-RND (29119-4, 5.2.10): uniform distribution, a
// fixed seed so a failure repeats, 10,000 inputs a target. The expected
// result is a property worked out apart from the app's code.

const runs = 10000;
const seed = 29119;

void main() {
  void random(
    String n,
    String basis,
    String item,
    String input,
    String expected,
    Future<void> Function(Random r) body,
  ) => test(
    caseName('RND-$n', rnd, 'I', 'H', basis, item, '$runs x $input', expected),
    () => body(Random(seed)),
    timeout: const Timeout(Duration(minutes: 5)),
    skip: runKnown ? null : known['RND-$n'],
  );

  String text(Random r, String alphabet, int longest) => [
    for (var i = r.nextInt(longest + 1); i > 0; i--)
      alphabet[r.nextInt(alphabet.length)],
  ].join();

  random(
    '01',
    'SET-R5',
    'typed numbers',
    '0 to 14 of "0-9 , . - space"',
    'never an error; a number read is the digits typed, below 10^12',
    (r) async {
      for (var i = 0; i < runs; i++) {
        final t = text(r, '0123456789,.- ', 14);
        final v = parseNumber(t);
        if (v == null) continue;
        expect(v.abs(), lessThan(1e12), reason: '"$t"');
        expect(v, num.parse(t.replaceAll(',', '').trim()), reason: '"$t"');
      }
    },
  );

  random(
    '02',
    'SET-R5',
    'typed dates',
    '0 to 11 of "0-9 /"',
    'never an error; a date read has the month and day typed',
    (r) async {
      for (var i = 0; i < runs; i++) {
        // Half the inputs have the right shape, or almost none would be read.
        final t = r.nextBool()
            ? text(r, '0123456789/', 11)
            : '${r.nextInt(15)}/${r.nextInt(35)}/${r.nextInt(3000)}';
        final d = parseDate(t);
        if (d == null) continue;
        final [m, day, _] = [for (final p in t.split('/')) int.parse(p)];
        expect((d.month, d.day), (m, day), reason: '"$t"');
      }
    },
  );

  random(
    '03',
    'STK-R25',
    'serial ranges up to 2,000 units',
    'prefix, start, end',
    'null when the end is below the start or past the cap (P-37), else '
        'each number once',
    (r) async {
      for (var i = 0; i < runs; i++) {
        final from = r.nextInt(2000);
        final to = r.nextInt(2000);
        final prefix = text(r, 'AB-:. ', 4).trimLeft();
        final out = serialRange('$prefix$from::$to');
        if (to < from || to - from >= maxRange) {
          expect(out, isNull, reason: '$prefix$from::$to');
        } else {
          expect(out!.toSet(), hasLength(to - from + 1));
          expect(out.last, '$prefix${'$to'.padLeft('$from'.length, '0')}');
        }
      }
    },
  );

  random(
    '04',
    'SET-R16',
    'CSV rows of all three record types',
    'a likely or hostile value in every cell',
    'never an error; a row with no problem imports',
    (r) async {
      final db = await seeded();
      const values = [
        '',
        ' ',
        '0',
        '1',
        '-1',
        '2.5',
        '1e3',
        'abc',
        "O'Brien; DROP TABLE item;--",
        '2026-12-09',
        '2026-02-31',
        '4006381333931',
        'Products',
        'Nos',
        'Standard Prices',
        'EAN',
        '\u0000',
        '🧴',
      ];
      var imported = 0;
      final failures = <String, String>{};
      for (var i = 0; i < runs; i++) {
        final type =
            ImportRecordType.values[r.nextInt(ImportRecordType.values.length)];
        final mode = ImportType.values[r.nextInt(2)];
        final row = {
          for (final c in type.columns)
            c.label: switch (c.label) {
              // Half the links are right, or almost no row would import.
              Col.itemGroup when r.nextBool() => 'Products',
              Col.stockUom when r.nextBool() => 'Nos',
              Col.itemCode when r.nextBool() => 'I${r.nextInt(500)}',
              Col.priceList when r.nextBool() => 'Standard Prices',
              _ when c.kind == ColumnKind.number && r.nextBool() =>
                '${r.nextInt(100)}',
              _ when !c.mandatory && r.nextInt(4) > 0 => '',
              _ => values[r.nextInt(values.length)].trim(),
            },
        };
        final problems = validateImport(type, mode, [
          row,
        ], await db.importLookups());
        if (problems.isNotEmpty) continue;
        final result = await outcome(() => db.runImport(type, mode, [row]));
        if (result != 'accepted') {
          // Every run is made; one example of each kind is reported.
          failures['${type.label} ${mode.name}: $result'] ??= '$row';
          continue;
        }
        imported++;
      }
      expect(imported, greaterThan(50), reason: 'the test reaches the import');
      expect(failures, isEmpty);
    },
  );

  random(
    '05',
    'POS-R9 to R15',
    'sales with tax, discount and payment',
    '1 to 5 lines, 0 to 30% tax, 0 to 100% off',
    'lines and taxes add up; the total is within a centavo a line of a '
        'separate calculation; change is never negative',
    (r) async {
      for (var i = 0; i < runs; i++) {
        final lines = [
          for (var n = r.nextInt(5) + 1; n > 0; n--)
            SaleLine(
              itemId: n,
              itemName: 'I$n',
              uomId: 1,
              qty: (r.nextInt(99999) + 1) / 1000,
              rate: r.nextInt(1000000) / 100,
            ),
        ];
        final rate = r.nextInt(31).toDouble();
        final included = r.nextBool();
        final off = r.nextInt(10001) / 100;
        final onNet = r.nextBool();
        final t = computeTotals(
          lines,
          [
            TaxRow(
              chargeType: ChargeType.onNetTotal,
              taxId: 1,
              rate: rate,
              included: included,
            ),
          ],
          discountPercentage: off,
          discountOnNetTotal: onNet,
          precision: 2,
          smallestFraction: .01,
        );
        final why =
            'run $i: ${lines.map((l) => '${l.qty}x${l.rate}').toList()}, '
            'tax $rate included $included, $off% off, on net $onNet';
        final net = t.lines.fold(0.0, (s, l) => s + l.netAmount);
        final tax = t.taxes.fold(0.0, (s, x) => s + x.taxAmountAfterDiscount);
        expect(flt(net, 2), t.netTotal, reason: why);
        expect(flt(t.netTotal + tax, 2), t.grandTotal, reason: why);
        final gross = lines.fold(0.0, (s, l) => s + l.qty * l.rate);
        final expected =
            gross * (included ? 1 : 1 + rate / 100) * (1 - off / 100);
        expect(
          t.grandTotal,
          closeTo(expected, .01 * (lines.length + 1)),
          reason: why,
        );
        final tendered = flt(t.toPay + r.nextInt(100000) / 100, 2);
        final paid = settle(t.toPay, [
          (amount: tendered, cash: true),
        ], precision: 2);
        expect(paid.change, greaterThanOrEqualTo(0), reason: why);
        expect(flt(paid.paid - paid.change, 2), t.toPay, reason: why);
      }
    },
  );

  random(
    '06',
    'SET-R18',
    'files given to Restore',
    '0 to 300 random bytes, half after a SQLite header',
    'refused (notABackup), never an error',
    (r) async {
      final dir = Directory.systemTemp.createTempSync('rx_random_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/picked.sqlite');
      for (var i = 0; i < runs; i++) {
        file.writeAsBytesSync([
          if (r.nextBool()) ...'SQLite format 3\u0000'.codeUnits,
          for (var n = r.nextInt(301); n > 0; n--) r.nextInt(256),
        ]);
        expect(checkRestorable(file.path, 3), Refusal.notABackup);
      }
    },
  );
}
