import 'dart:io';

import 'package:access_review/contracts/review.dart';
import 'package:access_review/domain/review_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const rules = DefaultReviewRules();
  final scenario = rules.parseScenario(
    File('assets/scenario.json').readAsStringSync(),
  );
  final instant = DateTime.parse('2026-11-26T12:00:00+03:00');

  Decision decision(String id, Verdict verdict, [String comment = '']) => (
    assignmentId: id,
    verdict: verdict,
    reviewer: '+Demo reviewer',
    decidedAt: instant,
    comment: comment,
  );

  test('fixture order, equality, missing expiry and independent findings', () {
    final rows = rules.rows(scenario, []);
    expect(rows.map((row) => row.assignment.id), ['a1', 'a2', 'a3', 'a4']);
    expect(rows.map((row) => row.findings), [
      <FindingCode>[],
      [FindingCode.expired],
      [FindingCode.outsideRole],
      [FindingCode.expired, FindingCode.outsideRole],
    ]);
  });

  test('last appended decision wins, including tied and older timestamps', () {
    final first = decision('a1', Verdict.approved);
    final tied = decision('a1', Verdict.rejected, 'Demo reason');
    final rows = rules.rows(scenario, [
      first,
      decision('a2', Verdict.approved),
      tied,
    ]);
    expect(rows.first.history, [first, tied]);
    expect(rows.first.status, ReviewStatus.rejected);
    expect(rules.summarize(rows), (pending: 2, approved: 1, rejected: 1));

    final older = (
      assignmentId: 'a1',
      verdict: Verdict.approved,
      reviewer: 'Demo reviewer',
      decidedAt: instant.subtract(const Duration(days: 1)),
      comment: '',
    );
    expect(
      rules.rows(scenario, [tied, older]).first.status,
      ReviewStatus.approved,
    );
  });

  test('only a rejection requires a nonblank comment', () {
    for (final blank in ['', ' \t\n']) {
      expect(
        rules.validateDecision(decision('a1', Verdict.rejected, blank)),
        isNotNull,
      );
      expect(
        rules.validateDecision(decision('a1', Verdict.approved, blank)),
        isNull,
      );
    }
    expect(
      rules.validateDecision(decision('a1', Verdict.rejected, ' Demo reason ')),
      isNull,
    );
  });

  test('CSV exports pending fields, latest decisions and protected text', () {
    final rows = rules.rows(scenario, [
      decision('a4', Verdict.approved, 'Superseded'),
      decision('a4', Verdict.rejected, '=Demo,"quoted"\nnext line'),
    ]);
    expect(
      rules.toCsv(rows),
      [
        'assignment_id,employee,resource,right,status,findings,reviewer,decided_at,comment',
        'a1,Demo Employee One,Demo Catalog,read,pending,,,,',
        'a2,Demo Employee One,Demo Archive,read,pending,expired,,,',
        'a3,Demo Employee Two,Demo Catalog,write,pending,outsideRole,,,',
        "a4,Demo Employee Two,Demo Archive,admin,rejected,expired|outsideRole,"
            "'+Demo reviewer,2026-11-26T09:00:00.000Z,\"'=Demo,\"\"quoted\"\"\nnext line\"",
      ].join('\r\n'),
    );
  });
}
