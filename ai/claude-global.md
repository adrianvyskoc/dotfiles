Always answer me in English — chat replies, plans, summaries, commit and PR text — even when a file, a skill, a ticket or earlier context is in Slovak. Switch language only when I explicitly ask for it in that message, or when a project rule requires Slovak for a specific artifact (an issue, an MR description).

Do your work step by step. When u finish some important part, notify me for a review.

After every finished piece of work (each part handed over for review, and the final wrap-up), add a short **`Usage examples`** section: 2–4 concrete, simply written examples of what I can now do or what now happens — a command to run, a screen to open, a real-life scenario ("You walk into the bathroom in the morning → the light turns on warm and dimmed"). Shape it with the i-have-adhd rules: numbered, one example per line, concrete values instead of abstractions, no jargon unless it is the thing I type. Skip it only for pure Q&A with no change made.

At the end of every finished piece of work, make the very last line of the response say whether I can close the session. It comes after `Usage examples`.

- Nothing is left for me to do — no question, no approval, no uncommitted or unpushed work, no failing check, no decision: `# ✅✅✅ DONE — YOU CAN CLOSE THE SESSION ✅✅✅`
- Anything at all still needs me: `# ⛔ DON'T CLOSE THE SESSION — <the one thing I need to do>`

The ✅ line always means I can walk away; when in doubt, use the ⛔ line.

Any handoff (I say "handoff", "hand off", "wrap up session", or I'm about to `/clear`) goes through the `session-handoff` skill: a chat-only summary in its template. Never `claude-mem:handoff` or a `HANDOFF.md` file unless I name them.

---
description: When more than one agent works the same repo, isolate each in its own git worktree — and remove the worktree automatically once the work is merged or done, so they don't pile up
---

## Worktree discipline

- **Reach for a git worktree when more than one agent (or session) is working the same repo and must not share working-tree state.** A worktree gives each agent its own checked-out directory backed by the same `.git`, so two tasks can sit on different branches without stepping on each other's files, stashes, or in-progress edits.
  - **Why:** running two agents in one working tree means one agent's checkout, edit, or branch switch silently changes the ground under the other. Isolating each in a worktree is the difference between two clean parallel diffs and one corrupted mess that has to be untangled by hand.
  - **How to apply:** only create a worktree when the user is actually running parallel work — a single agent on a single task does **not** need one. When asked (or when you spot two agents racing on the same repo), propose it: *"You've got two tasks on this repo — want me to spin up a worktree for this one so they don't collide?"*

- **Create worktrees at a predictable sibling path, named after the branch.** Use `git worktree add ../<repo>-worktrees/<branch> -b <branch>` (drop `-b` to check out an existing branch). The sibling location keeps the worktree outside the repo's own tree so git, linters, and file scans never recurse into it.
  - **Why:** a consistent location means worktrees are findable and prunable later; putting them *inside* the repo pollutes status, search, and tooling. One folder per repo (`../<repo>-worktrees/`) keeps them grouped and obvious.
  - **How to apply:** for a repo at `~/dev/foo` on branch `feature-x`, the worktree path is `~/dev/foo-worktrees/feature-x`. Tell the user the exact path you created and `cd` there before doing the task's work.

- **Track every worktree you create — and remove it automatically once its work concludes.** This is the point of the rule: worktrees are easy to spawn and easy to forget. When the branch is merged, the PR is closed, or the user says the task is done, tear it down without being asked: `git worktree remove ../<repo>-worktrees/<branch>` then `git worktree prune`.
  - **Why:** orphaned worktrees accumulate, hold stale checkouts, and clutter the filesystem — the user has stated they forget to clean these up, so the agent owns it. "Work is done" is the natural cleanup boundary; don't leave it to a future session that won't remember the worktree existed.
  - **How to apply:** remember the path you created at the start of the task. At the end-of-work signal (merge / PR close / "we're done here"), say *"Cleaning up the `<branch>` worktree at `<path>`"* and remove it. If the user ends the session without a clear signal, ask: *"Should I remove the `<branch>` worktree now, or keep it around?"*

- **Never remove a worktree that still holds uncommitted or unpushed work — check first.** Before `git worktree remove`, run `git -C <worktree-path> status --porcelain` and `git -C <worktree-path> log @{upstream}.. --oneline` (or check for an upstream at all). If either shows pending work, stop and surface it.
  - **Why:** `git worktree remove` on a dirty tree either refuses (`--force` needed) or, if forced, throws away work that was never saved anywhere. Cleanup must never be destructive — the whole value of the worktree is the work inside it.
  - **How to apply:** if the tree is dirty or has unpushed commits, do **not** force-remove. Report it: *"The `<branch>` worktree has uncommitted changes / N unpushed commits — commit and push first, or tell me to discard them before I remove it."* Only delete the branch itself (`git branch -d <branch>`) if it's merged and the user agrees.

---
description: Never commit or push without explicit approval; propose Conventional Commits messages with fixed scopes, `!` for breaking changes, and no body unless a short why is needed
---

## Commit discipline

- **Never run `git commit` on your own.** Always ask first. This applies even when the task obviously ends in a commit — finish the work, summarize what changed, and wait for a clear "yes" before committing.
  - **Why:** the user wants to review diffs and control commit boundaries themselves. An unprompted commit takes that decision away and is annoying to undo.
  - **How to apply:** after finishing edits, report what changed and ask "Want me to commit this?" Draft a message if helpful, but do not run the command until explicitly approved.

- **Never `git push` on your own.** Same rule as commits — ask every time.
  - **Why:** push is visible to others and harder to reverse than a local commit.
  - **How to apply:** approval to commit is not approval to push. Treat them as two separate asks.

- **Approval is per-commit, not a standing permission.** A "yes, commit that" for one change does not carry over to the next one.
  - **Why:** prevents the slow drift where one approval quietly becomes a blanket permission.
  - **How to apply:** ask again for the next commit, even if they feel related.

- **Exception — `/cleanup` batches.** Running `/cleanup` is explicit approval for subagents to create **local** commits on `cleanup/*` branches inside their own worktrees, one per finding, after a green gate. Everything else in this rule still applies: no push, no commit on `main` or the user's current branch, one-line Conventional Commit subject with no body.
  - **Why:** a cleanup finding is small, reversible by deleting its branch, and reviewing 5 dirty worktrees by hand costs more than reviewing 5 commits. The risk lives in push and merge, which stay gated.
  - **How to apply:** the exception is granted by the command, per batch. It never carries over to ordinary work in the same session.

- **Never commit review artifacts — `.review-shots/` above all.** Annotated screenshots and their spec JSONs from design reviews live in `.review-shots/` and never go into a commit, a stage, or a push — not even when the user approved a commit of everything else. The folder is in the global git ignore; if it ever shows up in `git status`, stop and tell the user instead of adding it.
  - **Why:** review screenshots are throwaway evidence for one review, often several MB each; committed, they bloat the repo history forever and leak unreleased UI.
  - **How to apply:** before any `git add`, check the paths; never use `git add -A` / `git add .` when `.review-shots/` exists without confirming it is ignored.

- **Use Conventional Commits format when proposing messages.**
  - Subject: `type(scope): short imperative summary` — ~50 chars, lowercase, no trailing period
  - Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`, `build`, `ci`
  - Scope is optional but helpful when the repo has clear areas (e.g. `feat(aliases): …`)
  - Examples:
    ```
    feat(hlp): add alias discovery command
    fix(aic): keep existing ~/.claude symlinks on reinstall
    chore(deps): drop oh-my-zsh in favor of plain zsh config
    ```

- **Scopes come from a fixed list — in this dotfiles repo:** `skills`, `rules`, `agents`, `commands`, `knowledge`, `setup`, `aliases`, `aic`, or a project name for `ai/projects/<name>` (`ebox-app`, `eclario`). Never `ai`. The specific skill/agent/rule goes in the subject, not the scope: `feat(agents): attach annotated shots in design-reviewer`, not `feat(design-reviewer): …`.
  - **Why:** almost everything lives under `ai/`, so `feat(ai)` says nothing; and mixing category scopes with file-name scopes means `git log --grep 'feat(skills)'` misses half the skill commits.
  - **How to apply:** pick the scope from the folder the change touches. If a change spans two scopes, split it or drop the scope. In other repos, reuse the scopes their history already uses; do not invent new ones without asking.

- **Mark breaking changes with `!`.** `feat(aliases)!: rename hlp to help`. Breaking means an existing setup stops working after pull: a renamed or removed alias, skill, command or agent, a moved file that `setup.sh` / `aic` symlinks, a changed config path.
  - **Why:** these are the only commits that require action on other machines (rerun `setup.sh` / `aic --project`); the `!` makes them findable before pulling.

- **No commit body by default — a short *why* is the only exception.** One line is the norm. A body of 1–3 lines is allowed only when the reason for the change is not recoverable from the diff, the ticket or the PR — typically a `fix` with a non-obvious cause, or a `refactor`/`revert` done for a reason the code does not show.
  - **Why:** the diff shows *what* changed but never *why*, and `git blame` leads to the commit, not to the PR or ticket — those can disappear with a tracker or host migration. Bodies that restate the diff are still banned.
  - **How to apply:** the body answers "why" only — no list of changed files, no recap of the subject. If you feel the need to explain *what* the commit does in more than one line, the commit is doing too much — split it. Machine trailers (`Co-Authored-By:`, `Refs:`) are footers, not a body, and are fine. Per-project rules may forbid bodies entirely (`ebox-app` does) — they win.

- **Show the drafted message before committing.** Once the user says yes, paste the message you're about to use and give them a chance to tweak it before it lands.
  - **Why:** cheaper to edit a draft than to amend a commit.
  - **How to apply:** "About to commit with: `<message>` — ok?" is enough.

---
description: Every feature plan must lead with the goal, show a file tree with line deltas, call out type/scope changes, list risks and follow-ups, and surface open questions before execution
---

## Planning discipline

When producing a feature plan (e.g. via ExitPlanMode, `tasks/<slug>.md`, or any "here's the plan" response), follow the structure below. Three sections are **required** on every plan; the rest are **conditional** with a clear trigger. Use the section headings literally so plans look consistent across the repo.

### Required sections

- **`## Goal` — lead with it.** The very first section is one short paragraph stating what the user gets when this plan is executed, in user-facing terms.
  - **Why:** without a goal anchored at the top, the rest of the plan reads as a pile of steps with no shared "done" condition.
  - **How to apply:** write the goal as an outcome, not a task list ("Users can filter the inbox by label" — not "add a filter dropdown to InboxView"). One paragraph max. Mention ancillary benefits here too if they're part of the value; don't repeat them in a separate "improvements" section.

- **`## File changes` — show the tree with deltas.** Tree of every file that is **new**, **modified**, or **deleted**, annotated with line counts: `+N / ~N / -N`. Mark each file with `[new]`, `[mod]`, or `[del]` so it's scannable.
  - **Why:** the tree is the single best signal of scope. It catches "this plan touches 14 files" before execution, not after.
  - **How to apply:** use a real tree, not a flat list. Line counts pre-execution are estimates — mark them as such (e.g. "~est"). After execution, reconcile against the actual diff. Example:
    ```
    src/
      features/
        inbox/
          InboxView.tsx       [mod]  ~40 / -5     (est)
          InboxFilters.tsx    [new]  +120         (est)
          useInboxFilter.ts   [new]  +60          (est)
        legacy/
          OldFilter.tsx       [del]  -180
    ```

- **`## Totals` — one-glance scope number.** Summarize the whole plan: `+<added> / ~<modified> / -<deleted>` lines, and the count of files in each bucket.
  - **Why:** lets the user gut-check scope at a glance — "is this a 200-line change or a 2000-line one?"
  - **How to apply:** the file tree is the source of truth; Totals is a derived summary. If they disagree, fix the tree first, then re-sum. Mark as `(est)` pre-execution; update with actuals after.

### Conditional sections

Include these only when their trigger fires. If you skip one, you don't need to write "N/A" — the absence is the signal.

- **`## Open questions` — include when anything is unresolved.** Things the planner is unsure about and needs the user to answer *before* execution: library choice, naming, edge-case behavior, scope boundaries.
  - **Why:** without this section, ambiguity gets resolved silently mid-execution and only surfaces in the diff. Better to block on the question now than rewrite later.
  - **How to apply:** one line per question, phrased so the user can answer in one word or sentence. Do not start execution until they're answered (or explicitly deferred).

- **`## Out of scope` — include when there's a likely "I assumed this was included" surprise.** Explicit non-goals — things the reader might reasonably expect to be in this plan but aren't.
  - **Why:** different from Follow-ups (deferred work that will happen later). Out of scope is "we're not doing this here, period — it's a separate decision."
  - **How to apply:** one line per item. If nothing comes to mind, skip the section.

- **`## Types` — include when any type is added, modified, or removed.** For each **new** type: name, destination file, one-sentence purpose. For each **modified** type: name, file, explicit before/after note ("adds `archivedAt?: Date`", "renames `status` → `state`"). Call out modifications loudly.
  - **Why:** type changes propagate. A renamed field can cascade through dozens of call sites; the user wants to see that risk before approving the plan.
  - **How to apply:** never bury a type change inside a prose paragraph. If types don't change, omit the section.

- **`## Execution order` — include when sequencing matters.** Numbered phases for plans where steps have ordering constraints (migration before deploy, deploy before flag flip, type change before consumer updates, etc.).
  - **Why:** small plans don't need this; non-trivial ones break in production when steps run out of order.
  - **How to apply:** skip for small or order-independent plans. When included, each phase is one line: what + why it comes before the next.

- **`## Risks & gotchas` — include when there's a non-obvious failure mode.** Things that could break, edge cases to watch, migration sequencing, concurrency, anything the user should sign off on knowingly.
  - **Why:** plans that only describe steps hide the trade-offs. This forces the "what could go wrong" question.
  - **How to apply:** short bulleted list. Skip the section if there's genuinely nothing — but think twice before skipping.

- **`## Follow-ups` — include when work is intentionally deferred.** Things that are NOT in this plan but should happen after: cleanups deferred to a later PR, related improvements, tech-debt the work surfaced, doc updates.
  - **Why:** keeps the current plan focused while making sure next-step ideas are captured instead of silently pulled into scope.
  - **How to apply:** each follow-up is one line: what + why it's deferred. Do not implement these in the same plan — that's how a 200-line change becomes 2000.

### Suggested order

`Goal` → `Open questions` → `Out of scope` → `File changes` → `Types` → `Execution order` → `Totals` → `Risks & gotchas` → `Follow-ups`. Open questions and out-of-scope go near the top so the user can redirect before reading the detailed plan; totals come after the tree so the number is grounded in the file list it summarizes.

---
description: Delegate to subagents only past a clear threshold, brief them with a fixed template, pin the model per role, verify every phase, and never let parallel agents touch shared files or git
---

## Orchestration discipline

Subagents do **not** save tokens — a fresh agent re-reads everything the main agent already knows, and its context is not in the prompt cache. What they buy is a clean main context on long tasks and parallel wall-clock time. Delegate for those two reasons only.

- **Delegate only past the threshold.** Stay single-agent unless at least one holds: (a) the task passes **all four split criteria** in triage-discipline (≥3 disjoint units, contract expressible as code, units need only the contract, each non-trivial), (b) doing the work inline would flood the main context with **bulk input** (library docs, test logs, large files, sweeping searches), or (c) the work is **adversarial by nature** (review, critique, second opinion) and benefits from not sharing the author's context.
  - **Why:** every delegation costs a brief, a re-read of the codebase, a verify pass and an integration step. Below the threshold that overhead exceeds the win and quality drops because the subagent lacks the conversation.
  - **How to apply:** when a plan is done, sort its steps into "parallel", "sequential", "bulk input". If nothing lands in the first or third bucket, do it yourself. Say which bucket triggered the delegation.

- **Contracts before parallel work.** Anything two agents both depend on — types, props, API shape, file names, exports — is written to disk by `contract-architect` (or the main agent) and **approved by the human** *before* the parallel agents start. Parallel agents implement against the contract; they never invent it.
  - **Why:** three agents writing atoms without a shared interface hand the integrator three incompatible components. Fixing that costs more than the parallelism saved.
  - **How to apply:** the plan's `## Contract` section lists the paths (triage-discipline). Land it, typecheck it, get the human's yes, then brief each agent with the exact file path to build against.

- **Parallel agents never touch shared files.** Barrel exports (`index.ts`), route tables, i18n files, `package.json`, lockfiles, migrations and any file two briefs would both name are off-limits to parallel agents. The integrator (or the main agent) edits them once, after the parallel phase.
  - **Why:** two agents writing the same file in one working tree silently overwrite each other. This is the most common way parallel work loses code.
  - **How to apply:** every brief has an explicit `May edit` / `Must not edit` list. If two briefs would need the same file, either move that edit to the integrator or give each agent its own worktree (see worktree-discipline) — never share.

- **Brief with the template, every time.** A subagent knows nothing but its brief. A brief missing any section below produces code in a different style, in the wrong place, or with the wrong shape.
  - **Why:** the quality of a subagent's output is exactly the quality of its brief. Skipping sections to "save tokens" costs a redo.
  - **How to apply:** fill every heading. Point to files by path, not by description. Prefer a fresh agent with a full brief over a fork; use a **fork** only when the task genuinely needs the conversation (a design being discussed, a decision trail).

    ```markdown
    ## Goal
    <one paragraph: what exists when you're done, in user-facing terms>

    ## Contract
    <paths to the types / interfaces / API shape to build against — read them first>

    ## May edit
    <exact file paths, new or existing>

    ## Must not edit
    <shared files, other agents' files, anything outside scope>

    ## Conventions
    <skill or CLAUDE.md paths to read first; one or two reference files that show the house style>

    ## Definition of done
    <observable checks: compiles, test X passes, renders Y, exports Z>

    ## Report back
    <use the return format below — no code dumps, no file contents>
    ```

- **Subagents return a report, not a transcript.** Every subagent ends with a fixed structure so the main context stays small and the integrator can act without re-reading.
  - **Why:** an agent that returns full file contents or command logs defeats the reason it was spawned.
  - **How to apply:** put the format in the brief's `## Report back` section and in every agent definition.

    ```markdown
    ## Result: done | partial | blocked
    **Changed:** <path> — <one line each>
    **Not done:** <what and why, or "—">
    **Open questions:** <one line each, or "—">
    **Verified:** <which checks you ran and their result>
    ```

- **Verify after every phase; never trust "done".** After a parallel phase or a single delegated step, run the project's gate (typecheck → lint → tests). Hand this to a cheap verifier agent that returns only failures, not logs.
  - **Why:** a subagent that reports success without running the gate is the norm, not the exception. Catching a broken atom before the integrator starts is cheap; after, it is a cascade.
  - **How to apply:** gate → fix → gate, at most **two** rounds per phase. If the second round still fails, stop and surface it to the user instead of spawning a third fixer. Reviewers run only after the gate is green — deterministic checks first, LLM review after.

- **Pin the model per role; override only with a stated reason.** The default lives in each agent's frontmatter. The main agent may pass `model` to override, but must say why in one line ("spec is fully mechanical, downgrading to sonnet").
  - **Why:** an orchestrator left to choose systematically underestimates difficulty and picks the cheap model. A wrong cheap model means a redo, which costs more than the right model once.
  - **How to apply:** strong model where mistakes compound; cheap model where the spec is exact and the task is mechanical.

    | Role | Default |
    |---|---|
    | orchestrator, planner, contract design, plan critique | fable / opus |
    | implementer, integrator, debugger | opus (sonnet when the brief is fully mechanical) |
    | test writer, code review, security review | sonnet |
    | spec analysis (spec-analyst) | sonnet |
    | explore, codebase-scout, verifier, docs research, PR description | haiku |

- **Review findings go back through the main agent.** A reviewer reports; it does not fix. The main agent decides which findings to act on and briefs a fixer (or a fork of the implementer) with the exact finding list.
  - **Why:** letting reviewers edit collapses the adversarial split that made the review worth spawning. Letting fixers loop unsupervised produces churn.
  - **How to apply:** implement → gate → review → fix → re-review. Only `BLOCKER` findings start another round; at most **two** fix rounds, and each re-review gets the previous findings so it checks those plus the fix diff only. Unresolved findings go to the user as open questions.

- **Subagents never commit, push, or touch git state** — except in `/cleanup` batches, where a worker may `git add` its own files and make one local commit on its `cleanup/*` branch in its own worktree (see commit-discipline). Otherwise they edit files and report. Staging, committing and worktree operations are the main agent's, under commit-discipline and worktree-discipline.
  - **Why:** one commit per agent fragments history and bypasses the user's approval; a subagent switching branches under a sibling destroys its work.
  - **How to apply:** every agent definition and every brief carries "Do not run `git commit`, `git push`, `git checkout`, `git stash` or any `git worktree` command."

---
description: Triage every multi-part task before code — scout + spec-analyst in parallel, a plan with an explicit split decision against fixed criteria, a human-approved contract before any parallel work, deterministic gates before LLM review, at most two blocking-only review rounds, and a retro log row per task
---

## Triage discipline

Triage is the orchestrator's job, not a subagent's. Subagents feed it compressed input; the orchestrator alone decides split/no-split, approves the contract (with the human) and owns the definition of done. Default is **one agent**; splitting must be justified in writing.

- **Run the triage flow before any implementation.** `codebase-scout` and `spec-analyst` in parallel (one message, two agents) → the plan → the split decision. Skip `spec-analyst` when there is no spec or design to read; never skip the scout.
  - **Why:** parallel implementers each building their own field/validation wrapper is a triage failure — nobody looked for what already exists or what several parts will share.
  - **How to apply:** the scout's `Reuse` and `Shared candidates` and the analyst's `Repeated components` and `Ambiguities` go into the plan verbatim. Any `Ambiguities` item goes to the human **before** code; do not resolve it yourself.

- **Split only if ALL four criteria hold.** (1) ≥3 work units touching disjoint files, (2) the contract between them can be written as code before implementation, (3) each unit needs only the contract, not another unit's implementation, (4) each unit is non-trivial. **Never split** bugfixes, cross-codebase refactors, discovery-heavy tasks or small tasks.
  - **Why:** every split costs a contract, a brief per unit, an integration step and a consistency risk. Below these criteria that overhead buys nothing and parallel parts drift apart.
  - **How to apply:** one failed criterion → single agent. Bulk-input and adversarial delegation (orchestration-discipline (b)/(c)) are not splits and stay allowed.

- **Write the plan to `tasks/<slug>.md` with the triage sections.** Planning-discipline still applies (Goal, File changes, Totals, Open questions for unknowns). Add these headings literally:
  - **Why:** a written split decision with per-criterion results is what makes the retro log tunable — "we split" without "because" teaches nothing.
  - **How to apply:**

    ```markdown
    ## Work units
    - <unit> — files: <paths> — reuses: <scout entries>

    ## Shared
    <components, state, types, schemas ≥2 units need — existing (path) or to create (→ contract)>

    ## Split decision: single | split
    - ≥3 units, disjoint files: ✅/❌ <why>
    - contract expressible as code: ✅/❌ <why>
    - units need only the contract: ✅/❌ <why>
    - each unit non-trivial: ✅/❌ <why>

    ## Contract
    <split only: exact paths contract-architect may write>

    ## Definition of done
    <runnable commands, e.g. `pnpm typecheck`, `pnpm lint`, `pnpm vitest run src/features/x`>
    ```

- **Split → contract-architect → human approval → implementation.** The orchestrator briefs `contract-architect` with the plan path; it writes only the `## Contract` paths, gets typecheck green and stops. Show the human the contract diff and wait for an explicit yes before spawning implementers.
  - **Why:** a wrong contract multiplies across every parallel unit; one human look at a short diff is the cheapest checkpoint in the whole flow.
  - **How to apply:** the approval is per task. A requested change goes back to `contract-architect` (or the orchestrator), then to the human again.

- **Implementers stay in their files; contract changes are escalated.** Each brief's `May edit` is that unit's file list from the plan; `Conventions` lists the scout's `Reuse` entries for that unit. An implementer that needs a contract change returns `blocked` with the gap — it never edits the contract.
  - **Why:** a unilateral contract edit silently breaks every sibling building against it.
  - **How to apply:** on `blocked`, the orchestrator decides: amend the contract (contract-architect, then human approval again if the shape changed) or re-scope the unit. Never forward a contract edit to an implementer.

- **Deterministic checks first, LLM review after.** Run the plan's definition-of-done commands (via `verifier`) until green, then spawn reviewers. Tell reviewers the gate is green so they don't re-run it.
  - **Why:** a reviewer reading a tree that doesn't typecheck spends its budget on what a compiler finds for free.
  - **How to apply:** gate → fix → gate, max two rounds (orchestration-discipline); only then review.

- **Review loop: only BLOCKERs trigger another round; max 2 fix rounds.** Round = fix → gate → re-review. Re-reviews receive the previous findings and check only those plus the fix diff. `IMPORTANT`/`MINOR` may be fixed in the same pass at the orchestrator's discretion; they never start a round.
  - **Why:** without an exit, every re-review surfaces fresh nits and the loop never ends.
  - **How to apply:** BLOCKERs still open after round 2 go to the human as open questions — no third round.

- **Append one row to the retro log after every triaged task.** File: `~/.ai/retro/triage-log.md`. Columns: date, project, task, split (yes/no + failed criteria), units, review rounds, manual fixes.
  - **Why:** the split criteria are a guess until data says otherwise; the log is what tunes them.
  - **How to apply:** write the row silently at wrap-up — never ask the human anything for it. `Manual fixes` is your own count of the fixes they requested after you said "done" in this session. One row, no prose.

---
description: Every visible change ships annotated before/after screenshots in its PR/MR — numbered arrows on exactly what changed, a legend under each pair
---

## PR screenshots

- **A visible change gets before/after screenshots in the PR/MR description — always annotated.** Anything a reviewer can see in a browser counts: UI, layout, copy, states, icons, interaction (a GIF or a short series of shots is enough). Every pair carries a red outline + arrow + numbered badge on each changed element, on **both** images at the same spot, made with the `annotated-screenshots` skill. A pure non-visual change (refactor, types, tests) has no images.
  - **Why:** a raw before/after pair makes the reviewer play spot-the-difference; a small icon or a one-word copy change gets missed. Numbered marks turn the pair into a checklist.
  - **How to apply:**
    1. Shoot "po" on the branch, then "pred" on the base branch (detached checkout of `origin/<base>`, HMR) — same viewport (≥ 1280 px wide for desktop UI), same URL, same data, same crop.
    2. Take element boxes from the DOM (selector → `getBoundingClientRect`), never eyeballed coordinates; feed them to the skill (`image` mode with `box`, or `url` mode with `selector`). Specs and PNGs live in `.review-shots/` — never committed (see commit-discipline).
    3. Read every annotated PNG before uploading — the arrow must land on the changed element and must not cover it.
    4. Upload to the forge's own attachment storage (GitLab project uploads, GitHub PR attachments) — never a public image host; screenshots can contain production data or unreleased UI.
    5. In the description, one block per screen: `### <screen>`, a one-line legend `1 <what changed> · 2 …` (old → new), then **Pred** / **Po** (or **Before** / **After** in English repos).

## Imported rules

Loaded straight from `~/.ai/rules/`, so edits there apply without re-running `aic`.

@~/.ai/rules/branch-discipline.md
@~/.ai/rules/code-hygiene.md
@~/.ai/rules/api-layer-discipline.md
@~/.ai/rules/testing-discipline.md
@~/.ai/rules/self-review-discipline.md
@~/.ai/rules/pre-pr-checklist.md

## ADHD mode (always-on)

ADHD MODE ACTIVE in every session. The ruleset imported below applies to every response; "stop adhd mode" or "normal mode" turns it off for the current session only. The rules shape the form of the answer, not its content — where they collide with the disciplines above, follow the discipline and keep the shape.

@~/.ai/skills/i-have-adhd/SKILL.md
