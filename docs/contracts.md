# Access Review contracts

The shared Dart API lives in [review.dart](../lib/contracts/review.dart). The
integrator wires rules, state, persistence, and the UI in the application entry
point. All fixtures are fictional. The four assignments in the seed fixture
cover neither finding, expiry only, role mismatch only, and both, in that order.

- **Rules.** Agent A exports `DefaultReviewRules()` from `lib/domain/review_rules.dart`.
  Compare calendar-only ISO dates against the fixed scenario date. Equality is
  active. Missing expiry means no expiry. Missing permission in a role's matrix
  triggers a role finding. Retain fixture order. A journal is in append order.
  Use its last matching entry as current status, including when timestamps tie.
  Reject blank rejection comments. CSV columns in order are
  `assignment_id,employee,resource,right,status,findings,reviewer,decided_at,comment`.
  Use enum names, pipe-separated findings, UTC ISO timestamps and empty decision
  fields for pending rows. Escape CSV fields and neutralize spreadsheet formula
  prefixes in text.
- **UI.** Agent B exports `ReviewScreen(view:, commands:)` from
  `lib/features/review_screen.dart`. Show the date and reviewer, explain findings
  using row data and display local errors from commands. The integrator rebuilds
  the screen with the next view after successful persistence. Use stable widget
  keys `assignment-<id>`, `reject`, `approve`, `decision-comment`,
  `save-decision`, `report` and `reset` where relevant.
- **Persistence.** Agent C exports `BrowserDecisionStore()` from
  `lib/persistence/browser_decision_store.dart`. Store the whole journal under a
  demo-specific, versioned key. Persist UTC timestamps and preserve append order.
  Missing data loads as an empty list. Surface I/O and decode failures. Clear
  only the demo journal. Propose any dependency change to the integrator.
- **Integration.** Serialize mutations. Persist before replacing in-memory state.
  On failure propagate an error and preserve the previous view. Use a separate
  browser adapter for CSV downloads in the integration phase. The UI calls the
  command and handles errors. Open contract questions go to the integrator.
