import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'contracts/review.dart';
import 'domain/review_rules.dart';
import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
import 'features/review_screen.dart';
import 'persistence/browser_decision_store.dart';

void main() => runApp(AccessReviewApp(store: BrowserDecisionStore()));

class AccessReviewApp extends StatelessWidget {
  const AccessReviewApp({super.key, required this.store});

  final DecisionStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Access Review',
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: _ReviewSession(store: store),
    );
  }
}

class _ReviewSession extends StatefulWidget {
  const _ReviewSession({required this.store});

  final DecisionStore store;

  @override
  State<_ReviewSession> createState() => _ReviewSessionState();
}

class _ReviewSessionState extends State<_ReviewSession>
    implements ReviewCommands {
  final _rules = const DefaultReviewRules();
  late Future<void> _loading;
  late Scenario _scenario;
  late List<Decision> _journal;
  bool _mutating = false;

  @override
  void initState() {
    super.initState();
    _loading = _load();
  }

  Future<void> _load() async {
    _scenario = _rules.parseScenario(
      await rootBundle.loadString('assets/scenario.json'),
    );
    _journal = await widget.store.load();
  }

  Future<void> _persist(
    List<Decision> next,
    Future<void> Function() operation,
  ) async {
    if (_mutating) throw StateError('A review change is already in progress.');
    _mutating = true;
    try {
      await operation();
      if (mounted) setState(() => _journal = next);
    } catch (_) {
      throw Exception('Browser storage could not save this change.');
    } finally {
      _mutating = false;
    }
  }

  @override
  Future<void> decide(
    String assignmentId,
    Verdict verdict,
    String comment,
  ) async {
    final decision = (
      assignmentId: assignmentId,
      verdict: verdict,
      reviewer: _scenario.reviewer,
      decidedAt: DateTime.now().toUtc(),
      comment: comment,
    );
    final error = _rules.validateDecision(decision);
    if (error != null) throw FormatException(error);
    final next = [..._journal, decision];
    await _persist(next, () => widget.store.replace(next));
  }

  @override
  Future<void> reset() => _persist([], widget.store.clear);

  @override
  Future<void> downloadCsv() async =>
      saveCsv(_rules.toCsv(_rules.rows(_scenario, _journal)));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Could not load the review. Check browser storage and try again.',
                  ),
                  TextButton(
                    onPressed: () => setState(() => _loading = _load()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        final rows = _rules.rows(_scenario, _journal);
        return ReviewScreen(
          view: (
            reviewDate: _scenario.reviewDate,
            reviewer: _scenario.reviewer,
            rows: rows,
            summary: _rules.summarize(rows),
          ),
          commands: this,
        );
      },
    );
  }
}
