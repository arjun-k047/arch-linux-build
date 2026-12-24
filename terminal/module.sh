name=terminal
needs="kitty zsh starship"

after_install() {
  mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh"
  reload_apps
}
after_uninstall() { reload_apps; }
