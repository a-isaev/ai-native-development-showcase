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
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    const comment = 'Expired access confirmed in browser review';
    await startApp();
    await tapKey('assignment-a2');
    await tapKey('reject');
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

    // Dispose in-memory state and start a new app on the same browser origin.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp();
    await tapKey('assignment-a2');
    expect(find.textContaining(comment), findsOneWidget);
    expect((await BrowserDecisionStore().load()).single, decision);
  });
}
