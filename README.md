# Access Review

[Русская версия](README.ru.md)

Access Review is an independent demo of how I organize AI-native software development. It follows a real delivery cycle from an agreed scope and parallel assignments to independent review, integration, automated checks, and my own acceptance of the running product.

I have 8 years and 10 months of commercial Unity/C# development experience. For this demo I set the objectives, agreed the plan and acceptance criteria, launched and coordinated three independent OpenAI Codex sessions, and made the decisions on scope and readiness. Codex agents wrote the implementation. A separate Codex integrator reviewed their changes, connected the components, and ran the combined checks. I manually accepted the result.

## The product

A reviewer inspects fictional employees' access assignments, sees why an assignment may be expired or outside the stated role, and approves or rejects it. The app retains the decision history in browser storage, shows current totals and progress, and exports the report as CSV. The built-in scenario uses a fixed review date so that the findings are reproducible.

![Access Review desktop queue and assignment details](docs/screenshots/desktop.png)

![Access Review on a narrow screen](docs/screenshots/narrow.png)

## How the work was organized

Before starting the implementation sessions, we agreed on the behavior and the integrator defined a shared Dart contract and a synthetic fixture. Each agent received a task card with its acceptance criteria and exclusive editing paths. All three Git worktrees started at the same baseline. [Agent instructions](AGENTS.md) · [Shared contract](docs/contracts.md) · [Task prompts and worktree setup](docs/session-launch.md)

```mermaid
flowchart LR
    H["Owner · scope and acceptance"] --> I["Codex integrator · baseline and contracts"]
    I --> A["Codex A · rules and reporting"]
    I --> B["Codex B · interface"]
    I --> C["Codex C · storage, tests and CI/CD"]
    A --> R["Integrator · independent review"]
    B --> R
    C --> R
    R --> M["Local integration · A → C → B"]
    M --> T["Automated checks and browser scenario"]
    T --> V["Owner · manual acceptance"]
```

| Session | Owned paths | Responsibility |
| --- | --- | --- |
| A | `lib/domain/`, `test/domain/` | Risks, current status, report totals, CSV |
| B | `lib/features/`, `test/widgets/` | Queue, filters, decisions, history, report UI |
| C | `lib/persistence/`, `test/persistence/`, `integration_test/`, `.github/workflows/` | Journal storage, browser scenario and delivery workflows |
| Integrator | Shared contracts, fixtures, entry point and project documentation | Review, composition and verification of the combined product |

The integrator inspected all 12 contribution files, including untracked files, against the edit scopes and contract. The separate agent commits merged locally in the order A → C → B without conflicts. The [development record](docs/process.md) distinguishes reported results from independently observed checks and the owner's acceptance.

[Delivery case study](docs/case-study.md)

## Application design

The Flutter interface renders a shared review view and invokes commands. Dart rules derive findings, current status and report totals from the scenario and the append-ordered decision journal. The entry point saves the journal before updating the view, so a failed write leaves the prior decision visible. Browser adapters handle local storage and CSV downloads. The domain and widget tests run with controlled inputs, and the Chrome scenario exercises the connected application.

## Run and reproduce

Use Flutter 3.47.7 for the checked setup.

```sh
flutter pub get
flutter run -d chrome --web-port 8080
```

Open the queue, reject an assignment with a comment, open the report, export CSV, then refresh the same browser address. Revisit the assignment, change the decision, and check that history retains both entries. To reproduce the engineering workflow, start three local Codex sessions from the same baseline and give each its [task card](docs/session-launch.md). Keep scope changes with the integrator and review each diff before merging.

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test test
flutter build web --release --base-href /ai-native-development-showcase/
```

With a matching ChromeDriver listening on port 4444, run the browser scenario.

```sh
flutter drive -d web-server --browser-name=chrome --headless \
  --driver=integration_test/browser_driver.dart \
  --target=integration_test/review_browser_test.dart
```

## Results and limits

- The local suite passed 13 unit and widget tests. The Chrome scenario covered validation, history, persistence, reporting and reset at a narrow width. The downloaded CSV was parsed independently.
- I completed all 12 manual acceptance scenarios without findings, including a full page reload, responsive layout, and cancellation and confirmation of reset.
- [CI](.github/workflows/ci.yml) defines formatting, analysis, tests and Web build. The [Pages workflow](.github/workflows/pages.yml) is manually triggered and builds for the repository's base path. The first CI run passed. Pages deployment is pending. [CI run](https://github.com/a-isaev/ai-native-development-showcase/actions/runs/45868501552)
- The demo uses fictional data and stores decisions per browser origin. It has no server, authentication or corporate integration.

Expected Pages URL after deployment is `https://a-isaev.github.io/ai-native-development-showcase/`. In the target repository, select **GitHub Actions** as the Pages build source before dispatching the workflow.

## Portfolio context

Universal Game Kit is my private reusable infrastructure for AI-assisted game development. It reduces repeated work across my own games and supports routine development, build and publishing automation. Its first working version took several days and was expanded over time. Access Review was developed independently for this portfolio.

Public projects · [Bun Blade](https://paraigr.ru/bun-blade/) · [Katana Kitchen](https://paraigr.ru/katana-kitchen/) · [Timber Revenge](https://paraigr.ru/timber-revenge/) · [Tower Secrets](https://paraigr.ru/tower-secrets/) · [Candy Rise](https://www.roblox.com/games/98185259172820/Candy-Rise)
