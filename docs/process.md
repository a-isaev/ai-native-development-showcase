# Development record

## Baseline

- The owner selected Access Review, Flutter Web and synthetic data. The
  approved scope includes findings, decisions, history and a report.
- The owner assigned the current Codex session to integration and approved
  worktree isolation for three separate Codex sessions. The owner retains
  scope decisions, coordination and acceptance.
- The owner reported prior experience with Claude Code and OpenAI Codex.
  Access Review uses OpenAI Codex. The Claude instruction file is a
  compatibility entry point.
- The integrator prepared the Web scaffold, synthetic fixture, shared Dart
  contracts and task prompts. Agent sessions remain pending.
- Initial SDK checks encountered a Flutter cache write permission error and
  a Dart VM startup failure in the current environment.

## Recording later work

For each event that occurs, record its date, session or owner, requirement
or problem, evidence, options proposed, decision and reason, changed
instructions if any, and actual commands and results. Link to public changes
or CI runs when available. Record manual acceptance separately and attribute
it to its actual reviewer. Keep private chat transcripts out of the repo.

## 2026-11-26 — shared baseline checks

- The owner approved the scaffold and authorized one local baseline commit
  after successful verification, plus three worktrees. Push and deployment
  remain pending separate authorization.
- Flutter could not update its SDK cache under the sandbox. Running the x64
  Dart formatter on the arm64 host in the same sandbox reproduced the VM
  startup failure. Outside the sandbox, the existing Flutter 3.47.7 and Dart
  3.13.5 completed formatting, dependency resolution, static analysis and the
  Web build with the repository base path. No SDK reinstall or system
  configuration change was needed. No tests were present to run.
- Git was initialized in the demonstration folder and its SSH origin was
  configured. The read-only remote query succeeded and returned no refs.
- The integrator checked the publishable files, local documentation links,
  synthetic scenarios and ignore rules. A pattern scan and manual review found
  no secrets, private paths, or private project material in the baseline.
  Gitleaks was unavailable.

- Created the authorized local baseline commit `2e42b19` and the three
  agent worktrees. Verified that A, B, and C start at that commit, each on
  its assigned branch with a clean working tree. No agent sessions started.

## 2026-11-26 — parallel Codex sessions started

- The owner confirmed that three separate Codex sessions were launched in
  parallel in their assigned Git worktrees and that each agent received its
  task. A owns domain rules and reporting, B owns the Flutter interface, and C
  owns persistence, testing, and CI/CD.
- The integrator is awaiting results and questions from the three sessions.

## 2026-11-26 — review and integration

- The owner reported that the three separately launched Codex sessions had
  finished. A reported four passing domain tests, B three passing widget
  tests, and C five passing storage tests plus a successful Web build. B and
  C explicitly left browser acceptance pending. All three reported no open
  questions about the shared contract.
- The integrator inspected the worktrees independently. Each still started
  from the shared baseline and none had tracked edits. There were 2, 8 and 2
  new files in A, C and B respectively, all within their assigned boundaries.
  Review covered the expiry boundary, journal append order, CSV quoting and
  formula prefixes, storage failure handling, UI state and workflow permissions.
  Manual inspection and a pattern scan found no private project material or
  recognizable secrets in the contributions.
- The owner authorized separate local contribution commits. The integrator
  committed A (`6f82a56`), C (`7367580`) and B (`c2b018f`), then merged
  them into main in that order without conflicts. The agent worktrees remain
  available. The stored commits represent Codex session contributions.
- The integrator wired the three components, added browser download, extended
  the report with completion and assignment results, and added an integrated
  failure test. The shared contract did not need to change. Application state
  updates only after persistence succeeds.
- The initial browser scenario passed. The expanded narrow-screen scenario
  exposed a test assumption about the report button remaining mounted during
  scrolling. The test now scrolls back to it before opening the report.
- Dependency resolution, formatting and static analysis passed. All 13 unit
  and widget tests passed, including the integrated write-failure case.
  Both workflow files parsed as YAML.
- The expanded Chrome integration test passed at 420 logical pixels. It
  exercised empty-comment rejection, saving, restoration after remount,
  chronological append history, revised totals and reset. Chrome downloaded
  a real CSV file. A local parser verified all four rows, the expected
  rejected status and the protected formula-like comment containing a comma
  and quotes.
- The release Web build passed with the repository base path. Flutter's
  icon tree-shaker reported a missing Cupertino icon font referenced by the
  compiled framework. The project declares Material icons. If the Cupertino
  glyphs need to ship, declare `cupertino_icons` and verify the rebuilt assets.
- A pattern scan of 32 publishable files passed. GitHub Actions, Pages and the
  owner's manual acceptance are pending. The integration changes and this
  entry are in the integrator's working copy.

## 2026-11-26 — owner acceptance

- The owner personally completed all 12 acceptance scenarios and reported
  no findings: appearance, filtering, business rules, comment validation,
  saving a decision, decision history, report and statistics, CSV export,
  restoration after reloading the page, revising a decision, responsive
  layout, and canceling and confirming a reset.

## 2026-11-26 — portfolio preparation

- The integrator prepared the English and Russian READMEs, a delivery case
  study, and two screenshots of the running release build in Chrome.
- Adding the Cupertino icon font dependency resolved the previous build
  warning. Formatting, analysis, all 13 unit and widget tests, the Chrome
  integration scenario and the release Web build passed again.
- The integrator checked the publication candidates and local Git objects
  for secret patterns, personal contact information, private paths and
  restricted material. A Git identity metadata issue remains to be resolved
  before publishing the history. No push or deployment was performed.

## First public CI run

- The initial push to main started CI. Dependency resolution, formatting,
  static analysis, tests and the release Web build all passed.
  [CI run](https://github.com/a-isaev/ai-native-development-showcase/actions/runs/45868501552)

## Public demo verification

- The owner configured GitHub Pages and ran the deployment workflow. The
  deployment completed successfully. The published HTML, JavaScript, font
  manifest and synthetic fixture were accessible.
- In a clean Chrome profile, the integrator confirmed comment validation,
  decision persistence after a full page reload, decision history, and the report
  showing one rejected assignment out of four. Chrome downloaded the CSV, and
  the file contained four assignments and a protected formula-like comment.
  [Live Demo](https://a-isaev.github.io/ai-native-development-showcase/) · [Deployment run](https://github.com/a-isaev/ai-native-development-showcase/actions/runs/45872846998)
