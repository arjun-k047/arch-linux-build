# Aliases, loaded by ~/.zshrc

# ── System ──
alias c='clear'
alias update='sudo pacman -Syu'
alias rmpkg='sudo pacman -Rsn'
alias jctl='journalctl -p 3 -xb'
alias make="make -j$(nproc)" ninja="ninja -j$(nproc)"

# Remove a stale pacman lock, but never while pacman is running
fixpacman() {
  if pgrep -x 'pacman|paru' >/dev/null; then echo 'pacman is still running, lock left alone' >&2; return 1; fi
  sudo rm -i /var/lib/pacman/db.lck
}
# Remove packages nothing needs any more (pacman asks first)
cleanup() {
  local -a orphans=(${(f)"$(pacman -Qtdq)"})
  (( $#orphans )) || { echo 'nothing to clean up'; return 0; }
  sudo pacman -Rsn $orphans
}
# Recently installed packages
rip() { command grep -F '] installed ' /var/log/pacman.log | tail -n 200 | nl; }

# ── Git (Oh My Zsh names) ──
alias g='git'
alias gst='git status' gss='git status --short' gs='git status -sb'
alias ga='git add' gaa='git add --all'
alias gc='git commit --verbose' gcmsg='git commit --message'
alias gb='git branch' gco='git checkout' gcb='git checkout -b' gsw='git switch'
alias gd='git diff' gds='git diff --staged'
alias gf='git fetch' gl='git pull' gp='git push'
alias glog='git log --oneline --decorate --graph'
alias gsta='git stash push' gstp='git stash pop'
