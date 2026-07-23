# Login-shell environment. Runs before zshrc.
# Homebrew (ARM). Guarded so this file is portable to Linux/CI checkouts.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
