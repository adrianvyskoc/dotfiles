---
description: Personal (non-team) instructions for Reelsinary (matejkepes/ai-trip-planner) — loaded via a gitignored CLAUDE.local.md stub, never checked into the repo
---

## reelsinary — personal notes

Repo: `~/Documents/development/ai-trip-planner` · remote `https://github.com/matejkepes/ai-trip-planner` · SvelteKit + Supabase edge fns (Deno).
Worktrees live under `~/orca/workspaces/ai-trip-planner/<name>`.

These are **my** rules. The team's rules live in the repo's `CLAUDE.md` and `.claude/rules/`. Don't restate them here.

### Every PR description carries a code breakdown

Every PR I open or update gets a `## Code breakdown` section. It shows how many lines are production code, how many are tests, Storybook, and mocks or fixtures. The script counts them. Never estimate them by hand.

- **Why:** a "+1,900" PR reads very differently when a third of it is tests. Matej reviews every PR, and the breakdown tells him where the real review work is before he opens the diff.
- **How to apply:**
  1. On the PR branch, run `~/.ai/projects/reelsinary/scripts/pr-code-breakdown.sh <base>`.
     - `<base>` is the PR's own base branch (`gh pr view --json baseRefName -q .baseRefName`), fetched first.
     - For a stacked PR that is the parent branch, not `master`. Otherwise the count includes the parent PR's code.
  2. Paste its table as-is. Add at most one sentence of reading, and only when something stands out. Examples: "the server line is mostly the new migration's RPC", or "no tests: copy-only change".
  3. Wrap the section in `<!-- code-breakdown:start base=<base> sha=<git rev-parse --short HEAD> -->` and `<!-- code-breakdown:end -->`.
     - On a rerun, replace only what sits between the markers.
     - Leave the rest of the body untouched, including the `ux-copy-sync` block.
  4. Refresh it whenever the branch gets new commits or is rebased onto a new base, in the same `gh pr edit` that updates the rest of the description.
  5. Editing a PR description is outward-facing: show the new body and wait for a yes, same as the other PR text.

**What the script counts as what.** The first match wins, so a `*.test.ts` file inside `supabase/functions/` counts as a test, not as server code.

| Kind | Paths |
|---|---|
| Generated | `*.gen.ts`, `deno.lock`, `package-lock.json`, `static/startup/` |
| Mocks & fixtures | `__mocks__/`, `mock/`, `mocks/`, `fixtures/`, `*fixtures.ts`, `test-admin.ts`, `fake*.ts` |
| Storybook | `*.stories.svelte`, `*.stories.js`, `.storybook/` |
| Tests | `*.test.*`, `*.spec.*`, `*.itest.ts`, `supabase/itests/`, `tests/` |
| Docs & AI rules | `docs/`, `*.md`, `.claude/` |
| Migrations | `supabase/migrations/` |
| Client code | `src/`, `static/` |
| Server code | `supabase/functions/`, `workers/` |
| Scripts & config | everything else |

- **Fakes written inside a test file count as tests.** Most of this repo's fakes are like that (ports objects, `fakeAdmin` calls). Only files on their own show as mocks. Don't move fakes out of test files to make the mocks number look bigger.
- **A path that lands in the wrong kind** (a new mock folder, a new generated file): fix the script's patterns and this table in the same dotfiles commit. Never fix the numbers by hand in the PR.

### Where these rules are loaded

`aic --project` names the project after the main repo's folder (`ai-trip-planner`), so wire it to this file by name. Run this in each worktree, since `CLAUDE.local.md` sits in the worktree root:

```sh
aic --project reelsinary
```
