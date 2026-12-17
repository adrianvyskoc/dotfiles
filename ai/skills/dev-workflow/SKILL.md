---
name: dev-workflow
description: Use at the start of every development task — feature, change, bugfix or refactor, before reading code or planning — and again at each phase change. Defines the six phases (analysis, plan, implementation, review, re-review, PR/MR), which subagents the main session launches in each one without being asked, what each phase must hand over, and where to stop for the user.
user_invocable: true
---

# Dev workflow

The main session drives the task through six phases and launches the agents itself. The user never has to name an agent. State the current phase in every hand-over ("Phase 3 of 6 done: …").

## Size the task first

| Size | Signal | What changes |
|---|---|---|
| **Small** | the files are already known, ≤ 2 of them, no new type, endpoint or component | no scouts, plan is a few lines in chat, review is `verifier` + `code-reviewer` (plus `security-reviewer` when the change touches auth, input or data access) |
| **Normal** | anything else | all phases below |

Say the size and the reason in one line. When unsure, it is Normal. A pure question, or a docs or copy edit, is not a development task: skip the workflow.

## Phases

### 1. Analysis

- **Launch in parallel, in one message:** `codebase-scout` (skip it only when the whole codebase is a handful of files you read yourself); `spec-analyst` when there is a spec, ticket or Figma link. For a bug, launch `debugger` instead of the scout.
- **Hand over:** what the problem is, the area it touches and where it ends, what to reuse (scout paths), every ambiguity found. Mark confirmed (`path:line`) versus inferred.
- Ambiguities become `Open questions` in the plan. Never resolve a spec conflict silently.

### 2. Plan

- **Load** `planning-discipline`. The plan needs `Acceptance criteria` and `Execution` — the second one recommends one session or subagents, with a model per subtask.
- **A new or changed user flow → load `e2e-planning`** and hand its document over with the plan. It plans only; e2e test code is written when the user asks for it. Small tasks skip it.
- **STOP:** wait for the user's approval. Put the branch question in the same message, so there is one stop, not two.

### 3. Implementation

- **Follow the approved `Execution` table.** One session → implement it yourself. Split → load `orchestration-discipline`, then `contract-architect` → **STOP** for contract approval → implementers in parallel → integrate the shared files yourself.
- **Pick the implementer by area:** `fe-implementer`, `be-implementer`, `esp-implementer`; `efabrica-be-dev` for backend work in eFabrica repos.
- **Name the skills in the brief.** Implementers preload stack skills only where the project has them installed. Otherwise list them under `Conventions` as `~/.ai/skills/<skill>/SKILL.md`.
- **Run `verifier`** after every parallel phase and once at the end.
- **Hand over** the implementation report below, then go straight on to review.

```markdown
## Implementation result
**Acceptance criteria:** ✅/❌ <criterion> — <how it was checked>
**Code split:** <summary line from the pr-code-breakdown script>; biggest files: <path +N/-N>
**Plan vs. actual:** <files or lines that differ from the plan, and why — or "as planned">
**Problems:** <what went wrong and how it was solved — or "none">
**Risks:** <what could still break, what was not verified — or "none">
```

The breakdown script compares commits, so before the first commit use `git diff --stat` plus the untracked files, and label the line "uncommitted". Never mark a criterion ✅ that nobody checked.

### 4. Review

- **Load** `self-review`. It runs the gate, picks the reviewers from the diff, launches them in parallel and merges the results into one list.
- **STOP:** hand over the list with a proposal of what to fix. The user adds their own review here.

### 5. Re-review

- Fix what the user approved → `verifier` → re-run **only the reviewers whose findings were fixed**, each with its previous findings.
- Hand over in the `After a re-review` shape of `self-review`: summary, acceptance-criteria table, `Where to look`.
- Only a `BLOCKER` starts another round; at most two fix rounds. What is still open after that goes to the user.

### 6. PR/MR

- **Load** `pr-description`, which pulls in `pr-code-breakdown` and, for a visible change, `pr-screenshots`.
- **STOP:** commit, push and opening the PR follow `commit-discipline`.

## Rules

- **A project's own flow wins.** If the project has its own command or rule for a phase (for example ebox-app's `/start-task` and `/review-task`), use it for that phase and keep the rest of this workflow.
- **Skipping a phase is said out loud.** One line with the reason. A silently skipped review is the failure this workflow exists to prevent.
- **An agent that is not available is not a blocker.** Do its job inline and say so.
- **Entering mid-way is normal.** "Review this branch" starts at phase 4; "open a PR" starts at phase 6. Do not redo earlier phases, but if no review ran, say so before opening the PR.
