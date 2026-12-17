---
description: Personal (non-team) instructions for efabrica/ebox-app — loaded via a gitignored CLAUDE.local.md stub, never checked into the repo
---

## ebox-app — personal notes

Repo: `~/Documents/development/efabrica/ebox-app` · remote `git@git.efabrica.sk:ebox/frontend/ebox-app.git` · Nuxt · pnpm@9.15.9.

These are **my** rules. The team's rules live in the repo's `.ai/rules/` and are already loaded via the generated `CLAUDE.md` — do not restate them here.

### Never hand-edit the generated AI config

`.ai/` is the source of truth. `CLAUDE.md`, `.mcp.json`, `.claude/skills/`, `.claude/agents/` and `.cursor/` are **generated** by `pnpm sync:ai` (`commands/sync-ai.ts`), are gitignored, and are rebuilt on every `pnpm install`.

- **Why:** anything written straight into those paths is silently lost on the next install. `syncDir()` also prunes files it did not generate as orphans, so a hand-added skill gets deleted, not just overwritten.
- **How to apply:** to change shared AI config, edit `.ai/<rules|skills|agents>/…` then run `pnpm sync:ai`. To change *my* config, use the private paths below.

### Where my private config is safe from sync:ai

`/.claude/` is fully gitignored in this repo, and `sync-ai.ts` only prunes inside its own destination roots. So:

| Path | Safe? | Use for |
| --- | --- | --- |
| `CLAUDE.local.md` (root) | ✅ not a sync target | personal instructions (imports this file) |
| `.claude/commands/` | ✅ not a sync target | personal slash commands |
| `.claude/settings.local.json` | ✅ not a sync target | personal permissions / env |
| `.claude/skills/` | ❌ pruned as orphan | — use `.ai/skills/` + `pnpm sync:ai` |
| `.claude/agents/` | ❌ pruned as orphan | — use `.ai/agents/` + `pnpm sync:ai` |

`CLAUDE.local.md` is not covered by the repo's `.gitignore` (which only lists `/CLAUDE.md`), so it is kept private via `.git/info/exclude` instead — never add it to the shared `.gitignore`.

### Private /review-task command

`/review-task [jira-url-or-key]` reviews the current branch against its Jira zadanie (fetches the ticket, runs the team `review-branch` checklist, reports requirement coverage). It is defined in the dotfiles at `~/.ai/projects/ebox-app/commands/review-task.md` and symlinked into `.claude/commands/` by `aic --project` — if it's missing in a fresh worktree or machine, rerun `aic --project` there. Never move it into `.ai/skills/` (that commits it to the team repo) or `.claude/skills/` (pruned by sync:ai).

### Private /start-task command

`/start-task <jira-url-or-key> [--here]` is how a task begins: it fetches the ticket **and its comments** through the Atlassian Rovo MCP, provisions a worktree from `origin/master` (branch `<KEY>/<slug>`), inspects the affected code, and returns a short zhrnutie + proposal + questions to confirm — it never implements. Defined at `~/.ai/projects/ebox-app/commands/start-task.md`, symlinked into `.claude/commands/` by `aic --project`, same lifecycle and same "never move it into `.ai/skills/` or `.claude/skills/`" caveat as `/review-task` above.

- **Why:** every task session opened the same way by hand — paste the Jira link, "sprav worktree", "pozri si zadanie a hlavne komentáre", "navrhni riešenie" — and the hand-typed version kept skipping one of those (usually the comments, or the `pnpm install` that generates `CLAUDE.md` in a fresh worktree).
- **How to apply:** when I paste a Jira link with "ideme pracovať na tomto" / "pozri si zadanie" and no other instruction, behave as if `/start-task <link>` was invoked. `--here` (or "na aktuálnej branchi") means no new worktree.

### Private /ebox-help command

`/ebox-help [filter | name]` prints what this session can do — the three private commands, the team skills (marked `[manual]` / `[auto]`), global commands and skills, agents, MCP servers and the section titles of this file — generated live from disk via inline `!` shell, so it cannot go stale. `/ebox-help review` filters, `/ebox-help sync` explains one command with examples. Read-only. Same location and lifecycle as the other private commands.

- **Why:** the inventory is spread over five places (`.claude/commands/`, `.ai/skills/`, `~/.claude/`, `.ai/mcp.json`, this file) and I kept asking "čo všetko mám dostupné?".
- **How to apply:** when I ask what commands, skills or tools exist here, run `/ebox-help` instead of listing from memory.

### Private /sync command

`/sync [master|R15]` is the "rebasni s aktuálnym mastrom" routine: rebase the current branch onto the latest base, resolve only the two mechanical conflicts (`vitest.config.ts` include list, `CHANGELOG.md` Unreleased entries — keep both sides), `pnpm install` when the lockfile moved, run `pnpm lint && pnpm format && pnpm typecheck`, then **ask** before `git push --force-with-lease --no-verify`. Same file location and lifecycle as the other two private commands.

- **Why:** the rebase was requested by hand in 17 sessions and the follow-up was forgotten every other time — a stale `node_modules` after a `@efabrica/player` bump fails typecheck with misleading errors, and once the branch got rebased onto master when its MR targeted `R15`.
- **How to apply:** "rebase with latest master", "rebasni s mastrom", "updatni branch" → `/sync`. When the base is not obvious (branch cut from `R15`, MR targets `R15`), ask which base; never guess `master`.

### Private /ebox-env command

`/ebox-env <staging|preprod> [n] [cz|sk|si|ro] [v1.xx]` points the current tree's `.env.local` at another backend: rewrites only the 8 active backend URL lines (`web/http/ws/ebox/falcon<n>.cms[-<cc>].jyxo-<stag|preprod>.<cz|net>`, version in the three `/api/<ver>` URLs). Omitted tokens keep the current value. Prod is refused. Same location and lifecycle as the other private commands.

- **Why:** switching instance by hand meant editing 8 lines and getting one of them wrong — the number, `cms` vs `cms-si`, `.cz` vs `.net`, or the version left old in one of the three API URLs.
- **How to apply:** "nastav env na staging 1", "prepni na SI preprod", "daj tam v1.13" → `/ebox-env`. When a ticket names an environment (`[SI stage:1]`, `/api/v1.14/…`), use it.

### GitLab, not GitHub

The remote is self-hosted GitLab (`git.efabrica.sk`).

- **Why:** `gh` CLI does nothing useful here, and the review artifact is a **merge request**, not a pull request.
- **How to apply:** say "MR" not "PR". Use `glab` or the web UI. The repo's `analyze-mr` and `review-branch` skills are the intended entry points.

### Always push with `--no-verify`

`git push --no-verify` in this repo. Every time.

- **Why:** the lefthook `pre-push` hook runs an `interactive: true` job (`commands/check-master-push.sh`) that waits for a typed confirmation. An agent cannot answer that prompt, so the push just hangs.
- **How to apply:** this changes *how* to push, never *whether* — the standing rule that every push needs my explicit approval first still applies in full. `--no-verify` also skips the hook's `lint`, `format` and `typecheck` jobs, so run `pnpm lint && pnpm format && pnpm typecheck` manually before pushing instead of relying on the hook.

### Suggest a branch name for every implemented feature

Branches are `<TICKET-KEY>/<kebab-slug>` — the ticket number first, then a short one-line kebab description (e.g. `EPIK-15862/stats-drawer-design-fixes`). The key is usually `EPIK-<n>` or `EPIKRO-<n>`, but any `<PREFIX>-<n>` project key is valid — what matters is that the ticket number leads the branch name.

- **Why:** the ticket key in the branch name is load-bearing downstream — the `CHANGELOG.md` entry and the MR title both take their Jira key from it.
- **How to apply:** every time a feature gets implemented (or new work starts), proactively suggest a branch name in this format, unprompted. Ask for the ticket number if I have not given one — do not invent a branch name without a ticket prefix.

### Commit messages are `[<KEY>] <summary>` — no Conventional Commits type

One line: the Jira key in square brackets, a space, then a short lowercase imperative summary. `[EPIK-16939] fix registration focus order and keyboard access to password reveal`. Several keys stack: `[EPIK-16859][EPIK-16853] …`. No `feat:`/`fix:` prefix, no scope, no body.

- **Why:** this is the repo's convention (the team rule says only "start with the Jira ticket number"; the bracketed form is what the log actually uses) and it is what the `analyze-mr` tooling and release notes parse. A handful of `fix(scope): …` commits slipped in from my global habit — do not add more.
- **How to apply:** this **overrides the message format** of the global `commit-discipline` rule for this repo; everything else in that rule (ask before every commit, show the draft) still holds. **Never a commit body here — not even the short *why* the global rule allows.** The why goes into the MR description and the Jira ticket. Take the key from the branch name. A commit with no ticket (tooling, cleanup) is a bare imperative summary, no brackets.

### Every finished change updates CHANGELOG.md

A change is not done until the root `CHANGELOG.md` has an entry for it. Add it under `## [Unreleased]`, in the matching `### Added` / `### Changed` / `### Fixed` / `### Removed` subsection.

- **Why:** the changelog is how the release notes get written; an entry added later, in bulk, loses the ticket mapping.
- **How to apply:** lowercase description, then the Jira ticket, then the Azure work item — **always with a space between the two brackets**:

  ```markdown
  - update ro branding notions to uppercase [EPIKRO-1637] [139094]
  ```

  - **English only.** Every entry is written in English, regardless of what language we spoke in during the task. This is the opposite of the MR description, which is Slovak — do not mix the two up.
  - **Jira ticket — required.** `EPIK-<n>` or `EPIKRO-<n>` (other `<PREFIX>-<n>` forms appear too). Take it from the branch name.
  - **Azure work item — immediately after, in its own brackets, separated by one space.** Usually one number (`[143020]`); some entries carry two, written `[143671 - 129407]`.
  - **No Azure number → `[internal]`**, e.g. `- fix cwElement wrapping [EPIK-15852] [internal]`. Purely internal work with no ticket at all is just `- <description> [internal]`.
  - If I have not given the Azure number, **ask for it** — do not guess it and do not quietly fall back to `[internal]`.

  The existing file is inconsistent about that space (`[TICKET] [AZ]` roughly 94 entries, `[TICKET][AZ]` roughly 20). Write new entries with the space; leave old ones alone.

### Fill in the MR description when a task is done

The MR template is committed at `.gitlab/merge_request_templates/default.md`. **Read that file** and fill it — do not reproduce it from memory here, it can change.

**Write the MR description in Slovak. Always.** Popis, every test case step and expected result. The one exception is the **MR title, which is always English** (see the table below). This holds even when the whole session ran in English, even when the code, ticket and Figma notes are in English, and even when I write to you in English — the MR is read by Slovak-speaking reviewers, so the language of the MR does not follow the language of the conversation. Do not ask which language to use; do not produce an English draft "to be translated later".

Note the split: **MR description is Slovak; MR title and `CHANGELOG.md` are English.** Same task, two languages.

- **Why:** the template exists because reviewers were getting MRs with no reproducible test steps. An empty test case section, or "viď Jira", gets the MR sent straight back.
- **How to apply:** once the code is finished and the `CHANGELOG.md` entry is in, hand me the filled description as one copy-pasteable markdown block, unprompted.

| Field | What to do |
| --- | --- |
| MR **title** | `[EPIK-<n>] <short summary in English>` — **English, never Slovak**, even though the body is Slovak. The Jira key must be in the *title*, not only the body. Take it from the branch name. |
| **Env** | ask — unless the diff makes it unambiguous (RO-only code → `RO PROD`) |
| **URL** | ask |
| **User** | ask |
| **Figma** | use the link if I gave one this session; otherwise delete the row, as the template says |
| **Popis** | optional — write it only when the change is non-obvious or a refactor (then explain *why this approach*), skip it otherwise |
| **Test case** | **write it from the actual diff** — this is the one section I really need |
| **Reviewer** checkbox | leave unchecked; that box belongs to the reviewer |

Test cases are the part worth effort:

- numbered, each one `Krok: … → Expected: …`, concrete enough that a reviewer can click through without reading the code
- derive them from what actually changed, and cover **only what cannot be read off the Jira ticket** — do not restate the ticket
- never emit `…` or "viď Jira" as a placeholder

Anything that needs a value I genuinely cannot derive — Env, URL, User — goes into a short explicit list of questions **above** the block. Do not leave it as a silent empty field for me to discover later.

### Acceptance criteria come from the spec and go into the MR

Derive the acceptance criteria from the spec: the partner spec (see the team rule on specification documents) or the Jira ticket with its comments. When there is no spec, we define the criteria ourselves and agree on them before implementing. List **all** of them in the MR description, each with its spec citation.

- **Why:** reviewers need to see what the change was checked against and where each requirement comes from, so invented criteria cannot pass for specified ones.
- **How to apply:** add this section to the MR description, in Slovak, even though the team template has no such section:

  ```markdown
  ## Správanie podľa specu

  [<názov specu>](<link>). Ak sa niečo z tohto má správať inak, je to zmena oproti specu.

  | Spec (sekcia) | Citácia | Stav v MR |
  | --- | --- | --- |
  | Data saving | "user fills in data, but then clicks the skip button, so data is not saved" | ✅ vypísané polia sa zahodia |
  | Slide Genres → CTA Button | "clicking the button saves selected genres" | ✅ aj predvybrané |

  Spec nerieši: <otázka> (<ako sa to správa v MR>).
  ```

  - One row per criterion. `Spec (sekcia)` names the section, with `→` for a subsection. `Citácia` is the exact sentence in its original language.
  - `Stav v MR` is ✅ or ❌ plus a few words on what the app does; for ❌, say why.
  - Behaviour the spec does not cover goes under `Spec nerieši:`, one line each.
  - No spec at all: the heading is `## Akceptačné kritériá`, with columns `Kritérium (vlastné)` and `Stav v MR`.
  - The "do not restate the ticket" limit applies to test cases only, not to this section.

### Every MR: assign me and squash on merge

Every MR in this repo has me as the assignee (GitLab username `vyskoc`) and the "Squash commits when merge request is accepted." checkbox checked. No exceptions, and do not ask.

- **Why:** I asked for both on every MR — the MR must sit on my assigned list, and the branch must land on the target as one commit.
- **How to apply:**
  - **New MR via `glab`:** `glab mr create --assignee vyskoc --squash-before-merge …`
  - **Existing MR via `glab`:** `glab mr update <iid> --assignee +vyskoc`. Keep the `+`: without it the existing assignees are replaced. `--squash-before-merge` on `update` is a **toggle**, so first read the state with `glab mr view <iid> -F json` and pass the flag only when `squash` is `false`.
  - **MR opened in the web UI:** when you hand me the description block, add one line reminding me to click "Assign to me" and check the squash box.

### Worktrees

This repo uses nested worktrees under `.claude/worktrees/`, covered by the global `~/.claude` git exclude rules. Create them with the `EnterWorktree` tool (`name: "<KEY>/<slug>"`), which also moves the session into the worktree; the base is `origin/master` by default. A sibling `../ebox-app-worktrees/` directory also exists but is not the preferred location.

- **Why:** nested worktrees still find the root `CLAUDE.local.md` through the upward file walk, so no per-worktree stub is needed. Sibling worktrees do **not** — they need their own one-line stub. And a plain `cd` into a worktree does not persist across tool calls, while `EnterWorktree` does.
- **How to apply:** prefer `.claude/worktrees/` here. This overrides the sibling-path convention from the `worktree-discipline` rule. Three gotchas learned the hard way:
  - **A fresh worktree has no `CLAUDE.md`** — it is gitignored and generated. Run `pnpm install --frozen-lockfile` right after creating the worktree: `prepare` runs `sync:ai` (team rules, skills, agents) and `nuxt prepare` (types for typecheck). Until then the worktree runs with **no team rules**.
  - **Keep the directory name flat.** When creating manually, use `.claude/worktrees/<KEY>-<slug>` for branch `<KEY>/<slug>` — a nested `<KEY>/<slug>` directory leaves an empty `<KEY>/` folder behind after `git worktree remove`. `EnterWorktree` flattens the name itself.
  - **Dev server in a worktree needs `.env.local`, `localhost.pem`, `localhost-key.pem`** copied from the main tree, and its own port when the main tree's server is running (`NUXT_PUBLIC_DEV_SERVER_URL=https://localhost:<port>` appended to the worktree's `.env.local`).
  - Run `git branch --unset-upstream` in a new worktree so a bare `git push` cannot target master.
