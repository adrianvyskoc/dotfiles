# New machine setup (macOS, Apple Silicon)

Step-by-step manual to rebuild this dev machine from zero.
Based on a scan of the current machine on 2026-12-04.

Total time: about 60–90 minutes, most of it waiting for downloads.

---

## 0. Before you leave the old machine (5 min)

Copy these to a password manager or an encrypted USB stick. They are **not** in git and never should be.

1. API tokens currently exported in `~/.zshrc` — GitHub packages, Mirror provisioning (dev + prod), Supabase, Cloudflare (token + account ID), efabrica GitLab npm token.
2. `~/.npmrc` — GitHub Packages auth token.
3. `~/.ssh/id_ed25519` + `id_ed25519.pub` — or skip and create a new key in step 6.
4. Anything uncommitted or unpushed in `~/Documents/development/*`.

---

## 1. Xcode Command Line Tools (5 min)

```sh
xcode-select --install
```

Gives you system `git`, `clang`, `make`, `python3` 3.9, `ruby` 2.6. Full Xcode is **not** needed today.

## 2. Homebrew (5 min)

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

## 3. CLI tools (5 min)

```sh
brew install git gh glab fnm pnpm bun deno ripgrep
```

| Tool | Used for |
|---|---|
| `git` | newer git than Apple's |
| `gh` | GitHub CLI, also the git credential helper for github.com |
| `glab` | GitLab CLI (efabrica GitLab) |
| `fnm` | Node version manager (replaces nvm) |
| `pnpm` | package manager |
| `bun` | runtime, also runs the `claude-mem` worker |
| `deno` | runtime |
| `ripgrep` | fast search (`rg`) |

`jq`, `curl`, `sqlite3` ship with macOS — no install needed.

## 4. Apps (10 min)

```sh
brew install --cask docker-desktop google-chrome slack whatsapp claude
```

Manual download:

1. **Orca** — from its website. It writes its own Claude Code hooks into `~/.claude/settings.json` on first launch.

Open Docker once so it finishes setup and adds `~/.docker/bin` to `~/.zprofile`.

## 5. Node via fnm (2 min)

```sh
eval "$(fnm env --use-on-cd)"
fnm install 22
fnm default 22
node -v   # v22.x
```

## 6. SSH key + git auth (10 min)

1. Create a key (skip if you restored the old one into `~/.ssh/`):
   ```sh
   ssh-keygen -t ed25519 -C "<your email>"
   ```
2. Log in to GitHub (choose SSH, upload the key when asked):
   ```sh
   gh auth login
   gh auth setup-git
   ```
3. Log in to GitLab:
   ```sh
   glab auth login
   ```
4. efabrica GitLab (`git.efabrica.sk`) uses HTTPS — log in once on first `git clone`, or add the SSH key in its web UI.
5. Set your identity:
   ```sh
   git config --global user.name "Adrian Vyskoc"
   git config --global user.email "<your email>"
   ```

## 7. Dotfiles (2 min)

```sh
mkdir -p ~/Documents/development
git clone git@github.com:adrianvyskoc/dotfiles.git ~/Documents/development/dotfiles
cd ~/Documents/development/dotfiles
./setup.sh
```

`setup.sh` links `~/.my_aliases`, `~/.my_aliases.machine`, `~/.ai`, `~/.claude/CLAUDE.md`, `~/.claude/settings.json`, the global skills (`session-handoff`, `human-summary`, `i-have-adhd` and the on-demand rule skills `dev-workflow`, `planning-discipline`, `orchestration-discipline`, `worktree-discipline`, `self-review`, `pr-description`, `pr-code-breakdown`, `pr-screenshots`, `annotated-screenshots`, `api-layer-discipline`) into `~/.claude/skills/`, the global agents (`code-reviewer`, `architecture-reviewer`, `design-reviewer`, `security-reviewer`, `type-consolidator`, `verifier`, `debugger`, `codebase-scout`, `spec-analyst`, `contract-architect`, `fe-implementer`, `be-implementer`, `esp-implementer`, `efabrica-be-dev`) into `~/.claude/agents/`, adds `.review-shots/` to the global git ignore and adds the alias source line to `~/.zshrc`.

## 8. `~/.zshrc` (5 min)

Replace `~/.zshrc` with this. It is the current file minus dead entries and minus inline secrets.

```sh
# Zsh options
setopt AUTO_CD HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in *":$PNPM_HOME:"*) ;; *) export PATH="$PNPM_HOME:$PATH" ;; esac

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Claude Code + other user binaries
export PATH="$HOME/.local/bin:$PATH"

# Secrets (API keys, tokens) — never in this file
[ -f "$HOME/.secrets" ] && source "$HOME/.secrets"

# fnm — loaded last so its node wins on PATH
eval "$(fnm env --use-on-cd)"

# Custom aliases
[ -f "$HOME/.my_aliases" ] && source "$HOME/.my_aliases"
```

Then put the tokens from step 0 in `~/.secrets`:

```sh
touch ~/.secrets && chmod 600 ~/.secrets
open -e ~/.secrets
```

```sh
# ~/.secrets
export GH_PACKAGES_TOKEN=...
export MIRROR_PROVISIONING_TOKEN_DEV=...
export MIRROR_PROVISIONING_TOKEN_PROD=...
export SUPABASE_ACCESS_TOKEN=...
export CLOUDFLARE_API_TOKEN=...
export CLOUDFLARE_ACCOUNT_ID=...
export NPM_TOKEN=...
```

And restore `~/.npmrc`:

```sh
echo '//npm.pkg.github.com/:_authToken=<token>' > ~/.npmrc && chmod 600 ~/.npmrc
```

Reload: `source ~/.zshrc`

## 9. Claude Code (10 min)

1. Install:
   ```sh
   curl -fsSL https://claude.ai/install.sh | bash
   ```
2. Log in: run `claude`, follow the browser prompt.
3. Plugins — `settings.json` (linked in step 7) already lists them. Add the marketplaces and install:
   ```
   /plugin marketplace add anthropics/claude-plugins-official
   /plugin marketplace add thedotmack/claude-mem
   /plugin marketplace add warpdotdev/claude-code-warp
   ```
   Then `/plugin` → install: `claude-mem`, `code-review`, `code-simplifier`, `frontend-design`, `skill-creator`, `claude-code-setup`, `rust-analyzer-lsp`, `swift-lsp`, `warp`.
4. **impeccable** skill + its 5 agents live in `~/.claude/skills/impeccable` and `~/.claude/agents/impeccable-*.md`. Reinstall from its own source; it re-adds its SessionStart hook itself.
5. claude.ai connectors (Notion, Gmail, Calendar, Drive, Linear, Slack, Figma…) come with your account — re-authorize in claude.ai → Settings → Connectors if asked.
6. Keybinding `ctrl+alt+g` → Orca agent view: Orca recreates `~/.claude/keybindings.json`.

## 10. Projects (10 min)

```sh
cd ~/Documents/development
git clone git@github.com:matejkepes/ai-trip-planner.git
mkdir -p eclario && git clone git@github.com:eclario/eclario-harness.git eclario/eclario-harness
mkdir -p efabrica && cd efabrica
for r in web-components/achilles ai/contento-ai frontend/contento-components \
         docker/contento-docker ebox/frontend/ebox-app web-components/iris web-components/onair; do
  git clone "https://git.efabrica.sk/$r.git"
done
```

## 11. Verify (1 min)

```sh
for c in brew git gh glab fnm node npm pnpm bun deno rg docker claude; do
  printf '%-7s ' "$c"; command -v $c >/dev/null && $c --version 2>/dev/null | head -1 || echo MISSING
done
gh auth status && glab auth status
```

Every line should show a version, no `MISSING`.

---

## Reference: what the scan found

Snapshot of the old machine, 2026-12-04.

| Tool | Version | Installed via |
|---|---|---|
| macOS | Darwin 27.2, arm64 | — |
| Homebrew | 7.0.19 | installer |
| git | 2.54 (Apple) | Xcode CLT |
| gh | 2.106 | brew |
| glab | 1.135 | brew |
| fnm | 1.39 | brew |
| node | 22.23.5 (default) | fnm |
| npm | 10.9.9 | with node |
| pnpm | 10.29.1 | global npm of brew `node` |
| bun | 1.4.5 | brew |
| deno | 2.9.8 | brew |
| Claude Code | 2.1.336 | native installer (`~/.local/bin/claude`) |
| Docker | 29.10.1 | Docker Desktop |
| python3 / ruby | 3.9.6 / 2.6.10 | macOS system |

### Things on the old machine that were skipped on purpose

| Item | Why it is skipped |
|---|---|
| brew `node` formula | duplicates fnm; it was only there because pnpm got installed through it |
| `~/.nvm` (node 26) | leftover; nvm is not loaded anymore |
| Android SDK, Maestro, rbenv 3.3.13, Herd Lite, Antigravity PATH lines | in `.zshrc`, but none of them is installed |
| `alias claude-mem=...10.6.1/...` | points at a pinned plugin version that goes stale on every update |
| `$HOME/.deno/env` line | deno comes from brew, the file does not exist |

Need one of them back (e.g. Android for Expo)? Install it first, then re-add its PATH line.
