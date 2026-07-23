#!/usr/bin/env bash
# Refresh the canonical Brewfile (repo root) from what's currently installed.
# Run after adding/removing brew packages, then commit the diff.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

brew bundle dump --force --no-vscode --file="$DOTFILES/Brewfile"
echo "==> Brewfile updated:"
git -C "$DOTFILES" diff --stat -- Brewfile
