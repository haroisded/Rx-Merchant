/// The most serial numbers or option values one range makes (RG-07), and
/// the most serial numbers on one line. 1,000, not 10,000: a Stock In of
/// 10,000 serials took 41 s to post on the phone (P-37, owner 2026-12-11).
const maxRange = 1000;

/// STK-R25 "Create Serial Nos from Range": `SN-01::10` gives SN-01 to SN-10.
/// The digits at the end of the first number are counted up to the number
/// after `::`, keeping their width. Null when [text] is not a range, or is
/// one of more than [maxRange] numbers.
List<String>? serialRange(String text) {
  final m = RegExp(r'^(.*?)(\d+)::(\d+)$').firstMatch(text.trim());
  if (m == null) return null;
  final prefix = m[1]!;
  final width = m[2]!.length;
  // Null when too long for an integer.
  final from = int.tryParse(m[2]!);
  final to = int.tryParse(m[3]!);
  if (from == null || to == null || to < from || to - from >= maxRange) {
    return null;
  }
  return [
    for (var n = from; n <= to; n++) '$prefix${'$n'.padLeft(width, '0')}',
  ];
}
