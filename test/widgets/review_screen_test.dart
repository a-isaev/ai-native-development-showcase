import 'dart:async';

import 'package:access_review/contracts/review.dart';
import 'package:access_review/features/review_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeCommands implements ReviewCommands {
  final decisions = <(String, Verdict, String)>[];
  Completer<void>? pendingSave;
  int resets = 0;
  int downloads = 0;

  @override
  Future<void> decide(String id, Verdict verdict, String comment) async {
    decisions.add((id, verdict, comment));
    if (pendingSave case final save?) await save.future;
  }

  @override
  Future<void> downloadCsv() async {
    downloads++;
  }

  @override
  Future<void> reset() async {
    resets++;
  }
}

ReviewRow row(
  String id,
  ReviewStatus status,
  List<FindingCode> findings, {
  List<Decision> history = const [],
}) => (
  employee: (id: 'e1', name: 'Demo Analyst', role: 'Analyst'),
  assignment: (
    id: id,
    employeeId: 'e1',
    resource: 'Catalog',
    right: 'write',
    expiresOn: '2026-11-25',
  ),
  findings: findings,
  status: status,
  history: history,
);

Future<void> openScreen(
  WidgetTester tester,
  FakeCommands commands,
  List<ReviewRow> rows,
) => tester.pumpWidget(
  MaterialApp(
    home: ReviewScreen(
      view: (
        reviewDate: '2026-11-26',
        reviewer: 'Demo reviewer',
        rows: rows,
        summary: (pending: 1, approved: 2, rejected: 3),
      ),
      commands: commands,
    ),
  ),
);

void main() {
  testWidgets('combines filters and displays explanations and append order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final timestamp = DateTime.utc(2026, 11, 26);
    await openScreen(tester, FakeCommands(), [
      row('a1', ReviewStatus.pending, []),
      row(
        'a2',
        ReviewStatus.approved,
        FindingCode.values,
        history: [
          (
            assignmentId: 'a2',
            verdict: Verdict.rejected,
            reviewer: 'Demo reviewer',
            decidedAt: timestamp,
            comment: 'First entry',
          ),
          (
            assignmentId: 'a2',
            verdict: Verdict.approved,
            reviewer: 'Demo reviewer',
            decidedAt: timestamp,
            comment: 'Second entry',
          ),
        ],
      ),
      row('a3', ReviewStatus.pending, FindingCode.values),
    ]);
    expect(find.text('Review date: 2026-11-26'), findsOneWidget);
    expect(find.text('Reviewer: Demo reviewer'), findsOneWidget);

    await tester.tap(find.text('All statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approved').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All findings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Both findings').last);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('assignment-a1')), findsNothing);
    expect(find.byKey(const Key('assignment-a3')), findsNothing);
    await tester.tap(find.byKey(const Key('assignment-a2')));
    await tester.pumpAndSettle();
    expect(find.textContaining('before the review date'), findsOneWidget);
    expect(find.textContaining('Analyst role does not allow'), findsOneWidget);
    expect(
      tester.getTopLeft(find.textContaining('First entry')).dy,
      lessThan(tester.getTopLeft(find.textContaining('Second entry')).dy),
    );
  });

  testWidgets(
    'saves once and retains draft after failed persistence on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final commands = FakeCommands()..pendingSave = Completer<void>();
      await openScreen(tester, commands, [row('a1', ReviewStatus.pending, [])]);

      final reject = find.byKey(const Key('reject'));
      await tester.ensureVisible(reject);
      await tester.pump();
      await tester.tap(reject);
      await tester.pump();
      final comment = find.byKey(const Key('decision-comment'));
      await tester.enterText(comment, 'Demo reason');
      final save = find.byKey(const Key('save-decision'));
      await tester.ensureVisible(save);
      await tester.pump();
      await tester.tap(save);
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      expect(commands.decisions, [('a1', Verdict.rejected, 'Demo reason')]);

      commands.pendingSave!.completeError(StateError('Storage unavailable'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Could not save the decision'),
        findsOneWidget,
      );
      expect(tester.widget<TextField>(comment).controller!.text, 'Demo reason');
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'opens report from the keyboard, downloads CSV and confirms reset',
    (tester) async {
      final commands = FakeCommands();
      await openScreen(tester, commands, []);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Approved: 2'), findsOneWidget);
      await tester.tap(find.text('Download CSV'));
      await tester.pumpAndSettle();
      expect(commands.downloads, 1);

      final reset = find.byKey(const Key('reset'));
      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(commands.resets, 0);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Reset review'));
      await tester.pumpAndSettle();
      expect(commands.resets, 1);
    },
  );
}
