#!/usr/bin/env bash
# Bootstrap an Ubuntu machine from this dotfiles repo. Idempotent.
# Assumes the repo is already cloned at ~/.dotfiles.
set -euo pipefail

DOTFILES="$HOME/.dotfiles"

sudo apt-get update

# Core toolset (zsh plugins land in /usr/share/*, which zshrc expects on Linux)
sudo apt-get install -y \
  zsh git curl wget unzip build-essential fontconfig \
  tmux neovim ripgrep fzf fd-find jq \
  zsh-autosuggestions zsh-syntax-highlighting

# Extra packages captured by linux_ubuntu/backup-apt.sh (best-effort)
if [[ -f "$DOTFILES/linux_ubuntu/manual-packages.txt" ]]; then
  xargs -r sudo apt-get install -y < "$DOTFILES/linux_ubuntu/manual-packages.txt" || \
    echo "==> some backed-up packages were unavailable, continuing"
fi

# WezTerm (apt.fury.io repo: key + source list, then install)
curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
echo 'deb [signed-by=/usr/share/keyrings/wezterm-fury.gpg] https://apt.fury.io/wez/ * *' | \
  sudo tee /etc/apt/sources.list.d/wezterm.list >/dev/null
sudo apt-get update && sudo apt-get install -y wezterm

# powerlevel10k → /usr/share (zshrc SHARE_FOLDER on Linux); plugins came from apt
if [[ ! -d /usr/share/powerlevel10k ]]; then
  sudo git clone --depth=1 https://github.com/romkatv/powerlevel10k.git /usr/share/powerlevel10k
fi

# Hack Nerd Font
if ! fc-list | grep -qi "Hack Nerd"; then
  mkdir -p ~/.local/share/fonts
  wget -qP ~/.local/share/fonts https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/Hack.zip
  (cd ~/.local/share/fonts && unzip -o Hack.zip && rm Hack.zip)
  fc-cache -f
fi

# Symlink everything via dotbot (oh-my-zsh ships as a submodule — no curl install)
"$DOTFILES/install"

# Default shell → zsh
if [[ "$(basename "${SHELL:-}")" != "zsh" ]]; then
  chsh -s "$(command -v zsh)"
fi

echo "==> Done. Log out/in (or: exec zsh -l)"
