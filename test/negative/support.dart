import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rx_merchant/core/db/app_database.dart';
import 'package:rx_merchant/features/setup/data/refusal.dart';

// Negative testing to ISO/IEC/IEEE 29119-4. The documents are in
// .claude/Plans/Software-Testing-Standards/Negative-Testing/; its
// tools/report.py builds 03-test-cases.md from the names of these tests.

/// Techniques of ISO/IEC/IEEE 29119-4 clause 5, as the documents write them.
const ep = 'EP', bva = 'BVA', syn = 'SYN', dt = 'DT', st = 'ST';
const rnd = 'RND', eg = 'EG';

/// A boundary value that also covers a rule of a decision table.
const bvaDt = 'BVA+DT';

/// The case record is the test's name: ID, technique, valid or invalid,
/// risk, test basis, coverage item, input, expected result.
String caseName(
  String id,
  String tech,
  String kind,
  String risk,
  String basis,
  String item,
  String input,
  String expected,
) => ['NT-$id', tech, kind, risk, basis, item, input, expected].join(' | ');

/// Cases that fail because of an open incident are skipped, so `flutter
/// test` stays green; `--dart-define=RUN_KNOWN=true` runs them.
const runKnown = bool.fromEnvironment('RUN_KNOWN');

/// The cases that still fail, by open incident (05-incidents.md). Once one is
/// fixed, remove its line: its cases must then pass.
const incidents = {
  // Requirement gaps the owner left for later (D6), each with its rule.
  'RG-11': ['PAY-13', 'SUB-18'],
  'RG-12': ['PAY-12'],
  'RG-15': ['QTY-13'],
  'RG-16': ['STO-05'],
};

/// Case -> its incident.
final known = {
  for (final MapEntry(:key, :value) in incidents.entries)
    for (final id in value) id: key,
};

/// Every row of every table, to prove that a refused action wrote nothing.
Future<String> snapshot(AppDatabase db) async {
  final out = StringBuffer();
  for (final t in db.allTables) {
    final rows = await db
        .customSelect('SELECT * FROM "${t.actualTableName}"')
        .get();
    out.writeln('${t.actualTableName}: ${[for (final r in rows) r.data]}');
  }
  return '$out';
}

/// What [action] did: `accepted`, `refused: <reasons>`, or `error: <type>`
/// for an exception that is not one of the app's refusals.
Future<String> outcome(FutureOr<void> Function() action) async {
  try {
    await action();
    return 'accepted';
  } on RefusedException catch (e) {
    return 'refused: ${_reason(e)}';
  } on RefusedAll catch (e) {
    return 'refused: ${e.all.map(_reason).join(', ')}';
  } catch (e) {
    return 'error: ${e.runtimeType}';
  }
}

/// A line problem is named too: `lineProblem.fraction`.
String _reason(RefusedException e) => [
  e.reason.name,
  for (final a in e.args)
    if (a is Enum) a.name,
].join('.');

/// [action] is refused, for [reason] when the test basis names one, and
/// leaves every table as it was.
Future<void> expectRefused(
  AppDatabase db,
  FutureOr<void> Function() action, [
  String reason = '',
]) async {
  final before = await snapshot(db);
  expect(
    await outcome(action),
    allOf(startsWith('refused: '), contains(reason)),
  );
  expect(await snapshot(db), before, reason: 'a refused action wrote data');
}

Future<void> expectAccepted(FutureOr<void> Function() action) async =>
    expect(await outcome(action), 'accepted');

/// Sets up a case and returns the database and the action under test.
typedef Arrange = Future<(AppDatabase, Future<void> Function())> Function();

/// One rule case. [refusal] is null when the action is accepted, '' for any
/// refusal (the plans name no reason, Q6), else the reason it must give.
void ruleCase(
  String id,
  String tech,
  String risk,
  String basis,
  String item,
  String input,
  String? refusal,
  Arrange arrange,
) => test(
  caseName(
    id,
    tech,
    refusal == null ? 'V' : 'I',
    risk,
    basis,
    item,
    input,
    refusal == null
        ? 'accepted'
        : 'refused${refusal.isEmpty ? '' : ' ($refusal)'}, nothing saved',
  ),
  () async {
    final (db, act) = await arrange();
    refusal == null
        ? await expectAccepted(act)
        : await expectRefused(db, act, refusal);
  },
  skip: runKnown ? null : known[id],
);

/// The date [fromToday] days away, `YYYY-MM-DD`.
String day(int fromToday) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + fromToday,
  ).toIso8601String().substring(0, 10);
}

/// Changes item [id] behind the form's back, as another screen would.
Future<void> editItem(AppDatabase db, int id, ItemCompanion change) =>
    (db.update(db.item)..where((i) => i.id.equals(id))).write(change);
