import 'dart:convert';

import 'package:access_review/contracts/review.dart';
import 'package:access_review/persistence/browser_decision_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Map<String, String> storage;
  late BrowserDecisionStore store;
  const journalKey = 'access-review-demo.journal.v1';
  final timestamp = DateTime.parse('2026-11-26T11:30:00+03:00').toLocal();
  final Decision rejected = (
    assignmentId: 'a2',
    verdict: Verdict.rejected,
    reviewer: 'Demo reviewer',
    decidedAt: timestamp,
    comment: 'Expired, "review required"\nDemo note',
  );
  final Decision approved = (
    assignmentId: 'a2',
    verdict: Verdict.approved,
    reviewer: 'Demo reviewer',
    decidedAt: timestamp,
    comment: '',
  );

  BrowserDecisionStore openStore() => BrowserDecisionStore.withStorage(
    read: (key) => storage[key],
    write: (key, value) => storage[key] = value,
    remove: storage.remove,
  );

  setUp(() {
    storage = {};
    store = openStore();
  });

  test('missing journal loads as empty', () async {
    expect(await store.load(), isEmpty);
  });

  test('round trips UTC timestamps and retains append order at ties', () async {
    await store.replace([rejected, approved]);
    final encoded = jsonDecode(storage[journalKey]!) as List;
    expect(encoded.first['decidedAt'], '2026-11-26T08:30:00.000Z');
    final restored = await openStore().load();
    expect(restored.map((decision) => decision.verdict), [
      Verdict.rejected,
      Verdict.approved,
    ]);
    expect(restored.first.comment, rejected.comment);
    expect(restored.first.reviewer, rejected.reviewer);
    expect(restored.first.assignmentId, rejected.assignmentId);
    expect(restored.first.decidedAt, timestamp.toUtc());
    expect(restored.last.decidedAt, timestamp.toUtc());
    await store.replace([approved]);
    expect(await store.load(), hasLength(1));
  });

  test(
    'clear deletes only the current demo journal and is idempotent',
    () async {
      storage['another-app'] = 'keep';
      storage['access-review-demo.journal.v2'] = 'keep';
      await store.replace([rejected]);
      await store.clear();
      await store.clear();
      expect(await store.load(), isEmpty);
      expect(storage, {
        'another-app': 'keep',
        'access-review-demo.journal.v2': 'keep',
      });
    },
  );

  test(
    'malformed JSON and invalid records surface as decode failures',
    () async {
      await store.replace([rejected]);
      final valid = (jsonDecode(storage[journalKey]!) as List).single as Map;
      for (final raw in [
        '[',
        '{}',
        '[null]',
        jsonEncode([
          valid,
          {...valid, 'verdict': 'unknown'},
        ]),
        jsonEncode([
          {...valid, 'decidedAt': '2026-11-31T08:30:00.000Z'},
        ]),
        jsonEncode([
          {...valid, 'comment': null},
        ]),
      ]) {
        storage[journalKey] = raw;
        await expectLater(store.load(), throwsFormatException);
        expect(storage[journalKey], raw);
      }
    },
  );

  test('storage failures propagate from read, write and clear', () async {
    final failure = StateError('Storage unavailable');
    final failing = BrowserDecisionStore.withStorage(
      read: (_) => throw failure,
      write: (_, _) => throw failure,
      remove: (_) => throw failure,
    );
    await expectLater(failing.load(), throwsA(same(failure)));
    await expectLater(failing.replace([rejected]), throwsA(same(failure)));
    await expectLater(failing.clear(), throwsA(same(failure)));
  });
}
