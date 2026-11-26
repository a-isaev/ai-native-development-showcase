enum FindingCode { expired, outsideRole }

enum Verdict { approved, rejected }

enum ReviewStatus { pending, approved, rejected }

typedef Employee = ({String id, String name, String role});
typedef Assignment = ({
  String id,
  String employeeId,
  String resource,
  String right,
  String? expiresOn,
});
typedef Scenario = ({
  int version,
  String reviewDate,
  String reviewer,
  Map<String, List<String>> allowedRights,
  List<Employee> employees,
  List<Assignment> assignments,
});
typedef Decision = ({
  String assignmentId,
  Verdict verdict,
  String reviewer,
  DateTime decidedAt,
  String comment,
});
typedef ReviewRow = ({
  Employee employee,
  Assignment assignment,
  List<FindingCode> findings,
  ReviewStatus status,
  List<Decision> history,
});
typedef ReviewSummary = ({int pending, int approved, int rejected});

abstract interface class ReviewRules {
  Scenario parseScenario(String json);
  List<ReviewRow> rows(Scenario scenario, List<Decision> journal);
  String? validateDecision(Decision decision);
  ReviewSummary summarize(List<ReviewRow> rows);
  String toCsv(List<ReviewRow> rows);
}

abstract interface class DecisionStore {
  Future<List<Decision>> load();
  Future<void> replace(List<Decision> journal);
  Future<void> clear();
}

abstract interface class ReviewCommands {
  Future<void> decide(String assignmentId, Verdict verdict, String comment);
  Future<void> reset();
  Future<void> downloadCsv();
}

typedef ReviewView = ({
  String reviewDate,
  String reviewer,
  List<ReviewRow> rows,
  ReviewSummary summary,
});
