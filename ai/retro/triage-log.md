# Triage retro log

| Date | Project | Task | Split | Units | Review rounds | Manual fixes |
|---|---|---|---|---|---|---|
| 2026-10-27 | eclario | #352 settings reset at claim + #353 two pairing-code slots (api + docs) | no (bugfix-sized, 1 unit) | 1 | 1 (code-reviewer + persona-reviewer, 1 fix pass each) | pending |
| 2026-10-28 | bookbuddy | reading-feedback-1 step 1: back nav, PageNumberField, slug, pages read (PR #8) | no (small items, shared files) | 1 | 1 (code-reviewer + design-reviewer, 1 fix pass) | pending |
| 2026-10-29 | bookbuddy | app polish bugs #31–#35: delete confirm, dev screen gate, boot error retry, empty page, AI hints (PR #40) | no (bugfixes; shared en.json + CaptureSheet) | 5 | 1 (code-reviewer + design-reviewer + persona, 1 fix pass) | 0 |
| 2026-10-29 | bookbuddy | testing setup (vitest, jest-expo, maestro, CI) | no (disjoint files ❌: shared package.json/lockfile; non-trivial ❌) | 5 | 4 (1 per phase, 0 blockers) | 0 |
| 2026-10-31 | bookbuddy | Sign in with Apple, accounts, plan catalog + quotas, animated sign-in, Railway Postgres (PR #71) | yes (all 4 criteria ✅: api / mobile account / sign-in UI) | 3 | 1 (code + security + design, 0 blockers, 1 fix pass) | 5 requested (account screen, hidden email, row icons, hint arrow, mark start) |
| 2026-11-03 | eclario | eclario-web /contact rework (desks + framed form + blur-fade) | no (single unit, discovery-heavy) | 1 | 1 | 4 |
| 2026-11-05 | eclario | #409 TLS during BLE setup window + #419 wifi_link race (firmware + docs) | no (bugfix; criteria 1 and 3 fail) | 1 | 1 (code-reviewer, 1 blocker fixed) | not given |
| 2026-11-05 | contento-ai | move Agentic UI from OnAir to frontend/ | no (units not disjoint, need more than the contract, copy trivial) | 1 | 1 | 9 |
| 2026-11-05 | bookbuddy | paywall (StoreKit 2, plans screen, server verification) | yes (all 4 criteria met) | 3 | 1 | not reported (Hermes toSorted crash found on device after done) |
| 2026-11-06 | eclario | #382 #374 #431 #432 #286 docs and web copy | no (not split: small, shared files) | 2 | 3 persona rounds | 1 |
| 2026-12-03 | reelsinary | PR #46 rebase + share box in Go's account gate | no (not split: rebase + 1 unit) | 1 | 0 | 0 |
| 2026-12-06 | eclario | mirror identifier template + edit/delete (shared, api, admin, docs) | no — units sequential (shared→api→admin), criterion 3 fails | 4 | 0 (docs-validator 1 pass) | 0 |
| 2026-12-06 | reelsinary | #57/#58 rebase onto TS master, staging deploy, trip activity within minutes, test gaps, merge #57 | no (not split: sequential, discovery-heavy) | 1 | 0 | 1 |
| 2026-12-06 | eclario | admin MirrorVisual (factory-build drawing) | no (≥3 units ❌, single component) | 1 | 2 motion rounds | 0 |
| 2026-12-07 | contento-ai | run 31 tool activity in the stream (service + contract) | no (units share ChatHandler/contract) | 1 | 0 | 0 |
| 2026-12-08 | ebox-app | EPIK-19217 onboarding phone verification restyle | no (small, discovery-heavy) | 1 | 0 | 7 |
