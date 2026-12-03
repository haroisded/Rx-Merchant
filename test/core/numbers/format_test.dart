import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/numbers/format.dart';

// Formats are locked to the Philippines and United States norms (D-138):
// `#,###.##`, `mm/dd/yyyy`, `h:mm a`.
void main() {
  group('formatNumber', () {
    test('SET-A4 commas group thousands, a point marks decimals', () {
      expect(formatNumber(12345.67, 2), '12,345.67');
      expect(formatNumber(1234567.891, 2), '1,234,567.89');
    });

    test('precision sets the decimals shown', () {
      expect(formatNumber(1.5, 3), '1.500');
      expect(formatNumber(1234.5, 0), '1,235');
    });

    test('small and zero values are padded, not grouped', () {
      expect(formatNumber(0, 2), '0.00');
      expect(formatNumber(12.3, 2), '12.30');
      expect(formatNumber(999, 2), '999.00');
    });

    test('negative values keep their sign', () {
      expect(formatNumber(-1234.5, 2), '-1,234.50');
    });

    test('a negative value that rounds to zero shows no sign', () {
      expect(formatNumber(-0.001, 2), '0.00');
    });
  });

  group('formatCurrency', () {
    test('symbol on the left, held to the number by a no-break space', () {
      expect(
        formatCurrency(12345.67, precision: 2, symbol: '₱'),
        '₱\u00a012,345.67',
      );
    });

    test('Hide Currency Symbol, or no symbol, shows the number alone', () {
      expect(
        formatCurrency(12345.67, precision: 2, symbol: r'$', hideSymbol: true),
        '12,345.67',
      );
      expect(formatCurrency(12345.67, precision: 2), '12,345.67');
    });

    test('a negative amount keeps the sign on the number', () {
      expect(formatCurrency(-5, precision: 2, symbol: r'$'), '\$\u00a0-5.00');
    });
  });

  group('dates and times', () {
    final d = DateTime(2026, 11, 5, 14, 7, 9);

    test('dates read month, day, year', () {
      expect(formatDate(d), '11/05/2026');
      expect(parseDate('11/05/2026'), DateTime(2026, 11, 5));
      expect(parseDate('31/12/2026'), isNull);
    });

    test('times are 12-hour', () {
      expect(formatTime(d), '2:07 PM');
      expect(formatTime(DateTime(2026, 11, 5, 15, 45)), '3:45 PM');
      expect(formatTime(DateTime(2026, 11, 5, 0, 5)), '12:05 AM');
    });

    test('storage text is fixed and round-trips', () {
      expect(toStorage(d), '2026-11-05 14:07:09');
      expect(DateTime.parse(toStorage(d)), d);
    });
  });

  group('parseNumber (SET-R5, typing side)', () {
    test('reads what formatNumber shows', () {
      expect(parseNumber(formatNumber(1234567.89, 2)), 1234567.89);
      expect(parseNumber('1,234,567'), 1234567);
    });

    test('10^12 or more is refused, as ERPNext decimal(21,9) would', () {
      expect(parseNumber('999999999999.99'), 999999999999.99);
      expect(parseNumber('-999999999999'), -999999999999);
      expect(parseNumber('1000000000000'), isNull);
      expect(parseNumber('99999999999999999999'), isNull);
      expect(parseNumber('abc-5'), isNull);
    });

    test('plain typing works without group separators', () {
      expect(parseNumber('12.5'), 12.5);
      expect(parseNumber('-3'), -3);
    });

    test(
      'a comma typed as the decimal mark is refused, not read as a group',
      () {
        expect(parseNumber('1,5'), isNull);
        expect(parseNumber('12,5'), isNull);
        expect(parseNumber('1,234.5'), 1234.5);
        expect(parseNumber('1.234.5'), isNull);
      },
    );

    test('rejects text that is not a finite number', () {
      expect(parseNumber(''), isNull);
      expect(parseNumber('abc'), isNull);
      expect(parseNumber('Infinity'), isNull);
    });
  });
}
