# login-screen

A graphical login screen that matches Noctalia and starts niri. It uses
[greetd](https://sr.ht/~kennylevinsen/greetd/) with `noctalia-greeter`.

It replaces `/etc/greetd/config.toml` (the old one is backed up) and turns on the
`greetd` service. If you already use another login screen, such as SDDM or GDM, that
one stays on and this module says so.

## Needs

```sh
sudo pacman -Syu --needed greetd noctalia-greeter
```

## Use

```sh
sudo ./install.sh
sudo ./uninstall.sh    # back to the text login
```

Both take effect at the next boot.

## Locked out?

If the login screen does not appear, press Ctrl+Alt+F2, log in on the text screen,
and run:

```sh
sudo systemctl disable greetd
sudo reboot
```

You can then start the desktop by hand with `niri-session`. The usual cause is a
missing graphics driver.
