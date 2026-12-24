name=battery-limit
scope=system
needs="systemctl"

after_install() {
  [ -z "$root" ] || return 0
  systemctl daemon-reload
  systemctl enable battery-limit.service
  systemctl restart battery-limit.service || say "note: this laptop has no charge limit setting, see README.md"
}
before_uninstall() {
  [ -z "$root" ] || return 0
  systemctl disable --now battery-limit.service || true
}
after_uninstall() {
  [ -z "$root" ] || return 0
  systemctl daemon-reload
}
