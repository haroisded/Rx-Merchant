import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:drift/drift.dart' show Value;

import '../../../core/db/app_database.dart';

/// One entry of the bundled `assets/country_info.json`: reference data the
/// wizard and Store Profile read, kept out of the database (01-setup,
/// section 2 "Country").
class CountryInfo {
  CountryInfo.fromJson(Map<String, dynamic> j)
    : name = j['name'] as String,
      code = j['code'] as String,
      currency = j['currency'] as String?,
      currencyName = j['currency_name'] as String?,
      symbol = j['symbol'] as String?,
      fraction = j['fraction'] as String?,
      fractionUnits = j['fraction_units'] as int,
      smallestFraction = (j['smallest_currency_fraction_value'] as num)
          .toDouble();

  final String name;
  final String code;

  /// Null for a territory with no currency of its own.
  final String? currency;
  final String? currencyName;
  final String? symbol;
  final String? fraction;
  final int fractionUnits;
  final double smallestFraction;

  /// "PHP · Philippine Peso", as the wizard and the settings pages show it.
  String get currencyLabel => '$currency · $currencyName';

  /// The Currency record of this country's currency (SET-R3).
  CurrencyCompanion toCurrency() => CurrencyCompanion.insert(
    code: Value(currency),
    fraction: Value(fraction),
    fractionUnits: Value(fractionUnits),
    smallestCurrencyFractionValue: Value(smallestFraction),
    symbol: Value(symbol),
  );
}

/// The Philippines and the United States only (D-138). Both currencies have
/// two decimals, so Money Decimals is fixed at 2 (`SystemSettings`).
///
/// Not cached by the bundle: `countryInfoProvider` keeps the list, and a
/// cached load would outlive the widget test that started it.
Future<List<CountryInfo>> loadCountryInfo() async {
  final text = await rootBundle.loadString(
    'assets/country_info.json',
    cache: false,
  );
  return [
    for (final j in jsonDecode(text) as List)
      CountryInfo.fromJson(j as Map<String, dynamic>),
  ];
}
