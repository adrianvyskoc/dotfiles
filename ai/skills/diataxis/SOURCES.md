# Sources

- Upstream: https://github.com/pproenca/dot-skills/tree/cf93c57cac89d6fc3e4194686000411567f5caf3/skills/.experimental/diataxis
- Commit: `cf93c57cac89d6fc3e4194686000411567f5caf3` (skill version 0.1.0, in upstream's `.experimental/` folder)
- License: MIT (`LICENSE`, copied from the repo root)
- Vendored: 2026-12-18

## Changes from upstream

Removed executable and tool-setup parts. The prose guidance is otherwise unchanged.

- Not copied: `references/queries/scan-docs.sh` (bash triage script), `config.json` (docs root and audit-log path), `metadata.json` (catalog metadata).
- `SKILL.md`: removed the sentence in "How to use" step 1 that runs `scan-docs.sh`, and the whole `## Setup` section (config file and `AskUserQuestion` setup).
- `references/restructure-tree.md`: removed the two lines in Step 1 that run `scan-docs.sh`.
- `references/symptoms.md`: removed the instruction to append to an audit log file configured in `config.json`.
- `assets/templates/report.md`: removed the action item that appends to that audit log.
