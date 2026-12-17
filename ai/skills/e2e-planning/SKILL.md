---
name: e2e-planning
description: Use when planning end-to-end coverage of a UI feature — "plan e2e tests", "what can the user do here", "list all the paths", and in the plan phase of any task that adds or changes a user flow. Gathers spec, ticket, Figma and code, and writes one local document with every path a user can take. Plans only; never writes test code. The document is never committed; its content goes into the PR/MR description.
user_invocable: true
---

# E2E planning

One document per feature: everything known about it, and every path a user can take through it.

## Rules

- **Plan only.** Never write or run e2e test code. The user asks for tests explicitly, or tests by hand.
- **The document is never committed or pushed.** Its content reaches others through the PR/MR description (`pr-description`).
- **Never guess.** A conflict between spec, design and code, or a state nobody defined, is a question.

## Process

1. **Collect the sources.** Spec or design doc, ticket text, Figma URLs, the route or page, the branch diff. Look for them in the request, the repo, the ticket and the PR/MR. Name each missing one in the document; do not stop for it.
2. **Keep the file out of git**, before it is written. From the project root:

   ```bash
   grep -qxF 'docs/e2e/' "$(git rev-parse --git-path info/exclude)" 2>/dev/null \
     || echo 'docs/e2e/' >> "$(git rev-parse --git-path info/exclude)"
   git ls-files docs/e2e
   ```

   `info/exclude` is local to the clone. If `git ls-files` prints anything, the project already tracks that folder: ask the user before writing there.
3. **Launch `e2e-planner`** with the sources (paste ticket text, the agent cannot fetch it) and the target `docs/e2e/<feature>.md`.
4. **Check the result.** Every action in the inventory has a path id. Spot-check three controls in the code.
5. **Hand over** the file path, the number of paths per priority, and the open questions.

## What "every path" means

Cover each of these at least once. It does not mean every click order; that list never ends.

- every screen and every way in (navigation, direct URL, refresh, back)
- every control: button, link, field, menu item, gesture, keyboard shortcut
- every state: loading, empty, error, disabled, success, validation
- every role and permission, including signed out
- every branch: cancel, close, confirm, retry, undo
- every field boundary: empty, invalid, limit, limit + 1
- failures from outside: network error, slow response, expired session, data changed elsewhere, double submit
- the main journeys from start to end

## Document template

```markdown
# E2E plan: <feature>

## Sources
| Source | Where | Used for |
|---|---|---|
| Spec | <path or link, or "none"> | |
| Ticket | <id or link, or "none"> | |
| Figma | <URL with node id, or "none"> | |
| Code | <routes and components, `path:line`> | |

## Feature
<what it does and for whom, 3–6 sentences, plus the business rules with their source>

## Roles and preconditions
- <role> — <what it can do> — <data that must exist>

## Screens and states
| Screen | Way in | States | Source |
|---|---|---|---|

## Action inventory
| Screen | Control | Source | Paths |
|---|---|---|---|
| Trip page | "Share" button | `TripPage.vue:42`, figma 12:80 | P1, P4 |

## Paths
| ID | Priority | Preconditions | Steps | Expected | Source |
|---|---|---|---|---|---|
| P1 | core | signed-in owner, one trip | open trip → Share → Copy link | link copied, toast "Link copied" | spec §2 |

## Coverage
<N controls, N with a path; N states, N with a path; anything not covered, and why>

## Questions
- [conflict | missing | unclear] <one line with both versions and their sources>
```

**Priority:** `core` (the feature is broken without it) · `important` (a user would notice soon) · `edge`.
