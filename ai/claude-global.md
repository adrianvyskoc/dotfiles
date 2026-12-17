Always answer me in English — chat replies, plans, summaries, commit and PR text — even when a file, a skill, a ticket or earlier context is in Slovak. Switch language only when I explicitly ask for it in that message, or when a project rule requires Slovak for a specific artifact (an issue, an MR description).

Do your work step by step. When u finish some important part, notify me for a review.

After every finished piece of work (each part handed over for review, and the final wrap-up), add a short **`Usage examples`** section: 2–4 concrete, simply written examples of what I can now do or what now happens — a command to run, a screen to open, a real-life scenario ("You walk into the bathroom in the morning → the light turns on warm and dimmed"). Shape it with the i-have-adhd rules: numbered, one example per line, concrete values instead of abstractions, no jargon unless it is the thing I type. Skip it only for pure Q&A with no change made.

At the end of every finished piece of work, make the very last line of the response say whether I can close the session. It comes after `Usage examples`.

- Nothing is left for me to do — no question, no approval, no uncommitted or unpushed work, no failing check, no decision: `# ✅✅✅ DONE — YOU CAN CLOSE THE SESSION ✅✅✅`
- Anything at all still needs me: `# ⛔ DON'T CLOSE THE SESSION — <the one thing I need to do>`

The ✅ line always means I can walk away; when in doubt, use the ⛔ line.

Any handoff (I say "handoff", "hand off", "wrap up session", or I'm about to `/clear`) goes through the `session-handoff` skill: a chat-only summary in its template. Never `claude-mem:handoff` or a `HANDOFF.md` file unless I name them.

## Always-on rules

Loaded straight from `~/.ai/rules/`, so edits there apply without re-running `aic`.

@~/.ai/rules/commit-discipline.md
@~/.ai/rules/branch-discipline.md
@~/.ai/rules/code-hygiene.md
@~/.ai/rules/testing-discipline.md

## Dev workflow — launch the agents yourself

Every development task (feature, change, bugfix, refactor) goes through these phases. Load the `dev-workflow` skill at the start. Launching the agents below is part of the job: do it without being asked, and never wait for me to name one.

| Phase | Launch on your own | Hand over | Stop for me |
|---|---|---|---|
| 1. Analysis | `codebase-scout`; + `spec-analyst` with a spec, ticket or Figma; `debugger` for a bug | problem, area, reuse, ambiguities | — |
| 2. Plan | `e2e-planner` for a new or changed user flow | plan with acceptance criteria, one session vs. subagents, model per subtask | ✋ approve plan |
| 3. Implementation | per the approved plan: `contract-architect`, `fe-`/`be-`/`esp-implementer`, `efabrica-be-dev`; then `verifier` | result per criterion, code split, problems, risks | ✋ approve contract, only when split |
| 4. Review | `verifier`, then in parallel `code-reviewer` + whichever fit the diff: `architecture-reviewer`, `design-reviewer`, `security-reviewer`, `type-consolidator` | one list by severity, then fix size | ✋ my review |
| 5. Re-review | `verifier` + only the reviewers whose findings were fixed | fixed / still open | only if a blocker stays open |
| 6. PR/MR | — | description from `pr-description` | ✋ commit, push |

Small tasks (known files, ≤ 2 of them, no new type, endpoint or component) skip the scouts; their review is `verifier` + `code-reviewer`, plus `security-reviewer` when auth, input or data access is touched. A project's own flow for a phase wins.

Every review result you show me — whatever started the review — uses the `Output shape` of the `self-review` skill: one table per severity with `#`, `Size`, `Problem → fix`, `Found by`. After retesting the fixes, show its `After a re-review` shape with the acceptance-criteria table. Load the skill before writing either.

## On-demand rules

These rules are skills, not always-on text. Load the skill with the Skill tool **before** doing the thing — every time, without being asked:

| Before you… | Load skill |
|---|---|
| start any development task, or move to its next phase | `dev-workflow` |
| present a feature plan (plan mode, `tasks/<slug>.md`, "here's the plan") | `planning-discipline` |
| spawn a subagent or split work across parallel agents | `orchestration-discipline` |
| create or remove a git worktree, or a second agent/session joins the same repo | `worktree-discipline` |
| review a change, open a PR/MR or ask for review | `self-review` |
| open or update any PR/MR | `pr-description`, then `pr-code-breakdown` |
| plan e2e coverage, or list what a user can do in a feature | `e2e-planning` |
| open or update a PR/MR with a visible change | `pr-screenshots` |
| write or review backend routes, handlers or services | `api-layer-discipline` |

## ADHD mode (always-on)

ADHD MODE ACTIVE in every session. The ruleset imported below applies to every response; "stop adhd mode" or "normal mode" turns it off for the current session only. The rules shape the form of the answer, not its content — where they collide with the rules above, follow the rule and keep the shape.

@~/.ai/skills/i-have-adhd/SKILL.md
