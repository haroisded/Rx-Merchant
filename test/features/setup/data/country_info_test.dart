import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('country data: the Philippines and the United States only (D-138)', () {
    final countries = (jsonDecode(
      File('assets/country_info.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    expect(
      [
        for (final c in countries)
          (
            c['name'],
            c['code'],
            c['currency'],
            c['currency_name'],
            c['symbol'],
            c['fraction'],
            c['fraction_units'],
            c['smallest_currency_fraction_value'],
          ),
      ],
      [
        (
          'Philippines',
          'PH',
          'PHP',
          'Philippine Peso',
          '₱',
          'Centavo',
          100,
          0.01,
        ),
        ('United States', 'US', 'USD', 'US Dollar', r'$', 'Cent', 100, 0.01),
      ],
    );
  });
}
