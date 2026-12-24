name=light-look
conflicts=emerald-look
needs="niri noctalia kitty"

after_install() {
  local niri=$HOME/.config/niri/config.kdl
  if [ -e "$niri" ]; then
    add_line "$niri" 'include optional=true "./light-look.kdl"' 'light-look.kdl'
  else
    say "note: no $niri yet. Once you have one, add: include \"./light-look.kdl\""
  fi
  add_line "$HOME/.config/kitty/kitty.conf" 'globinclude *-look.conf' '*-look.conf'

  set_desktop color-scheme prefer-dark
  if have_data themes WhiteSur-Dark; then set_desktop gtk-theme WhiteSur-Dark; else say "note: WhiteSur-Dark is not installed, see README.md"; fi
  if have_data icons WhiteSur-dark; then set_desktop icon-theme WhiteSur-dark; else say "note: WhiteSur-dark is not installed, see README.md"; fi
  if have_data icons macOS; then set_desktop cursor-theme macOS; else say "note: macOS is not installed, see README.md"; fi
  reload_apps
}
before_uninstall() { restore_desktop; }
after_uninstall() { reload_apps; }
