import '../db/app_database.dart';
import '../db/singles.dart';
import 'flt.dart';
import 'format.dart';

/// The display formats in force, from System Settings, Global Defaults and
/// the store's Currency (SET-R5); the formats themselves are locked (D-138).
/// Screens format every number, amount and date through this, so changing a
/// setting changes every screen.
class Formats {
  const Formats({required this.system, required this.defaults, this.currency});

  final SystemSettings system;
  final GlobalDefaults defaults;
  final CurrencyData? currency;

  String number(num value, [int? precision]) =>
      formatNumber(value, precision ?? system.floatPrecision);

  String money(num value) => formatCurrency(
    value,
    precision: system.currencyPrecision,
    symbol: currency?.symbol,
    hideSymbol: defaults.hideCurrencySymbol,
  );

  String date(DateTime d) => formatDate(d);
  String time(DateTime d) => formatTime(d);

  /// Reads a typed number. A blank field reads as 0, as ERPNext's flt()
  /// does; null means it is not a number.
  double? parse(String text) => text.trim().isEmpty ? 0 : parseNumber(text);

  RoundingMethod get rounding =>
      RoundingMethod.fromSetting(system.roundingMethod);
}
