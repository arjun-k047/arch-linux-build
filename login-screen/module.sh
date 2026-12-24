name=login-screen
scope=system
needs="greetd noctalia-greeter-session"

other_login_screen() {
  local unit
  unit=$(readlink /etc/systemd/system/display-manager.service) || return 1
  [ "${unit##*/}" != greetd.service ] && echo "${unit##*/}"
}

after_install() {
  [ -z "$root" ] || return 0
  local other
  if ! command -v noctalia-greeter-session >/dev/null; then
    say "note: not turned on, because noctalia-greeter is missing. Install it and run this again."
  elif other=$(other_login_screen); then
    say "note: not turned on, because $other is already your login screen."
  else
    GREETER_USER=greeter noctalia-greeter-apply-appearance --setup-system >/dev/null ||
      say "note: the default appearance could not be written, the login screen still works"
    systemctl enable greetd.service
    say "The login screen starts at the next boot."
  fi
}
before_uninstall() {
  [ -z "$root" ] || return 0
  systemctl disable greetd.service || true
}
