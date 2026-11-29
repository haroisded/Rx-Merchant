import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/features/setup/ui/settings_pages.dart'
    show dateFormats, numberFormats;

void main() {
  test('country data: one clean symbol per currency, no footnote marks', () {
    final countries = (jsonDecode(
      File('assets/country_info.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    for (final c in countries.where((c) => c['currency'] != null)) {
      final symbol = c['symbol'] as String?;
      expect(symbol, isNotNull, reason: '${c['name']} has no symbol');
      expect(symbol, isNot(contains(' or ')), reason: '${c['name']}');
      expect('${c['fraction']}', isNot(contains('[')), reason: '${c['name']}');
    }
    String format(String name) =>
        countries.firstWhere((c) => c['name'] == name)['number_format'];
    expect(format('Spain'), '#.###,##');
    expect(format('United States'), '#,###.##');
    expect(format('Russian Federation'), '# ###,##');
  });

  test('country data: formats are System Settings options, dates follow the '
      'country, every currency is named', () {
    final countries = (jsonDecode(
      File('assets/country_info.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    for (final c in countries) {
      expect(numberFormats, contains(c['number_format']), reason: c['name']);
      expect(dateFormats, contains(c['date_format']), reason: c['name']);
      if (c['currency'] != null) {
        expect(c['currency_name'], isNotNull, reason: c['name']);
      }
    }
    String date(String name) =>
        countries.firstWhere((c) => c['name'] == name)['date_format'];
    expect(date('Japan'), 'yyyy-mm-dd');
    expect(date('Russian Federation'), 'dd.mm.yyyy');
    expect(date('United States'), 'mm/dd/yyyy');
  });
}
