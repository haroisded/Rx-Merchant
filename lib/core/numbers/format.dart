import 'package:intl/intl.dart';

// Formats affect display only; stored values never change (SET-R5). They are
// locked to the Philippines and United States norms (D-138): `#,###.##`,
// `mm/dd/yyyy`, `h:mm a`.

/// Shows [value] as `#,###.##`: commas group thousands, a point marks the
/// [precision] decimals.
String formatNumber(num value, int precision) {
  final fixed = value.abs().toStringAsFixed(precision);
  final dot = fixed.indexOf('.');
  var whole = dot < 0 ? fixed : fixed.substring(0, dot);
  final fraction = dot < 0 ? '' : fixed.substring(dot);

  final groups = <String>[];
  while (whole.length > 3) {
    groups.insert(0, whole.substring(whole.length - 3));
    whole = whole.substring(0, whole.length - 3);
  }
  groups.insert(0, whole);

  // No minus sign on a value that displays as zero.
  final sign = value < 0 && double.parse(fixed) != 0 ? '-' : '';
  return '$sign${groups.join(',')}$fraction';
}

/// Reads a number typed as [formatNumber] shows it (SET-R5: formats affect
/// typing too): `1,234.5` is 1234.5.
///
/// Groups after the first must have three digits, so a comma typed as the
/// decimal mark is refused instead of read as a group separator: `1,5` is
/// null, not 15. Null too when the text is not a finite number, or is 10^12
/// or more: ERPNext stores amounts and quantities as decimal(21,9), and a
/// double keeps every digit only well below 10^15. Typed and imported
/// numbers stay below this (see [parseNumber]).
const maxNumber = 1e12;

double? parseNumber(String text) {
  final t = text.trim();
  final cut = t.lastIndexOf('.');
  final groups = (cut < 0 ? t : t.substring(0, cut)).split(',');
  if (groups.skip(1).any((g) => g.length != 3)) return null;
  // A second point (`1.234.5`) is refused, not read by double.tryParse.
  final whole = groups.join();
  if (whole.contains('.')) return null;
  final value = double.tryParse(cut < 0 ? whole : '$whole${t.substring(cut)}');
  return value != null && value.abs() < maxNumber ? value : null;
}

/// [formatNumber] with the currency [symbol] on its left. [hideSymbol] is
/// Global Defaults' "Hide Currency Symbol".
String formatCurrency(
  num value, {
  required int precision,
  String? symbol,
  bool hideSymbol = false,
}) {
  final number = formatNumber(value, precision);
  if (hideSymbol || symbol == null || symbol.isEmpty) return number;
  // A no-break space keeps the symbol on the line of its number.
  return '$symbol\u00a0$number';
}

// The locale is pinned so digits are always ASCII, whatever the app language.
const _locale = 'en_US';
final _date = DateFormat('MM/dd/yyyy', _locale);

/// Shows the date of [d] as `mm/dd/yyyy`.
String formatDate(DateTime d) => _date.format(d);

/// Reads a date typed as `mm/dd/yyyy`; null when it is not one.
DateTime? parseDate(String text) => _date.tryParseStrict(text.trim());

/// Shows the time of [d] on the 12-hour clock: `3:45 PM`.
String formatTime(DateTime d) => DateFormat('h:mm a', _locale).format(d);

/// The text a `posting_datetime` column holds: `YYYY-MM-DD HH:MM:SS`, local
/// time (00-overview, section 6.4). `DateTime.parse` reads it back.
String toStorage(DateTime d) =>
    DateFormat('yyyy-MM-dd HH:mm:ss', _locale).format(d);
