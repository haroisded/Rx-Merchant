import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/naming/naming_series.dart';
import 'package:rx_merchant/core/numbers/format.dart';
import 'package:rx_merchant/features/stock/logic/barcode.dart';
import 'package:rx_merchant/features/stock/logic/serials.dart';

import 'support.dart';

// Syntax models TM-NUM, TM-DAT, TM-BAR, TM-SER and TM-NAM (02-test-models.md):
// valid "options", then "mutations" one at a time (29119-4, 5.2.4).

/// (id, technique, coverage item, text, value read; null: refused).
typedef Entry<T> = (String, String, String, String, T?);

void main() {
  void entries<T>(
    String model,
    String risk,
    String basis,
    T? Function(String) read,
    List<Entry<T>> cases,
  ) {
    for (final (n, tech, item, text, value) in cases) {
      final id = '$model-$n';
      test(
        caseName(
          id,
          tech,
          value == null ? 'I' : 'V',
          risk,
          basis,
          item,
          '"$text"',
          value == null ? 'refused' : 'read as $value',
        ),
        () => expect(read(text), value),
        skip: runKnown ? null : known[id],
      );
    }
  }

  // As a date picker takes it: date_field.dart offers 2000 to 2100.
  DateTime? pickedDate(String text) => switch (parseDate(text)) {
    final d? when d.year >= 2000 && d.year <= 2100 => d,
    _ => null,
  };

  entries<double>('NUM', 'H', 'SET-R5, sys-doc 6.6', parseNumber, [
    ('01', syn, 'option: one digit', '5', 5),
    ('02', syn, 'option: many digits, no groups', '1234567', 1234567),
    ('03', syn, 'option: one group', '1,234', 1234),
    ('04', syn, 'option: several groups', '1,234,567', 1234567),
    ('05', syn, 'option: one decimal', '7.5', 7.5),
    ('06', syn, 'option: several decimals', '7.125', 7.125),
    ('07', syn, 'option: minus sign', '-3', -3),
    ('08', syn, 'option: groups and decimals', '1,234.5', 1234.5),
    ('09', syn, 'option: no whole part', '.5', .5),
    ('10', syn, 'm1 letters for digits', 'abc', null),
    ('11', syn, 'm1 one letter among digits', '12a', null),
    ('12', syn, 'm1 full-width digits', '１２', null),
    ('13', syn, 'm2 comma as the decimal mark', '1,5', null),
    ('14', syn, 'm2 minus sign after the number', '5-', null),
    ('15', syn, 'm2 space for the comma', '1 234', null),
    ('16', syn, 'm3 nothing typed', '', null),
    ('17', syn, 'm3 sign with no digits', '-', null),
    ('18', syn, 'm3 point with no digits', '.', null),
    ('19', syn, 'm3 first group missing', ',123', null),
    ('20', syn, 'm3 middle group missing', '1,,234', null),
    ('21', syn, 'm3 group one digit short', '1,23', null),
    ('22', syn, 'm4 group one digit long', '1,2345', null),
    ('23', syn, 'm4 first group above three digits', '1234,567', null),
    ('24', syn, 'm4 second decimal point', '1.234.5', null),
    ('25', syn, 'm4 second minus sign', '--5', null),
    ('26', syn, 'm4 comma in the decimals', '1.234,5', null),
    ('27', syn, 'm4 currency symbol', '₱5', null),
    ('28', syn, 'm4 exponent', '1e5', null),
    ('29', syn, 'm4 exponent in a group', '1,e10', null),
    ('30', syn, 'm1 the word Infinity', 'Infinity', null),
    ('31', syn, 'm1 the word NaN', 'NaN', null),
    ('32', bva, 'upper limit, inside', '999,999,999,999.98', 999999999999.98),
    ('33', bva, 'upper limit', '999,999,999,999.99', 999999999999.99),
    ('34', bva, 'upper limit, outside', '1,000,000,000,000', null),
    ('35', bva, 'lower limit, inside', '-999,999,999,999.98', -999999999999.98),
    ('36', bva, 'lower limit', '-999,999,999,999.99', -999999999999.99),
    ('37', bva, 'lower limit, outside', '-1,000,000,000,000', null),
    ('38', syn, 'm2 comma as the decimal mark after 0', '0,500', null),
  ]);

  entries<DateTime>('DAT', 'N', 'SET-R5, sys-doc 6.6', pickedDate, [
    ('01', syn, 'option: month/day/year', '12/09/2026', DateTime(2026, 12, 9)),
    ('02', syn, 'option: leap day', '02/29/2028', DateTime(2028, 2, 29)),
    ('03', syn, 'm1 letters for the month', 'ab/09/2026', null),
    ('04', syn, 'm2 day and month swapped', '31/12/2026', null),
    ('05', syn, 'm2 dashes for slashes', '12-09-2026', null),
    ('06', syn, 'm2 year first', '2026-12-09', null),
    ('07', syn, 'm3 nothing typed', '', null),
    ('08', syn, 'm3 year missing', '12/09', null),
    ('09', syn, 'm3 two-digit year', '12/09/26', null),
    ('10', syn, 'm4 text after the date', '12/09/2026 x', null),
    ('11', syn, 'm4 five-digit year', '12/09/20266', null),
    ('12', bva, 'month 0', '00/10/2026', null),
    ('13', bva, 'month 1', '01/10/2026', DateTime(2026, 1, 10)),
    ('14', bva, 'month 12', '12/10/2026', DateTime(2026, 12, 10)),
    ('15', bva, 'month 13', '13/10/2026', null),
    ('16', bva, 'day 0', '12/00/2026', null),
    ('17', bva, 'day 1', '12/01/2026', DateTime(2026, 12)),
    ('18', bva, 'day 31 of 31', '12/31/2026', DateTime(2026, 12, 31)),
    ('19', bva, 'day 32', '12/32/2026', null),
    ('20', bva, 'day 31 of 30', '04/31/2026', null),
    ('21', bva, 'February 29, not a leap year', '02/29/2026', null),
  ]);

  bool? barcode(String text) {
    final [type, code] = text.split(':');
    return validBarcode(type == 'none' ? null : type, code) ? true : null;
  }

  entries<bool>('BAR', 'H', 'STK-R8', barcode, [
    ('01', syn, 'option: EAN with its check digit', 'EAN:4006381333931', true),
    ('02', syn, 'option: UPC, 12 digits', 'UPC:036000291452', true),
    ('03', syn, 'option: no type, any text', 'none:SHELF-7', true),
    ('04', syn, 'm1 wrong check digit', 'EAN:4006381333932', null),
    ('05', syn, 'm1 letter in an EAN', 'EAN:400638133393X', null),
    ('06', syn, 'm1 letter in a UPC', 'UPC:03600029145X', null),
    ('07', syn, 'm3 no type, no code', 'none:', null),
    ('08', bva, 'EAN, 12 digits', 'EAN:400638133393', null),
    ('09', bva, 'EAN, 14 digits', 'EAN:40063813339310', null),
    ('10', bva, 'UPC, 11 digits', 'UPC:03600029145', null),
    ('11', bva, 'UPC, 13 digits', 'UPC:0360002914520', null),
  ]);

  entries<String>(
    'SER',
    'H',
    'STK-R25',
    (t) => switch (serialRange(t)) {
      null => null,
      final r when r.length > 3 => '${r.length}: ${r.first} to ${r.last}',
      final r => r.join(' '),
    },
    [
      ('01', syn, 'option: prefix, range', 'SN-01::10', '10: SN-01 to SN-10'),
      ('02', syn, 'option: no prefix', '1::3', '1 2 3'),
      ('03', syn, 'option: grows a digit', 'SN-9::11', 'SN-9 SN-10 SN-11'),
      ('04', bva, 'range of one', 'SN-05::5', 'SN-05'),
      ('05', bva, 'end one below the start', 'SN-05::4', null),
      ('14', bva, 'range of two', 'SN-05::6', 'SN-05 SN-06'),
      ('06', syn, 'm1 letter in the end number', 'SN-01::1x', null),
      ('07', syn, 'm2 one colon', 'SN-01:10', null),
      ('08', syn, 'm3 no range', 'SN-01', null),
      ('09', syn, 'm3 no start number', 'SN-::10', null),
      ('10', syn, 'm3 no end number', 'SN-01::', null),
      ('11', syn, 'm4 minus sign in the end number', 'SN-01::-5', null),
      (
        '12',
        eg,
        'end number too long for an integer',
        'SN-1::99999999999999999999',
        null,
      ),
      ('13', eg, 'a million units on one line', 'SN-1::1000000', null),
    ],
  );

  entries<String>(
    'NAM',
    'N',
    'SET-R6',
    (t) {
      final s = parseSeries(t, DateTime(2026, 12, 9));
      return '${s.key}${'0' * s.digits}${s.suffix}';
    },
    [
      ('01', syn, 'option: date part', 'INV-.YYYY.-', 'INV-2026-00000'),
      ('02', syn, 'option: own counter', 'INV12####', 'INV120000'),
      ('03', syn, 'option: text after the counter', 'A-.###.-X', 'A-000-X'),
      ('04', syn, 'm2 lower-case part stays text', 'A-.yy.-', 'A-yy-00000'),
    ],
  );
}
