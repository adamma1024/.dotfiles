# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ─── dotfiles + oh-my-zsh ───────────────────────────────────────────────
export DOTFILES="$HOME/.dotfiles"
export ZSH="$DOTFILES/.oh-my-zsh"
ZSH_CUSTOM="$DOTFILES/.oh-my-zsh/custom"

plugins=(
  git
  vi-mode
  eza
  z
)

# Plugins + theme installed by homebrew (ARM prefix; /usr/share on Linux)
export SHARE_FOLDER="/opt/homebrew/share"
if [[ "$(uname)" == "Linux" ]]; then
  SHARE_FOLDER="/usr/share"
fi
source "$SHARE_FOLDER/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$SHARE_FOLDER/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
source "$SHARE_FOLDER/powerlevel10k/powerlevel10k.zsh-theme"
# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source $ZSH/oh-my-zsh.sh

# ─── aliases ────────────────────────────────────────────────────────────
alias vim="nvim"
alias vi="nvim"
alias g++="g++ -std=c++17 -DLOCAL"

# ─── PATH ───────────────────────────────────────────────────────────────
# brew shellenv comes from ~/.zprofile (login shells) before this runs.
# Priority (first wins): pnpm → fvm Flutter → Antigravity → user bins →
# brew/system → appended tool SDKs.
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$HOME/fvm/default/bin:$HOME/.antigravity-ide/antigravity-ide/bin:$HOME/.antigravity/antigravity/bin:$HOME/.local/bin:$PATH:$HOME/.maestro/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator"

# pnpm
export PNPM_HOME="/Users/malin/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

# ─── toolchains ─────────────────────────────────────────────────────────
# keg-only brew JDK isn't registered with /usr/libexec/java_home
export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"

eval "$(rbenv init - zsh)"

if [[ -d /opt/homebrew/opt/apache-spark/libexec ]]; then
  export SPARK_HOME=/opt/homebrew/opt/apache-spark/libexec
  export PATH=$SPARK_HOME/bin:$PATH
fi

# ─── proxy helpers ──────────────────────────────────────────────────────
enable_proxy() {
    export http_proxy="http://127.0.0.1:7890"
    export https_proxy="http://127.0.0.1:7890"
    export no_proxy="localhost,127.0.0.1,localaddress,.localdomain.com"
    echo "Proxy enabled."
}

disable_proxy() {
    unset http_proxy
    unset https_proxy
    unset no_proxy
    echo "Proxy disabled."
}

# ─── gh auto-switch by cwd ──────────────────────────────────────────────
# Picks the right GH account based on cwd. Mirrors the includeIf rules
# in ~/.gitconfig so `gh` and `git` always agree on identity.
#
# Mapping (keep in sync with ~/.gitconfig includeIf blocks):
#   ~/code/my-projects/**, ~/.dotfiles → adamma1024 (personal)
#   ~/code/work/sekai/**               → adamma2048 (Sekai work)
#   ~/code/work/workforce_platform/**  → adamma4096 (Workforce work)
#   everywhere else                    → whatever was last active
function gh() {
    local target=""
    case "$PWD/" in
        "$HOME/code/my-projects/"*)             target="adamma1024" ;;
        "$HOME/.dotfiles/"*)                    target="adamma1024" ;;
        "$HOME/code/work/sekai/"*)              target="adamma2048" ;;
        "$HOME/code/work/workforce_platform/"*) target="adamma4096" ;;
    esac
    if [[ -n "$target" ]]; then
        local current
        current="$(command gh auth status 2>&1 | awk '/Active account: true/{found=1} /account /{if(found){print $NF; exit} acct=$NF} END{if(!found && acct)print acct}')"
        if [[ "$current" != "$target" ]]; then
            command gh auth switch --user "$target" >/dev/null 2>&1
        fi
    fi
    command gh "$@"
}

# ─── secrets (not tracked in git) ───────────────────────────────────────
[[ -f ~/.env ]] && source ~/.env
