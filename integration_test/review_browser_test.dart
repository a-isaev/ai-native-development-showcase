import 'package:access_review/contracts/review.dart';
import 'package:access_review/main.dart' as app;
import 'package:access_review/persistence/browser_decision_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rejection, history, report and restoration in the browser', (
    tester,
  ) async {
    final store = BrowserDecisionStore();
    final previous = await store.load();
    addTearDown(() async {
      if (previous.isEmpty) {
        await store.clear();
      } else {
        await store.replace(previous);
      }
    });
    await store.clear();

    Future<void> startApp() async {
      await Future<void>.sync(app.main);
      await tester.pumpAndSettle();
    }

    Future<void> tapKey(String key) async {
      final target = find.byKey(ValueKey(key));
      if (target.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          -350,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    const comment = '=Expired access, "confirmed"';
    tester.view.physicalSize = const Size(420, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await startApp();
    await tapKey('assignment-a2');
    await tapKey('reject');
    await tapKey('save-decision');
    expect(find.textContaining('Enter a comment'), findsOneWidget);
    expect(await store.load(), isEmpty);
    await tester.enterText(
      find.byKey(const ValueKey('decision-comment')),
      comment,
    );
    await tapKey('save-decision');

    final decision = (await store.load()).single;
    expect(decision.assignmentId, 'a2');
    expect(decision.verdict, Verdict.rejected);
    expect(decision.comment, comment);

    await tapKey('assignment-a2');
    expect(find.textContaining(comment), findsOneWidget);
    await tapKey('report');
    final report = find.widgetWithText(AlertDialog, 'Review report');
    expect(report, findsOneWidget);
    expect(
      find.descendant(of: report, matching: find.text('Rejected: 1')),
      findsOneWidget,
    );

    expect(find.text('Completed: 1 of 4 (25%)'), findsOneWidget);
    await tester.tap(find.text('Download CSV'));
    await tester.pumpAndSettle();

    // Dispose in-memory state and start a new app on the same browser origin.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp();
    await tapKey('assignment-a2');
    expect(find.textContaining(comment), findsOneWidget);
    expect(
      (await BrowserDecisionStore().load()).single.comment,
      decision.comment,
    );
    await tapKey('approve');
    await tapKey('save-decision');
    final history = await store.load();
    expect(history.map((entry) => entry.verdict), [
      Verdict.rejected,
      Verdict.approved,
    ]);
    await tapKey('report');
    expect(find.text('Approved: 1'), findsOneWidget);
    expect(find.text('Rejected: 0'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tapKey('reset');
    await tester.tap(find.widgetWithText(FilledButton, 'Reset review'));
    await tester.pumpAndSettle();
    expect(await store.load(), isEmpty);
    await tapKey('report');
    expect(find.text('Pending: 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
