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
