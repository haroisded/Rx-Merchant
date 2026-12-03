import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Apple Design Overhaul S3: every message uses the glossary's plain words
// (00 section 6) and one capitalization style (Q5).

/// ERPNext names the glossary replaces. Placeholders are removed first.
final _jargon = RegExp(
  r'\b(UOM|Unit of Measure|Conversion Factor|[Vv]aluation|Stock Entr|'
  r'Material (Receipt|Issue|Transfer)|[Rr]econciliation|[Ll]edger|'
  r'[Ww]arehouse|Item Group|[Aa]ttribute|Serial No|Has Batch|Has Serial|'
  r'Mode of Payment|Sales Taxes|Tax Template|POS|Opening Amount|'
  r'Closing Amount|Credit Note|[Ss]ubmit|[Cc]ancell?ed|Net Total|'
  r'Grand Total|Change Amount|Naming Series|Letter Head|Print Heading|'
  r'Global Defaults|Selling Settings|Precision|[Ff]rozen|Negative Stock|'
  r'[Rr]eturn|[Ss]ession|[Vv]oucher)',
);

const _small = {
  'a', 'an', 'the', 'and', 'or', 'of', 'to', 'in', 'on', 'at', 'by', //
  'for', 'as', 'per', 'with', 'from', 'vs', 'into', 'up', 'if',
};

void main() {
  final arb = (jsonDecode(
    File('lib/l10n/app_en.arb').readAsStringSync(),
  ) as Map).cast<String, Object?>();
  final messages = {
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@')) key: value! as String,
  };

  test('no message uses an ERPNext name the glossary replaces', () {
    final hits = [
      for (final MapEntry(:key, :value) in messages.entries)
        if (_jargon.hasMatch(value.replaceAll(RegExp(r'\{\w+\}'), '')))
          '$key: $value',
    ];
    expect(hits, isEmpty);
  });

  test('short labels are Title Case', () {
    final hits = [
      for (final MapEntry(:key, :value) in messages.entries)
        if (value.split(' ') case final w
            when w.length > 1 &&
                w.length <= 5 &&
                !value.contains('{') &&
                !RegExp(r'[.!?:…]$').hasMatch(value) &&
                w.indexed.any(
                  (x) =>
                      x.$2.startsWith(RegExp('[a-z]')) &&
                      (x.$1 == 0 || !_small.contains(x.$2)),
                ))
          '$key: $value',
    ];
    expect(hits, isEmpty);
  });
}
