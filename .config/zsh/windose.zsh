autoload -Uz vcs_info add-zsh-hook compinit
setopt PROMPT_SUBST AUTO_CD INTERACTIVE_COMMENTS
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats '%F{#ff74c6}[%b%u%c]%f'
zstyle ':vcs_info:git:*' actionformats '%F{#ff74c6}[%b|%a]%f'

_windose_precmd() { vcs_info }
add-zsh-hook precmd _windose_precmd

PROMPT='%F{#b388ff}[WINDOSE]%f %F{#72ecff}%~%f ${vcs_info_msg_0_}
%(?.%F{#ff74c6}♡%f.%F{#ff74c6}[%?] ♡%f) '

RPROMPT='%F{#9c82c4}%*%f'

HISTFILE=~/.zsh_history
HISTSIZE=20000
SAVEHIST=20000

compinit -C
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;3C' forward-word
bindkey '^[f' forward-word

export LS_COLORS='di=1;38;2;114;236;255:ln=1;38;2;255;116;198:ex=1;38;2;179;136;255:fi=38;2;245;236;255'
alias ls='ls --color=auto'
alias ll='ls -lh --color=auto'
alias la='ls -lah --color=auto'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6f5696'

typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[command]='fg=#72ecff,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#72ecff'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#c2adff,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#72ecff'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#ff74c6,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff74c6,bold'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#b388ff'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#b388ff'
ZSH_HIGHLIGHT_STYLES[path]='fg=#dfd1f5,underline'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffd580'

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
