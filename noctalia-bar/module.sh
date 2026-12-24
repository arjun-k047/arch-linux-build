name=noctalia-bar
needs="noctalia"

after_install() { reload_apps; }
after_uninstall() { reload_apps; }
