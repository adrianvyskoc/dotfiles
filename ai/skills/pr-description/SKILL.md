---
name: pr-description
description: Use when opening or updating any PR/MR, or when the user asks for a PR/MR description. Gives the full description template — result, acceptance criteria, code breakdown, screenshots, risks, how to test, manual steps after merge — and the order to assemble it in.
user_invocable: true
---

# PR/MR description

- **A project's own template wins.** Look for `.github/pull_request_template.md`, `.gitlab/merge_request_templates/` and the project's rules first. If one exists, fill it in its own language and structure. Then add only what it lacks from the template below, unless the project rules forbid extra sections.
  - **Why:** colleagues review against their own template; a second structure in the same repo is noise.

- **Otherwise use this template.** Headings literally, in this order.

```markdown
## Result
<2–4 sentences: what the user or the system can do now that it could not before, and why. No file list.>

## Acceptance criteria
- [x] <criterion from the plan> — <how it was verified: test name, command, screen>
- [ ] <criterion not met or not verified> — <why>

## Code breakdown
<output of the pr-code-breakdown skill, including its markers>

## Screenshots
<visible change only — output of the pr-screenshots skill; otherwise leave the section out>

## Risks & review focus
- `<path>` — <the decision or risk the reviewer should look at first>

## How to test
1. <setup: branch, env, seed data>
2. <exact command, route or click>
3. <expected result>

## E2E plan
<only when `docs/e2e/<feature>.md` exists for this change — otherwise leave the section out>
<details><summary><N> paths: <N> core · <N> important · <N> edge</summary>

<the whole document>

</details>

## Manual steps after merge
- [ ] <migration, env var, feature flag, cache, dependent deploy, backfill — or "None">
```

## How to assemble it

1. **Read the whole diff** against the PR's base branch, not only the last commit.
2. **Take the criteria from the approved plan.** No plan → derive them from the ticket or the request and say so in one line. Tick a box only when it was actually verified.
3. **Load `pr-code-breakdown`** and run its script. Never estimate the numbers.
4. **Visible change → load `pr-screenshots`.** Screenshots missing → say it in the section, do not drop it.
5. **Risks** come from the plan's `Risks & gotchas` plus review findings the user decided not to fix.
6. **Manual steps** cover only what a person must do by hand, with the real command, variable or flag name. Write "None" explicitly when there is nothing.

## Rules

- **Short beats complete.** If the description takes longer to read than the diff, cut it. A small change may have one-line sections.
- **No process talk.** Do not list which agents reviewed it or how many rounds it took.
- **The E2E plan travels in the description only.** Never `git add` the file under `docs/e2e/`. Over the forge limit (GitHub: 65 536 characters) → keep `Feature`, `Paths` and `Questions` in the description and post the rest as a comment. A project template without this section still gets it.
- **On an update, rewrite the affected sections**, not append to them. Refresh `Code breakdown` and `Acceptance criteria` after new commits.
