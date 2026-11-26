import 'dart:convert';

import '../contracts/review.dart';
import 'journal_storage_stub.dart'
    if (dart.library.js_interop) 'journal_storage_web.dart'
    as browser;

class BrowserDecisionStore implements DecisionStore {
  static const _key = 'access-review-demo.journal.v1';

  BrowserDecisionStore()
    : this.withStorage(
        read: browser.read,
        write: browser.write,
        remove: browser.remove,
      );

  BrowserDecisionStore.withStorage({
    required String? Function(String) read,
    required void Function(String, String) write,
    required void Function(String) remove,
  }) : _read = read,
       _write = write,
       _remove = remove;

  final String? Function(String) _read;
  final void Function(String, String) _write;
  final void Function(String) _remove;

  @override
  Future<List<Decision>> load() async {
    final raw = _read(_key);
    if (raw == null) return [];

    final journal = jsonDecode(raw);
    if (journal is! List) {
      throw const FormatException('Expected a decision journal array');
    }
    return journal.map(_decodeDecision).toList();
  }

  @override
  Future<void> replace(List<Decision> journal) async {
    final raw = jsonEncode([
      for (final decision in journal)
        {
          'assignmentId': decision.assignmentId,
          'verdict': decision.verdict.name,
          'reviewer': decision.reviewer,
          'decidedAt': decision.decidedAt.toUtc().toIso8601String(),
          'comment': decision.comment,
        },
    ]);
    _write(_key, raw);
  }

  @override
  Future<void> clear() async => _remove(_key);

  static Decision _decodeDecision(Object? entry) {
    if (entry case {
      'assignmentId': final String assignmentId,
      'verdict': final String verdictName,
      'reviewer': final String reviewer,
      'decidedAt': final String timestamp,
      'comment': final String comment,
    }) {
      final verdict = Verdict.values.asNameMap()[verdictName];
      final decidedAt = DateTime.tryParse(timestamp);
      if (verdict != null &&
          decidedAt != null &&
          decidedAt.toUtc().toIso8601String() == timestamp) {
        return (
          assignmentId: assignmentId,
          verdict: verdict,
          reviewer: reviewer,
          decidedAt: decidedAt,
          comment: comment,
        );
      }
    }
    throw const FormatException('Invalid decision in journal');
  }
}
