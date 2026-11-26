import 'dart:convert';
import 'dart:io';

import 'package:access_review/contracts/review.dart';
import 'package:access_review/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingStore implements DecisionStore {
  @override
  Future<List<Decision>> load() async => [];

  @override
  Future<void> replace(List<Decision> journal) async =>
      throw StateError('Write failed');

  @override
  Future<void> clear() async {}
}

void main() {
  testWidgets('failed write keeps the integrated review pending', (
    tester,
  ) async {
    final scenario = File('assets/scenario.json').readAsBytesSync();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (message) {
      final key = utf8.decode(message!.buffer.asUint8List());
      return SynchronousFuture(
        key == 'assets/scenario.json' ? ByteData.sublistView(scenario) : null,
      );
    });
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
    await tester.pumpWidget(AccessReviewApp(store: _FailingStore()));
    await tester.pumpAndSettle();
    for (final key in ['approve', 'save-decision']) {
      final button = find.byKey(Key(key));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(
      find.textContaining('Browser storage could not save'),
      findsOneWidget,
    );
    expect(find.text('Status: Pending'), findsOneWidget);
    expect(find.text('No decisions yet.'), findsOneWidget);
  });
}
