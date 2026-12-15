---
name: pr-code-breakdown
description: Use when opening or updating any PR/MR. Adds a Code breakdown section to the description — lines and percentage of client code (source, migrations) versus developer code (tests, Storybook, mocks, tooling), counted by a script, never estimated.
user_invocable: true
---

# PR code breakdown

- **Every PR/MR description carries a `## Code breakdown` section.** It shows how many added lines are **client code** (what ships to users: source, migrations) and how many are **developer code** (tests, Storybook, mocks and fixtures, tooling and config), as line counts and percentages. The script counts them — never estimate by hand.
  - **Why:** a "+1,900" PR reads very differently when half of it is tests and stories. The split tells the reviewer where the real review work is before they open the diff.
  - **How to apply:**
    1. Fetch the base, then on the PR branch run `scripts/pr-code-breakdown.sh <base>` from this skill's folder (globally: `~/.claude/skills/pr-code-breakdown/scripts/pr-code-breakdown.sh <base>`).
       - `<base>` is the PR's own base branch (`gh pr view --json baseRefName -q .baseRefName`, or the MR's target branch), as `origin/<base>`.
       - For a stacked PR that is the parent branch, not `main`. Otherwise the count includes the parent PR's code.
    2. Paste the table and the summary line as-is under `## Code breakdown`. Add at most one sentence, and only when something stands out ("no tests: copy-only change").
    3. Wrap the section in `<!-- code-breakdown:start base=<base> sha=<git rev-parse --short HEAD> -->` and `<!-- code-breakdown:end -->`. On a rerun, replace only what sits between the markers.
    4. Refresh it whenever the branch gets new commits or is rebased, in the same edit that updates the rest of the description.

- **A project's own breakdown script wins.** If the project rules name their own script or categories (for example `~/.ai/projects/reelsinary/scripts/pr-code-breakdown.sh`), use that one instead of this generic script.
  - **Why:** a project knows its own layout (edge functions, workers, generated folders) better than generic path patterns do.
  - **How to apply:** check the project's `CLAUDE.md` / `CLAUDE.local.md` for a breakdown rule before running the generic script.

## What the script counts as what

The first match wins, so a `*.test.ts` file inside `src/` counts as a test, not as source. Percentages are shares of added lines of client + developer code; docs and generated files are listed but not counted.

| Group | Kind | Paths |
|---|---|---|
| Client code | Source | everything not matched below |
| Client code | Migrations | `migrations/` |
| Developer code | Tests | `*.test.*`, `*.spec.*`, `*.itest.*`, `*.e2e.*`, `*_test.*`, `*Test.php`, `__tests__/`, `test/`, `tests/`, `e2e/`, `cypress/`, `playwright/`, `.maestro/` |
| Developer code | Storybook | `*.stories.*`, `.storybook/` |
| Developer code | Mocks & fixtures | `__mocks__/`, `mock/`, `mocks/`, `fixtures/`, `fakes/`, `*.mock.*`, `*fixtures.*`, `fake*.*` |
| Developer code | Tooling & config | root and nested dotfiles, `.github/`, `.gitlab/`, `.husky/`, `scripts/`, `tools/`, `ci/`, `*.config.*`, `package.json`, `tsconfig*.json`, `Dockerfile*`, `docker-compose*.yml`, `Makefile`, `CMakeLists.txt` |
| Not counted | Docs & AI rules | `*.md`, `*.mdx`, `docs/`, `.claude/`, `.agents/`, `.cursor/`, `LICENSE`, `CHANGELOG` |
| Not counted | Generated | lockfiles, `*.gen.*`, `*.generated.*`, `*.snap`, `*.min.js`, `dist/`, `build/`, `__snapshots__/` |

If a repo's layout makes a category wrong (a `scripts/` folder that ships to users), say so in the one sentence under the table rather than editing the numbers.
