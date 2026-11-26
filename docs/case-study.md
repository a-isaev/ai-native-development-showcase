# Case study — parallel delivery of Access Review

## Problem

Three implementation tasks needed to progress in parallel while sharing an
application model. The owner also needed evidence that the assembled product
worked and a record of how the work was checked.

## Goal

Deliver an independently runnable browser demo and preserve enough evidence
to trace requirements, task ownership, changes, integration and acceptance.

## Approach

Agree on the scenario and shared contracts before implementation. Give each
session an exclusive edit scope and its own Git worktree from the same baseline.
Review the files and integrate the contributions in dependency order.

## Human contribution

The owner selected the product, approved the plan and criteria, authorized
isolated worktrees, launched the three Codex sessions, coordinated the
assignments and authorized local integration. The owner personally tested
all 12 acceptance scenarios and reported no findings.

## AI contribution

Codex sessions A, B and C implemented the rules and CSV, the interface, and
browser persistence and delivery respectively. The separate Codex integrator
prepared the contracts and task cards, reviewed each contribution, connected
the components and ran the integrated checks.

## Implementation

The integrator checked 12 newly created files, including untracked files.
Each contribution stayed within its file boundary, and the agent commits
merged without conflicts in the order A → C → B. The composition step added
browser downloads and ensured decisions become visible only after persistence
succeeds.

## Validation

The combined suite passed 13 unit and widget tests. The Chrome integration test
covered decision changes, restoration, progress and reset on a narrow layout.
A parser independently inspected the downloaded CSV. The owner then verified
the running product, including recovery after a full page reload.

## Outcome

The locally accepted Flutter Web build accompanies a reproducible set of
requirements, contracts, task cards, tests and decision records. The first GitHub Actions CI run passed. The public demo is deployed to GitHub Pages.
[Live Demo](https://a-isaev.github.io/ai-native-development-showcase/) · [Pages run](https://github.com/a-isaev/ai-native-development-showcase/actions/runs/45872846998)
[CI run](https://github.com/a-isaev/ai-native-development-showcase/actions/runs/45868501552)

[Development record](process.md) · [Contract](contracts.md) · [Task cards](session-launch.md)
