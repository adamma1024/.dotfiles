# .dotfiles

All dotfiles in one repo, linked by [dotbot](https://github.com/anishathalye/dotbot).

## macOS

One line on a fresh machine (installs Homebrew if needed, refuses to run under Rosetta, clones this repo, restores the Brewfile, links everything):

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/adamma1024/.dotfiles/master/install-mac.sh)"
```

Re-running is safe — it never deletes an existing `~/.dotfiles`.

**Backup** (refresh the root `Brewfile` from what's installed, then commit):

```bash
./mac/backup-mac.sh
```

## Ubuntu

Clone to `~/.dotfiles` first, then:

```bash
./install-ubuntu.sh
```

**Backup** manually-installed apt packages: `./linux_ubuntu/backup-apt.sh`

## Windows

Requires pwsh v7+:

```powershell
pwsh ./install-win.ps1
```

## Layout

| Path | Purpose |
| --- | --- |
| `install` | dotbot runner — creates all symlinks from `install.conf.yaml` |
| `zshrc` / `zprofile` | shell config (`zprofile` = brew shellenv, `zshrc` = everything else) |
| `gitconfig` | git config with per-directory identity overlays (includeIf) |
| `Brewfile` | canonical package list for macOS (root of repo) |
| `.claude/` | Claude Code global config — `CLAUDE.md`, `commands/`, `hooks/` symlinked into `~/.claude/` (`settings.json` stays machine-local and untracked). `skills/` holds only symlinks made by the private [skills](https://github.com/adamma1024/skills) repo's `link.sh` |
| `nvim/`, `.wezterm.lua`, `.tmux.conf`, `vimrc` | editor + terminal config |
| `mac/`, `linux_ubuntu/`, `dotfiles-for-windows/` | per-OS bootstrap + backup helpers |

## Credits

Inspired by [Teacher Tang](https://github.com/logTXT) 😘
