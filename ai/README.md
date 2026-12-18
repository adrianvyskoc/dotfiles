# ai/ — reusable AI tooling library

Claude Code assets extracted from past projects and made generic enough to drop into any new repo. Copied into place via the `aic` shell command (defined in `.my_aliases`).

## Layout

| Folder / file      | What it is                                                | Where it goes in a project         |
| ------------------ | --------------------------------------------------------- | ---------------------------------- |
| `commands/`        | Claude Code slash commands (`/add-task`, `/todos`, …)     | `<project>/.claude/commands/`      |
| `skills/`          | Claude Code skills (each is a folder with a `SKILL.md`)   | `<project>/.claude/skills/`        |
| `rules/`           | CLAUDE.md fragments — copy/paste into a project CLAUDE.md  | merged into `<project>/CLAUDE.md`  |
| `agents/`          | Subagent definitions                                      | `<project>/.claude/agents/`        |
| `projects/`        | **Personal** per-project instructions (not for the team)  | imported by `<project>/CLAUDE.local.md` |
| `claude-global.md` | Claude Code user-level memory                             | symlinked to `~/.claude/CLAUDE.md` by `setup.sh` |
| `claude-settings.json` | Claude Code user settings (model, effort, plugins, theme) | symlinked to `~/.claude/settings.json` by `setup.sh` |
| `knowledge/`       | AI-dev learning notes + dated feed, filled weekly by a scheduled task (see [`knowledge/README.md`](knowledge/README.md)) | not installed by `aic`; read in place via `~/.ai/knowledge/` |

Each asset has frontmatter with a `description:` field so `aic` can list them.

Project installs **copy** into `<project>/.claude/` (self-contained, committable). User installs (`--user`/`--global`) **symlink** into `~/.claude/` so they track this repo — edits and `git pull` propagate without re-running `aic`. (Rules always append to a `CLAUDE.md` rather than copy or symlink.)

## Personal per-project rules

`rules/`, `commands/`, `skills/` and `agents/` are things a *team* can share. `projects/` is the opposite: instructions that apply to one repo but must never be committed to it — because the repo's `CLAUDE.md` belongs to colleagues too.

Claude Code loads `CLAUDE.local.md` from a project root automatically, alongside `CLAUDE.md`. So the pattern is a **one-line stub** in the project that imports the real content from this repo.

Run this once in any repo — it is idempotent, so it doubles as the "is this wired up?" check:

```console
$ aic --project
created  /Users/you/.ai/projects/myrepo.md
created  /path/to/myrepo/CLAUDE.local.md
updated  /path/to/myrepo/.git/info/exclude
```

It does four things, skipping whatever is already in place:

1. creates `projects/<name>.md` here (seeded with a frontmatter header) if it doesn't exist
2. points the repo's `CLAUDE.local.md` at it via `@~/.ai/projects/<name>.md` — **appending** if the file already has other content
3. adds `CLAUDE.local.md` to `.git/info/exclude` — local-only, so the shared `.gitignore` is never touched
4. symlinks any **project assets** — `projects/<name>/commands/*.md` and `projects/<name>/skills/*` — into the repo's `.claude/commands/` / `.claude/skills/`, adding each path to `.git/info/exclude`

Project assets are the per-repo counterpart of the shared `commands/`/`skills/` folders: slash commands and skills that only make sense in one repo but must never be committed to it. The definition lives here (versioned, survives a machine rebuild); the repo only carries a git-excluded symlink, so colleagues see nothing — not even in `git status`. Symlinks land in the *current worktree's* `.claude/`, so rerun `aic --project` once per worktree.

`<name>` defaults to the repo name and is taken from `--git-common-dir`, so running it inside a **worktree** still resolves to the main repo (`feature-x/` → `myrepo`), reuses the same rules file, and drops a fresh stub in that worktree. Pass an explicit name to override: `aic --project ebox-app`.

Why the indirection instead of writing the rules straight into `CLAUDE.local.md`:

- the content is versioned here and survives a machine rebuild — `setup.sh` links `~/.ai`, so `~/.ai/projects/<project>.md` exists with no extra symlink
- sibling git worktrees (`../<repo>-worktrees/<branch>`) don't inherit the main repo's `CLAUDE.local.md`; copying a one-line stub into each is trivial, copying full rules is not

Use `~/.ai/projects/…`, **not** `~/.claude/projects/…` — the latter is Claude Code's own session storage.

## Settings

`claude-settings.json` is symlinked to `~/.claude/settings.json`, so the model, effort level, enabled plugins, extra marketplaces and theme all come back on a fresh machine. Claude Code writes that file **in place** rather than replacing it, so changes made through `/config` or `claude plugin enable|disable` land in this repo and show up as a normal diff — verified, not assumed.

`~/.claude/settings.local.json` is **not** linked. It is the per-machine override layer by design, and it is where anything host-specific belongs.

## Available assets

### commands

- **add-task** — creates `tasks/<slug>.md` with a standard planning template
- **todos** — lists all files in `tasks/` with status + one-line goal
- **git-state** — audits every repo (siblings + submodules) under a path for branch/dirtiness/open PRs; with `--reset`, stashes + returns each to its default branch
- **worktree** — spins up / tears down git worktrees at a predictable sibling path (`../<repo>-worktrees/<branch>`); lists them, and removes them only after a dirty/unpushed safety check (automates the worktree-discipline rule)
- **autopilot** — runs the task without stopping to ask decision questions: decides autonomously, logs every decision, and reports them all at the end; commit/push and destructive-action limits still apply; global: `setup.sh` links it into `~/.claude/commands/`
- **cleanup** — one small cleanup batch (max 5 findings): deterministic tools (tsc, lint, knip) find candidates, a separate agent tries to disprove each claim, then one subagent per confirmed finding fixes it in its own worktree and makes one local commit after a green gate; risky items (public API, migrations, permanent flags) go to a human; never pushes (explicit exception in commit-discipline)

### skills

- **alpine-js** — idiomatic Alpine.js for CDN-loaded, server-rendered HTML/JSX (no build step)
- **modern-javascript** — world-class modern JS/TS using the newest stable features (ES2020–ES2026): `?.`/`??`, `structuredClone`, `Object.groupBy`, immutable array methods, Iterator/Set helpers, `Promise.withResolvers`, Temporal, explicit resource management — in an ESM, const-first, async/await, typed-result style
- **typescript-types** — decision framework for shared vs local types, organization by domain
- **api-error-handling** — consistent error shape, OpenAPI-documented, specific status codes, disciplined `try/catch`, typed error classes
- **prompt-engineering** — write or revise an LLM agent/assistant system prompt: don't repeat the shared base, the `Role:`/`How you work:`/`Boundaries:` shape, and 12 distilled principles tuned for modern Claude models
- **self-review** — the review phase: run the gate via `verifier`, launch the reviewer agents that fit the diff in parallel, add an own pass against a priority lens, and merge everything into one list by severity (BLOCKER / IMPORTANT / MINOR) and fix size (S / M / L) + a reviewer guide; read-only; absorbed the former `self-review-discipline` and `pre-pr-checklist` rules; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **obsidian-daily-notes** — summarizes conversations, decisions, tasks and ideas into Obsidian daily notes on disk; previews before writing and proactively offers a write at the end of meaningful conversations
- **human-summary** — turns what we just worked on into a short summary that reads like a colleague typed it, not AI: default raw lowercase, no diacritics, no AI tells (no em dashes, essay transitions, rule-of-three); registers 1–3; manual/invoke-only
- **frontend-development** — framework-agnostic rules for reactive frontend work: generic UI library discipline (check → use/extend/create), presentational generic components, logic in feature components + hooks/composables, local state first, mandatory design tokens, typed API layer, schema-based forms, handled async states, naming + a11y baseline
- **frontend-stack** — the default frontend tech stack (the "what" to frontend-development's "how"): Vue 3 + Nuxt (Vite SPA for small tools), TypeScript, Tailwind + CVA, custom ui/ components with headless primitives when needed, Pinia + TanStack Query, thin fetch wrapper, VeeValidate + Zod, VueUse, vue-i18n, Vitest + Playwright, pnpm, ESLint + Prettier
- **backend-stack** — the default backend tech stack (the "what" to api-layer-discipline's "how"): Node.js + TypeScript, Hono + @hono/zod-openapi (REST + OpenAPI), PostgreSQL + Drizzle, custom JWT/session auth, Zod end to end, pino, Redis as cache, Railway/PaaS, pnpm, ESLint + Prettier
- **project-rules** — writes or extends a personal, non-team rule for the current repo in `~/.ai/projects/<name>.md`: routes team-vs-personal-vs-global before writing, wires the git-excluded `CLAUDE.local.md` stub via `aic --project`, and verifies every path it asserts (install with `--global` so it reaches from any repo)
- **i-have-adhd** — shapes output for an ADHD reader: lead with the next action, number multi-step work, end with one concrete next step, suppress tangents, restate state across turns, specific time estimates, make wins visible, no preamble/recap/closer; always-on via the `@` import at the end of `claude-global.md` ("stop adhd mode" turns it off for a session), or on-demand via `/i-have-adhd` in projects that install it; copied verbatim from [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd) (MIT)
- **esp-idf-cpp** — embedded C++17 for ESP-IDF firmware (ESP32 / RISC-V / FreeRTOS) built as a portable `core/` + host `sim/` + thin `esp/` layer: where a change goes (behaviour → core, I/O → esp), the allowed C++ subset (no heap / STL containers / exceptions in core), house idioms, FreeRTOS shapes (1-slot queue + worker, never block the poll task), `micro_test` tests with a fake port, the sim REPL, the new-module checklist (both CMake lists, test registration, sim command, CHANGELOG), the host gate incl. ASan/UBSan, and the pitfalls that pass review and fail on the bench
- **session-handoff** — `/session-handoff` before `/clear` or a context-limit stop: chat-only, fixed-structure summary of the session (where it started, decisions + what shipped, key files as absolute paths, running state incl. background shell IDs, verification commands, deferred + open questions, pick-up-here) that you paste into a fresh session instead of trusting auto-compact; global: `setup.sh` links it into `~/.claude/skills/`, and `claude-global.md` makes it the only handoff path; from Nate Herk's [Skool post](https://www.skool.com/ai-automation-society/new-video-how-to-never-hit-your-claude-session-limit-again)
- **dev-workflow** — the six phases of every development task (analysis → plan → implementation → review → re-review → PR/MR): task sizing, which agents the main session launches on its own in each phase, what each phase hands over, where it stops for the user; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **planning-discipline** — every feature plan leads with the goal, lists checkable acceptance criteria, recommends one session or subagents with a model per subtask, shows a file tree with line deltas, calls out type/scope changes, lists risks and follow-ups, and surfaces open questions before execution; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **orchestration-discipline** — delegate to subagents only past a clear threshold (four split criteria pass, bulk input, adversarial review); human-approved contracts on disk before parallel work; fixed brief template and return format; verify every phase (max two rounds), gate before review, BLOCKER-only review rounds (max two); model pinned per role; parallel agents never touch shared files or git; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **worktree-discipline** — when multiple agents share a repo, isolate each in a sibling git worktree (`../<repo>-worktrees/<branch>`); track it and auto-remove it (with a dirty/unpushed safety check) once the work is merged or done; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **api-layer-discipline** — thin routes, services own data access + business logic, factory DI, explicit types at boundaries; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **pr-description** — full PR/MR description template: result, acceptance criteria, code breakdown, screenshots, review focus, how to test, manual steps after merge; a project's own template wins; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **e2e-planning** — one document per UI feature with its sources (spec, ticket, Figma, code), screens, states, controls and every user path; plans only, never committed, content goes into the PR/MR description; global: `setup.sh` links it into `~/.claude/skills/`
- **pr-code-breakdown** — every PR/MR description gets a `## Code breakdown` section: lines and percentage of client code (source, migrations) versus developer code (tests, Storybook, mocks, tooling), counted by `scripts/pr-code-breakdown.sh <base>`, never estimated; a project's own breakdown script wins; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **pr-screenshots** — every visible change ships annotated before/after screenshots in its PR/MR: numbered marks on both images, a one-line legend, uploaded to the forge's own storage; uses `annotated-screenshots`; global: `setup.sh` links it into `~/.claude/skills/`, loaded on demand via the table in `claude-global.md`
- **annotated-screenshots** — review screenshots with a red arrow, outline and numbered badge on the exact element (selector → DOM box, so the arrow lands pixel-exact), or on an existing image (Figma export) by box; Playwright script in `scripts/annotate.mjs`, output to the gitignored `.review-shots/` which is never committed; preloaded into `design-reviewer`
- **copywriting** — marketing page copy (homepage, landing, pricing, feature): diagnoses the input first (blank, real voice, point edit), bans AI tells, every claim must be supportable; vendored from [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) (MIT, see `SOURCES.md`); global: `setup.sh` links it into `~/.claude/skills/`
- **copy-editing** — line-by-line polish of existing copy through seven sweeps plus an AI-tell check; a point edit touches only the named line; companion to `copywriting`, same source; global
- **doc-coauthoring** — three-stage workflow for specs, RFCs, proposals and decision docs: context gathering, section-by-section refinement, reader testing with a fresh subagent; vendored from [anthropics/skills](https://github.com/anthropics/skills) (no per-skill license upstream, see `SOURCES.md`); global
- **technical-writing** — layered standard for docs, READMEs, PR descriptions and commit messages: Diátaxis mode, Google developer style, STE sentence rules, Global English; manual only (`/technical-writing`, upstream sets `disable-model-invocation`); vendored from [backnotprop/pstack](https://github.com/backnotprop/pstack) (MIT); global
- **diataxis** — classify docs into tutorial / how-to / reference / explanation with the compass, split type-mixed pages, fill missing modes in small published steps; vendored from [pproenca/dot-skills](https://github.com/pproenca/dot-skills) (MIT), triage script and config removed (see `SOURCES.md`); global
- **ui-styling** — the "how" of styling against a design system (frontend-development says tokens are mandatory, this says which): token tiers (primitive → semantic → component) and where to find the project's, spacing + type scales, the interactive state matrix (hover / active / focus-visible / disabled / loading / selected / invalid) as definition of done, CVA-style `variant × size × tone` with defaults + compound variants, dark mode via switching tokens (never `dark:` per element), contrast pairs + never meaning by color alone, mobile-first + 44 px targets + overflow handling, motion tokens + `motion-reduce`, skeletons without layout shift; preloaded into `fe-implementer` and `design-reviewer`

### rules

- **code-hygiene** — explain before implement, prefer explicit, ask when unclear, no TODOs without context
- **testing-discipline** — every feature ships tests for its most important behaviour (main success path + the one or two failure cases that hurt most); further coverage is proposed, not written; match the project's test style, behaviour over implementation, no mocks where an integration test is honest
- **commit-discipline** — never commit or push without explicit approval; Conventional Commits with a fixed scope list (no `ai`), `!` for breaking changes, no body except a 1–3 line *why* when the diff, ticket and PR do not show it
- **branch-discipline** — at the start of new work, confirm the current branch matches the task and surface uncommitted changes
- **name-greeting** — open every answer by addressing the user by name in a meaningful way (placeholders for name/nicknames/tone); doubles as a canary — if the greeting disappears, the rule was dropped or overridden

### agents

- **code-reviewer** — reviews a diff/PR against project rules and conventions; returns a structured punch-list (read-only); global: `setup.sh` links it into `~/.claude/agents/`
- **architecture-reviewer** — reviews the structure of a diff/PR: layering, component and module granularity, duplicated sources of truth, placement, coupling; every finding names its cost and fix size (read-only, opus); global: `setup.sh` links it into `~/.claude/agents/`
- **design-reviewer** — reviews a diff/PR for design-system and styling problems against the project's own tokens and `ui/` library (raw values, missing interactive states, variant sprawl, a11y + contrast, responsive/overflow, dark mode, motion, layout shift); same punch-list format as code-reviewer, every finding names the token/state/variant to use instead; attaches annotated screenshots to `.review-shots/` when the task/MR gives a running page URL; triggers proactively after FE changes; preloads `frontend-development` + `ui-styling` + `annotated-screenshots` (read-only for code, opus); global: `setup.sh` links it into `~/.claude/agents/`
- **debugger** — investigates a reproducible bug (failing test, stack trace, wrong behavior) down to root cause, then proposes a small targeted fix + a test to lock it (read-mostly); global: `setup.sh` links it into `~/.claude/agents/`
- **security-reviewer** — reviews a diff/PR for exploitable vulnerabilities, ranked by severity with a concrete attack path + minimal fix (read-only); global: `setup.sh` links it into `~/.claude/agents/`
- **type-consolidator** — finds duplicate/near-duplicate TypeScript type definitions and proposes a consolidation plan (propose-first); has a diff-scoped, proposal-only review mode; global: `setup.sh` links it into `~/.claude/agents/`
- **fe-implementer** — builds one bounded piece of frontend work (component, composable, view, store slice) from a structured brief against a contract on disk; edits only the files the brief allows, checks the existing UI library before creating, runs the scoped gate, returns a short structured report; never touches shared files or git (opus); global: `setup.sh` links it into `~/.claude/agents/`
- **be-implementer** — builds one bounded piece of backend work (service, route module, schema, repository, job) from a structured brief against a contract on disk; stays in its layer (thin routes / fat services), edits only the files the brief allows, never touches the composition root, migrations it wasn't given, live DBs or git; returns a short structured report (opus); global: `setup.sh` links it into `~/.claude/agents/`
- **codebase-scout** — task-start input: lists what the task should reuse (generic components, validation/form/state/API patterns with a reference file each) and the shared candidates several parts will need; paths only, no prose (read-only, haiku); global: `setup.sh` links it into `~/.claude/agents/`
- **spec-analyst** — task-start input: extracts screens, components repeated across screens, every state (loading/error/empty/disabled/…) with the missing ones flagged, and spec-vs-Figma conflicts for the human before any code (read-only + Figma read tools, sonnet); global: `setup.sh` links it into `~/.claude/agents/`
- **e2e-planner** — writes the e2e plan of a UI feature (`docs/e2e/<feature>.md`) from spec, ticket, Figma and code; no test code; global: `setup.sh` links it into `~/.claude/agents/`
- **contract-architect** — after a split decision only: writes the minimal contract as code (types, Zod schemas, store/composable/service signatures, typechecking stubs) at the plan's `## Contract` paths, gets typecheck green and stops for human approval; nothing speculative, never touches git (opus); global: `setup.sh` links it into `~/.claude/agents/`
- **verifier** — runs the project gate (typecheck → lint → format check → tests, build on request; for CMake/C++ projects: build → ctest → sanitizer build, never `idf.py`), optionally scoped to a path list, and returns only the failures condensed to `file:line` + message; read-only, never fixes or touches git (haiku); global: `setup.sh` links it into `~/.claude/agents/`
- **esp-implementer** — builds one bounded piece of ESP-IDF firmware (core state machine, port, esp driver/worker task, cloud action handler, sim command) from a structured brief against a contract on disk; states the core/esp/sim placement, writes the core test with the core change, runs the host gate (+ sanitizer), never runs `idf.py flash`/`monitor`, never invents a hardware fact, never touches git; returns a short report with a `Bench` line listing what only hardware can prove (opus); global: `setup.sh` links it into `~/.claude/agents/`

### projects (personal, not installed by `aic`)

- **ebox-app** — efabrica/ebox-app: never hand-edit the `pnpm sync:ai`-generated `CLAUDE.md`/`.claude/skills`/`.claude/agents`, which paths stay private, GitLab MRs instead of GitHub PRs, `<TICKET-n>/<slug>` branch names suggested on every implemented feature, `[<KEY>] summary` commit messages instead of Conventional Commits, nested `.claude/worktrees/` created via `EnterWorktree` + `pnpm install` (generates the missing `CLAUDE.md`); ships four private commands (`projects/ebox-app/commands/`): `/ebox-help` lists every command, skill, agent, MCP and rule section live from disk, `/start-task` opens a task from its Jira link (ticket + comments via Atlassian MCP, worktree from `origin/master` opened in VS Code, code recon, proposal to confirm), `/sync` rebases onto the latest `master`/`R15` with reinstall + gate and asks before the force push, and `/review-task` reviews the branch against its Jira zadanie by composing the team `review-branch` skill
- **eclario** — eclario/eclario-harness: issues labelled `app` are written in Slovak (title + body), as short as possible without dropping implementation detail, and carry a copy-pasteable `## Kontext pre agenta` block that an agent starting cold in `eclario-app` can run on; issue #80 is the reference; issues dispatched "z porady" get a dated `meeting-YYYY-MM-DD` label plus a first-line origin note, retro-applied when said after the fact
- **eclario-mirror-esp32** — eclario/eclario-mirror-esp32 (loaded next to `eclario.md` via the same stub): every change summary ends with a ≤5-line `C++ notes` block explaining the constructs the diff introduces (minimal C++ on my side), the three host commands (core + core-san + sim) are the only verifiable gate on this Mac and `idf.py build` is always reported as *not run* with a `Bench:` line for `esp/` changes, and every core behaviour change ships a 3–6-line sim REPL scenario with expected output

## Using `aic`

The name stands for **AI copy** — it installs assets out of this library into a project (copied) or onto your machine user-wide (symlinked). Short to type, same shape as the other three-letter helpers in `.my_aliases` (`gbl`, `hlp`).

`setup.sh` symlinks this folder to `~/.ai`, so `aic` can find it from anywhere.

```sh
aic                              # list everything
aic alpine-js                    # copy into ./.claude/skills/alpine-js/
aic alpine-js ~/projects/foo     # copy into ~/projects/foo/.claude/skills/alpine-js/

# User scope: symlink into ~/.claude/ so it tracks this repo (--global is an alias).
aic code-reviewer --user         # symlink ~/.claude/agents/code-reviewer.md -> ~/.ai/agents/...
aic todos -u                     # symlink ~/.claude/commands/todos.md -> ~/.ai/commands/...

# Rules append to a CLAUDE.md by default (same dest semantics as other categories):
aic code-hygiene                 # append to ./CLAUDE.md (created if missing)
aic code-hygiene ~/projects/foo  # append to ~/projects/foo/CLAUDE.md
aic code-hygiene --user          # append to ~/.claude/CLAUDE.md
aic code-hygiene --append FILE   # append to an arbitrary file
aic code-hygiene --stdout        # print to terminal (for piping)
```

## Source projects

Each asset here came from one of these projects (for traceability — the originals were not modified):

- `jmpr` — nothing extracted (design-system too specific; kept in place)
- `zebr-app-cms` — `add-task`, `todos`, `alpine-js`, `typescript-types` (generalized from `create-type`), `pre-pr-checklist` (now part of the `self-review` skill)
- `eclario` — `code-hygiene` (from `thinking-reasoning.mdc` + conventions), `api-layer-discipline` (generalized from `smart-mirror-api-architecture.mdc`)
- `albert` — `self-review` skill (generalized from the `self-review` skill — project-specific spec/status files and persona/tool examples stripped)

## Adding a new asset

1. Drop the file under the right subfolder (e.g. `ai/commands/new-thing.md` or `ai/skills/new-thing/SKILL.md`).
2. Include frontmatter with a `description:` line — `aic` uses it for the listing.
3. Update the "Available assets" list above.
4. Commit and push; other machines get it on their next pull.
