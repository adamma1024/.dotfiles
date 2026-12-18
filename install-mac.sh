#!/usr/bin/env bash
# Bootstrap a Mac from this dotfiles repo. Idempotent: safe to re-run,
# never deletes an existing ~/.dotfiles checkout.
#
#   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/adamma1024/.dotfiles/master/install-mac.sh)"
set -euo pipefail

REPO="https://github.com/adamma1024/.dotfiles.git"
DOTFILES="$HOME/.dotfiles"

# Refuse to run under Rosetta 2 — everything would silently install x86_64
# (Intel homebrew in /usr/local, translated shells, the whole mess).
if [[ "$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)" == "1" ]]; then
  echo "error: this shell is running under Rosetta 2 (x86_64-translated)." >&2
  echo "       Fix the terminal/multiplexer first, then re-run from a native arm64 shell." >&2
  exit 1
fi

# Homebrew
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# Fresh installs aren't on PATH yet in this shell
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"   # Intel Macs only
fi

# Clone (or reuse) the repo — never overwrite an existing checkout
if [[ ! -d "$DOTFILES/.git" ]]; then
  git clone "$REPO" "$DOTFILES"
else
  echo "==> $DOTFILES already exists, using it as-is"
fi
cd "$DOTFILES"

# Packages (single canonical Brewfile at repo root; refresh with mac/backup-mac.sh)
brew bundle --file=Brewfile

# Private agent skills (adamma1024/skills), shared by Claude Code, Codex and Cursor.
# ./install below runs its link.sh. Needs gh signed in as adamma1024; skipped otherwise.
SKILLS="$HOME/code/skills"
if [[ ! -d "$SKILLS/.git" ]]; then
  if command -v gh &>/dev/null && gh auth token --user adamma1024 &>/dev/null; then
    mkdir -p "$HOME/code"
    GH_TOKEN="$(gh auth token --user adamma1024)" gh repo clone adamma1024/skills "$SKILLS"
  else
    echo "==> Skipping private skills: sign in with 'gh auth login' as adamma1024, then run"
    echo "    gh repo clone adamma1024/skills ~/code/skills && ~/code/skills/link.sh"
  fi
fi

# Symlink everything via dotbot
./install

echo "==> Done. Open a new terminal (or: exec zsh -l)"
