export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"

ZSH_CUSTOM="$XDG_CONFIG_HOME/zsh/custom"
ZSH_THEME="dotfiles"
DISABLE_AUTO_TITLE="true"
DISABLE_LS_COLORS="true"
VI_MODE_SET_CURSOR=false
VI_MODE_RESET_PROMPT_ON_MODE_CHANGE=false
KEYTIMEOUT=1

plugins=(
    git
    copypath
    vi-mode
    zsh-syntax-highlighting
    zsh-you-should-use
    fzf
)

source "$ZSH/oh-my-zsh.sh"
source "$XDG_CONFIG_HOME/dotfiles/theme/fzf.zsh"

# Clear vi-mode right prompt (mode indicator handled by theme)
RPROMPT=''

# Exports
export EDITOR='nvim'
export EZA_CONFIG_DIR="$XDG_CONFIG_HOME/eza"

if command -v fnm >/dev/null; then
    eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"
fi

# Hotkeys
bindkey '^E' edit-command-line

# Aliases
alias n='nvim .'
alias ls='eza'
alias ll='ls -lh --git --icons=always'
alias lla='ll -a'
alias lzg="lazygit"
alias lzd='/usr/bin/pkexec /usr/bin/env TERM="$TERM" /usr/bin/lazydocker'
alias oc='opencode-native'
alias sbtop='sudo --preserve-env=XDG_CONFIG_HOME btop'
alias reload="source ~/.zshrc"
alias cat="bat"
alias yp='copypath'
alias yz="yazi"
