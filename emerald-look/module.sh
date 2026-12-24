name=emerald-look
conflicts=light-look
needs="niri noctalia kitty"

after_install() {
  local niri=$HOME/.config/niri/config.kdl
  if [ -e "$niri" ]; then
    add_line "$niri" 'include optional=true "./emerald-look.kdl"' 'emerald-look.kdl'
  else
    say "note: no $niri yet. Once you have one, add: include \"./emerald-look.kdl\""
  fi
  add_line "$HOME/.config/kitty/kitty.conf" 'globinclude *-look.conf' '*-look.conf'

  set_desktop color-scheme prefer-dark
  if have_data themes adw-gtk3-dark; then set_desktop gtk-theme adw-gtk3-dark; else say "note: adw-gtk3-dark is not installed, see README.md"; fi
  if have_data icons Tela-circle-green-dark; then set_desktop icon-theme Tela-circle-green-dark; else say "note: Tela-circle-green-dark is not installed, see README.md"; fi
  reload_apps
}
before_uninstall() { restore_desktop; }
after_uninstall() { reload_apps; }
