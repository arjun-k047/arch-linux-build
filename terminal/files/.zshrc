# ── Paths ──
typeset -U path
path=(~/.local/bin $path)
export EDITOR=nvim VISUAL=nvim

# ── History ──
HISTFILE=~/.local/state/zsh/history
HISTSIZE=50000
SAVEHIST=50000
# A command typed with a leading space is not saved
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

# ── Behaviour ──
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT INTERACTIVE_COMMENTS NO_BEEP
bindkey -e

# ── Completion ──
zmodload zsh/complist
autoload -Uz compinit
compinit -d ~/.cache/zsh/zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{blue}%d%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.cache/zsh/compcache
bindkey -M menuselect '^[[Z' reverse-menu-complete

# ── Aliases ──
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -l --icons=auto --group-directories-first --git'
  alias la='eza -la --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
fi
(( $+commands[bat] )) && alias cat='bat --plain --paging=never'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias v='nvim'
[[ -r ~/.config/zsh-aliases.zsh ]] && source ~/.config/zsh-aliases.zsh
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# ── Tools (colours come from the terminal) ──
export BAT_THEME=ansi
export FZF_DEFAULT_OPTS='--height=45% --layout=reverse --border=rounded --color=16'
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
(( $+commands[fzf] ))      && source <(fzf --zsh)
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"

# ── Plugins (syntax highlighting has to come before substring search) ──
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
ZSH_AUTOSUGGEST_STRATEGY=(history)
for p in autosuggestions syntax-highlighting history-substring-search; do
  [[ -r /usr/share/zsh/plugins/zsh-$p/zsh-$p.zsh ]] && source /usr/share/zsh/plugins/zsh-$p/zsh-$p.zsh
done
unset p

# ── Keys ──
if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up   '^[OA' history-substring-search-up
  bindkey '^[[B' history-substring-search-down '^[OB' history-substring-search-down
fi
bindkey '^[[1;5C' forward-word '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
bindkey '^H' backward-kill-word

# ── Greeting: only in the first pane of a new kitty window ──
if [[ $KITTY_WINDOW_ID == 1 && $GREETED_KITTY != $KITTY_PID ]] && (( $+commands[fastfetch] )); then
  export GREETED_KITTY=$KITTY_PID
  fastfetch
fi
