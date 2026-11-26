# Launching the Codex sessions

Keep the current session in the original Access Review project as integrator.
The paths below are relative to the root of the demonstration repository.

1. Set up Git in the selected project and verify the intended remote and its
   history before committing. The first worktrees need a shared commit that
   contains the full baseline. Obtain separate approval for that commit.
2. If the worktrees have not already been created, run these commands from
   the project root after the baseline commit exists.
   Select the original baseline commit (the commit titled
   “Prepare Access Review development baseline”). All three worktrees must
   use that same commit, even when reproducing the process from a later main.

   ```sh
   baseline=$(git log --format=%H --fixed-strings --grep="Prepare Access Review development baseline" main)
   git worktree add -b agent/a-domain .worktrees/a-domain "$baseline"
   git worktree add -b agent/b-ui .worktrees/b-ui "$baseline"
   git worktree add -b agent/c-delivery .worktrees/c-delivery "$baseline"
   ```
3. Start three separate Codex chats, each with its existing worktree as the
   local working folder. Use the prompts below. With the Codex CLI, change to
   the indicated folder and run `codex`, then paste the prompt. For a chat using
   a manually provisioned worktree, select that folder as a local workspace.
4. Ask each agent to send back the paths it changed, test evidence, open
   questions and a handoff summary. The integrator reviews tracked and new
   files in each worktree before integrating them in the order A, C, B.
   Capture real decisions and checks in the process log.

| Session | Local working folder | Prompt to paste |
| --- | --- | --- |
| A | `.worktrees/a-domain` | [Domain and reporting](tasks/a-domain.md) |
| B | `.worktrees/b-ui` | [Flutter UI](tasks/b-ui.md) |
| C | `.worktrees/c-delivery` | [Persistence, testing and delivery](tasks/c-delivery.md) |

[Codex worktree documentation](https://learn.chatgpt.com/docs/environments/git-worktrees)
