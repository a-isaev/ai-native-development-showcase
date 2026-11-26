import 'dart:convert';

import '../contracts/review.dart';

class DefaultReviewRules implements ReviewRules {
  const DefaultReviewRules();

  @override
  Scenario parseScenario(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return (
      version: data['version'] as int,
      reviewDate: data['reviewDate'] as String,
      reviewer: data['reviewer'] as String,
      allowedRights: (data['allowedRights'] as Map<String, dynamic>).map(
        (role, rights) => MapEntry(role, List<String>.from(rights as List)),
      ),
      employees: [
        for (final employee in data['employees'] as List)
          (
            id: employee['id'] as String,
            name: employee['name'] as String,
            role: employee['role'] as String,
          ),
      ],
      assignments: [
        for (final assignment in data['assignments'] as List)
          (
            id: assignment['id'] as String,
            employeeId: assignment['employeeId'] as String,
            resource: assignment['resource'] as String,
            right: assignment['right'] as String,
            expiresOn: assignment['expiresOn'] as String?,
          ),
      ],
    );
  }

  @override
  List<ReviewRow> rows(Scenario scenario, List<Decision> journal) {
    final employees = {
      for (final employee in scenario.employees) employee.id: employee,
    };
    final historyByAssignment = <String, List<Decision>>{};
    for (final decision in journal) {
      (historyByAssignment[decision.assignmentId] ??= []).add(decision);
    }

    return scenario.assignments.map((assignment) {
      final employee = employees[assignment.employeeId];
      if (employee == null) {
        throw FormatException('Unknown employee: ${assignment.employeeId}');
      }
      final history = historyByAssignment[assignment.id] ?? const <Decision>[];
      final expiry = assignment.expiresOn;
      return (
        employee: employee,
        assignment: assignment,
        findings: [
          if (expiry != null && expiry.compareTo(scenario.reviewDate) < 0)
            FindingCode.expired,
          if (!(scenario.allowedRights[employee.role]?.contains(
                assignment.right,
              ) ??
              false))
            FindingCode.outsideRole,
        ],
        status: switch (history.lastOrNull?.verdict) {
          null => ReviewStatus.pending,
          Verdict.approved => ReviewStatus.approved,
          Verdict.rejected => ReviewStatus.rejected,
        },
        history: history,
      );
    }).toList();
  }

  @override
  String? validateDecision(Decision decision) {
    if (decision.verdict == Verdict.rejected &&
        decision.comment.trim().isEmpty) {
      return 'Enter a comment to reject this assignment.';
    }
    return null;
  }

  @override
  ReviewSummary summarize(List<ReviewRow> rows) {
    var pending = 0;
    var approved = 0;
    var rejected = 0;
    for (final row in rows) {
      switch (row.status) {
        case ReviewStatus.pending:
          pending++;
        case ReviewStatus.approved:
          approved++;
        case ReviewStatus.rejected:
          rejected++;
      }
    }
    return (pending: pending, approved: approved, rejected: rejected);
  }

  @override
  String toCsv(List<ReviewRow> rows) {
    return [
      'assignment_id,employee,resource,right,status,findings,reviewer,decided_at,comment',
      for (final row in rows) _csvRow(row),
    ].join('\r\n');
  }

  String _csvRow(ReviewRow row) {
    final decision = row.status == ReviewStatus.pending
        ? null
        : row.history.lastOrNull;
    return [
      row.assignment.id,
      row.employee.name,
      row.assignment.resource,
      row.assignment.right,
      row.status.name,
      row.findings.map((finding) => finding.name).join('|'),
      decision?.reviewer ?? '',
      decision?.decidedAt.toUtc().toIso8601String() ?? '',
      decision?.comment ?? '',
    ].map(_csvField).join(',');
  }

  static final _formulaPrefix = RegExp(r'^(?:[\t\r\n]|\s*[=+\-@＝＋－＠])');
  static final _csvSpecial = RegExp(r'[",\r\n]');

  String _csvField(String value) {
    final safe = _formulaPrefix.hasMatch(value) ? "'$value" : value;
    return _csvSpecial.hasMatch(safe)
        ? '"${safe.replaceAll('"', '""')}"'
        : safe;
  }
}
