#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_LINE='[ -f "$HOME/.my_aliases" ] && source "$HOME/.my_aliases"'

link_file() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "Symlink already in place: $dest"
    return
  fi
  # Never clobber a real file that isn't already one of our symlinks.
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mv "$dest" "$dest.bak"
    echo "Backed up existing $dest -> $dest.bak"
  fi
  ln -sfn "$src" "$dest"
  echo "Linked $dest -> $src"
}

link_file "$DOTFILES_DIR/.my_aliases"         "$HOME/.my_aliases"
link_file "$DOTFILES_DIR/.my_aliases.machine" "$HOME/.my_aliases.machine"
link_file "$DOTFILES_DIR/ai"                   "$HOME/.ai"

# Claude Code user-level memory (~/.claude/CLAUDE.md). Per-project personal
# instructions live in ai/projects/ and are reached through the ~/.ai symlink.
# Claude Code writes settings.json in place, so edits made through /config land
# in this repo instead of breaking the symlink. settings.local.json is machine
# scoped by design and is deliberately not linked.
mkdir -p "$HOME/.claude"
link_file "$DOTFILES_DIR/ai/claude-global.md"     "$HOME/.claude/CLAUDE.md"
link_file "$DOTFILES_DIR/ai/claude-settings.json" "$HOME/.claude/settings.json"

# Skills every session on this machine gets, in any repo. The rest of ai/skills/
# is copied per project with `aic <skill>`.
mkdir -p "$HOME/.claude/skills"
for skill in session-handoff human-summary i-have-adhd \
             dev-workflow planning-discipline orchestration-discipline worktree-discipline \
             self-review pr-description pr-code-breakdown pr-screenshots annotated-screenshots \
             api-layer-discipline e2e-planning \
             copywriting copy-editing doc-coauthoring technical-writing diataxis; do
  link_file "$DOTFILES_DIR/ai/skills/$skill" "$HOME/.claude/skills/$skill"
done

# Agents every session on this machine gets, in any repo: the ones the global
# skills name (dev-workflow, orchestration-discipline, self-review).
mkdir -p "$HOME/.claude/agents"
for agent in code-reviewer architecture-reviewer design-reviewer security-reviewer \
             type-consolidator verifier debugger codebase-scout spec-analyst \
             contract-architect fe-implementer be-implementer esp-implementer \
             efabrica-be-dev e2e-planner; do
  link_file "$DOTFILES_DIR/ai/agents/$agent.md" "$HOME/.claude/agents/$agent.md"
done

# Slash commands every session on this machine gets, in any repo. The rest of
# ai/commands/ is copied per project with `aic <command>`.
mkdir -p "$HOME/.claude/commands"
for command in autopilot; do
  link_file "$DOTFILES_DIR/ai/commands/$command.md" "$HOME/.claude/commands/$command.md"
done

# Global git ignore: entries every repo must ignore. Appended, not linked, so
# machine-specific entries already in the file survive. .review-shots/ holds
# design-review screenshots (annotated-screenshots skill) and is never committed.
GIT_IGNORE="$(git config --global core.excludesfile || true)"
GIT_IGNORE="${GIT_IGNORE:-$HOME/.config/git/ignore}"
GIT_IGNORE="${GIT_IGNORE/#\~/$HOME}"
mkdir -p "$(dirname "$GIT_IGNORE")"
for entry in ".review-shots/"; do
  if ! grep -Fxq "$entry" "$GIT_IGNORE" 2>/dev/null; then
    echo "$entry" >> "$GIT_IGNORE"
    echo "Added $entry to $GIT_IGNORE"
  else
    echo "$entry already in $GIT_IGNORE"
  fi
done

if ! grep -Fq "$SOURCE_LINE" "$HOME/.zshrc" 2>/dev/null; then
  {
    echo ""
    echo "# Custom aliases"
    echo "$SOURCE_LINE"
  } >> "$HOME/.zshrc"
  echo "Added source line to ~/.zshrc"
else
  echo "Source line already in ~/.zshrc"
fi

echo "Done. Run: source ~/.zshrc"
