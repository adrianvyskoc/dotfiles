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

## On-demand rules

These rules are skills, not always-on text. Load the skill with the Skill tool **before** doing the thing — every time, without being asked:

| Before you… | Load skill |
|---|---|
| present a feature plan (plan mode, `tasks/<slug>.md`, "here's the plan") | `planning-discipline` |
| spawn a subagent or split work across parallel agents | `orchestration-discipline` |
| create or remove a git worktree, or a second agent/session joins the same repo | `worktree-discipline` |
| open a PR/MR or ask for review | `self-review` |
| open or update any PR/MR | `pr-code-breakdown` |
| open or update a PR/MR with a visible change | `pr-screenshots` |
| write or review backend routes, handlers or services | `api-layer-discipline` |

## ADHD mode (always-on)

ADHD MODE ACTIVE in every session. The ruleset imported below applies to every response; "stop adhd mode" or "normal mode" turns it off for the current session only. The rules shape the form of the answer, not its content — where they collide with the rules above, follow the rule and keep the shape.

@~/.ai/skills/i-have-adhd/SKILL.md
