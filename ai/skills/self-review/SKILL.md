---
name: self-review
description: Review the current change — run the gate, launch the reviewer agents that fit the diff in parallel, and merge everything into one list ordered by severity and fix size, plus a short reviewer guide. Run on your own work after implementation and before opening a PR, or whenever a review is asked for. Catches duplication, over-specific code, and decision logic that will sprawl, not just typos.
user_invocable: true
---

# Self-review

A recipe for reviewing a change **as a demanding senior reviewer would** — the kind
of review that catches duplication, over-specific code, and decision logic that will
sprawl, not just typos. It produces two things: one merged list of **findings** and a
short **reviewer guide** the human can follow.

Run it on your **own** full diff before every PR or review request, and any time
someone asks for a review. It is read-only — it proposes, it does not edit or commit.

## 1. Get the change

```bash
git fetch origin --quiet
git diff origin/main...HEAD        # whole branch vs the base (use the PR base if not main)
git diff                           # plus uncommitted work, if reviewing pre-commit
git diff --stat origin/main...HEAD # scope at a glance
git status --short                 # untracked files — no diff shows them
```

Read the **full** changed files, not just the hunks — a hunk can look fine while the
file around it tells a different story. For anything the change references (a type, a
constant, a sibling module), open it too.

## 2. Run the gate, then launch the reviewers

1. **Gate first.** Launch `verifier`. Red → fix → run again (max two rounds). Reviewers start only on a green tree.
2. **Pick reviewers from the diff.** Launch all that match in one message, in parallel:

   | Reviewer | Launch when the diff… |
   |---|---|
   | `code-reviewer` | always |
   | `architecture-reviewer` | adds a module, component, service, composable or store, or moves responsibility between files |
   | `design-reviewer` | touches components, views, styles or tokens — pass the page URL if there is one |
   | `security-reviewer` | touches auth, permissions, user input, uploads, queries, secrets, outbound requests or dependencies |
   | `type-consolidator` | adds or changes TypeScript types — brief it as "review mode, changed files only" |

3. **Brief each one** with the base and head, the untracked files, the acceptance criteria, "the gate is green, do not re-run it", and on a re-review its previous findings. Do not tell them what you think of the code.
4. **Say who you launched and who you left out**, with the reason, in one line.

While they run, do your own pass with the lens below. You know the conversation and they do not, so put your weight on intent, scope and the acceptance criteria.

## 3. Review against the lens

Go file by file, but judge against these — in roughly this priority. For each, ask
"what's the strongest objection?", not "does it look ok?".

1. **Spec / intent is king.** Does the change match the request and any design doc or
   spec the project keeps (e.g. a `docs/` spec, an ADR, the task file)? A behaviour
   change without the matching doc update in the *same* change is a finding.
2. **Single source of truth / no duplication.** Does a new constant, list, type, or
   block of logic duplicate something that already exists? Is the *same data* carried
   in two places? (If two fields can drift apart, that's the smell.) Name the one
   place it should live.
3. **One place for decisions that will grow.** Capability/dispatch logic ("can this
   role do X", "how do we handle format Y") tends to sprawl as cases are added. Is it
   centralised so adding a case is a *one-line* change, or is it an if-chain that will
   grow in the call site? Push it into a named helper/table.
4. **Right altitude — not too specific.** A hardcoded `=== 'application/pdf'` (or one
   `if` per case) is a flag: will we add an `if` per future case? Is the per-case
   specificity *real* (call it out) or accidental (generalise it)?
5. **Layering discipline.** Entry points stay thin (no DB/business logic in
   routes/handlers); data access lives only in the data layer; external clients are
   **injected** at construction, not imported ad-hoc; no `db` import outside the data
   layer.
6. **Types at the boundary.** Public/service/module boundaries have explicit input +
   return types. No `any`; `unknown` is narrowed explicitly. Factory **and**
   `ReturnType` exported where that's the pattern.
7. **Fail-soft where it must be.** IO / outbound / external failures that must not
   break the flow are caught and degraded (logged, noted) — but real errors are
   surfaced, not silently swallowed. Side effects are obvious from the name.
8. **Validation & safety.** External input validated at the edge (e.g. with a schema
   validator); secrets never logged; mutating/outbound actions are gated where the
   project requires it.
9. **Consistency.** Matches the naming, structure, and idioms of the surrounding
   code. A new pattern should be proposed, not slipped in.
10. **No dead weight.** No commented-out code, context-free TODOs, or unused exports.
11. **Scope.** The diff matches the request — no silent scope creep, no bundled
    refactor that should be its own change. A big tree is itself a finding.
12. **Tests.** The feature's most important behaviour is covered (testing-discipline);
    behaviour over implementation, no mocks where an integration test would be honest.

## 4. The gate

This is what `verifier` runs; ask it for `build` too before a PR. CI should not be the first place
a failure shows up. Adapt to the project's package manager (`npm`/`pnpm`/`bun`/`yarn`):

```bash
pnpm typecheck    # no type errors
pnpm lint         # no lint errors
pnpm format:check # no unformatted files
pnpm test         # no failing tests
pnpm build        # builds cleanly
```

Fix the underlying issue rather than suppressing it (no `// @ts-ignore`,
`eslint-disable`, or skipped steps). If the project lacks one of these scripts, add it
rather than skipping the step.

## 5. Merge into one list

The user gets **one list**, never one report per agent.

1. **Verify before you pass it on.** Open the cited line of every `BLOCKER` and `IMPORTANT`. Drop what is wrong, and list it under `Dismissed` with the reason.
2. **Deduplicate.** The same issue from two reviewers is one finding with both sources and the higher severity.
3. **Map to one scale.** Security `CRITICAL` and `HIGH` → `BLOCKER`, `MEDIUM` → `IMPORTANT`, `LOW` → `MINOR`. Type proposals are `IMPORTANT` when the copies can drift apart, otherwise `MINOR`.
4. **Add the fix size:** **S** one place, minutes · **M** a few files · **L** redesign or a separate PR.
5. **Group by severity, then sort S → M → L**, so the cheap wins come first in each group. Number the findings across the whole list so the user can answer "fix 1, 2, 5".
6. **Propose what to fix now.** Default: every `BLOCKER`, and every `IMPORTANT` of size S or M. Then wait for the user.

Make each finding **actionable** — the reader should know exactly what to change.
The severity, the table layout and the cell wording are fixed in `Output shape`.

Do **not** rubber-stamp. If you find nothing of substance, say so plainly and name the
two or three things you specifically checked and why they're fine.

## 6. Write the reviewer guide

A few lines so the human can review efficiently:

- **Read order** (dependency order beats GitHub's alphabetical): spec → types/contracts
  → core logic → edges (handlers/routes/integrations) → docs.
- **Focus areas:** the 2–3 files or decisions that carry the real risk.
- **How to verify:** the gate command, and the one real-world check that proves it
  works (e.g. "do X in the UI, expect Y") — static review rarely proves behaviour.
- **Open questions / things to sign off on knowingly.**

## Output shape

**This format is mandatory** for every review result shown to the user: first review,
re-review, or a single reviewer's report. Never paste an agent's own bullet report.

```markdown
**Gate:** green · **Reviewers:** code, architecture, design (security skipped: no auth, input or data access)
**Acceptance criteria:** 5/6 met — missing: <criterion>

Size: **S** = minutes, **M** = a few files.

### Important

| # | Size | Problem → fix | Found by |
|---|---|---|---|
| 1 | S | `TripCard.svelte:64`: the red badge uses the error colour, unlike the notifications count → use the notifications colours | design |
| 2 | M | `WhichDaySheet.svelte:52`: hand-built choice rows → use the generic `ActionRow`. This changes the look you approved | architecture |

### Minor (all S)

| # | Problem → fix | Found by |
|---|---|---|
| 3 | `sleepBases` exists, but a dozen places write the same filter by hand → use it everywhere | architecture |

**Dismissed:** <finding — why it is wrong, or leave the line out>
**Proposal:** fix 1, 2 now; 3 later.

## Reviewer guide
Read order: …
Focus: …
Verify: …
Open questions: …
```

- **Sections:** `Blocker` (don't merge), `Important` (should fix), `Minor`, in that order. Leave out an empty one.
- **Columns:** exactly `#`, `Size`, `Problem → fix`, `Found by`. No `Where` column and no per-finding bullets.
- **All findings in a section share one size:** put it in the heading (`Minor (all S)`) and drop the `Size` column.
- **Size legend:** add `**L** = redesign or a separate PR` only when a finding is `L`.
- **Problem cell:** starts with `File.ext:line` (file name only; add the folder when two files share the name), then one plain sentence about the problem, `→`, the fix. A finding with no single line starts with the sentence.
- **Judgement call:** put a question after `→` that can be answered in one sentence.
- **Changes something the user approved:** say so at the end of the cell.
- **Found by:** short names — `code`, `architecture`, `design`, `security`, `types`, `own pass`.

### After a re-review

Once the fixes are retested, hand over in this order:

```markdown
<One short paragraph: what was fixed, which tests and builds pass, and what is not committed, pushed or released.>

| Acceptance criterion | Result |
|---|---|
| Below 50 % brightens; 50 % or more dims | ✅ tested |
| A second press within 4 s reverses | ✅ tested |

### Where to look
<the files or screens the user should check, one per line>
```

- **One row per acceptance criterion**, all of them, in plain words with concrete values.
- **Result:** `✅ tested` only when a test or a real run covered it after the last fix. Otherwise `❌ failed` or `⚠️ not tested`, with a few words why.
- **Findings still open or new:** add them under the criteria table in the severity tables above. None → no findings tables.

## Principles this enforces

Spec-first · single source of truth · centralise growing decision logic · explicit
boundary types, no `any` · fail-soft IO · validate at the edge · adversarial, not a
rubber-stamp · read-only (never edits/commits).
