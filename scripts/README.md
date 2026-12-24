# scripts

Two small tools, copied to `~/.local/bin`. Make sure that folder is in your `PATH`.

## monitor-mode

Focuses the external monitor while the laptop is charging, and the laptop screen
otherwise, so new windows open where you are looking. It acts only when something
is plugged in or unplugged.

Check what it detects with `monitor-mode status`, then start it with niri:

```kdl
spawn-sh-at-startup "$HOME/.local/bin/monitor-mode"
```

If it guesses wrong, set the names from `niri msg outputs`:

```kdl
spawn-sh-at-startup "LAPTOP=eDP-1 EXTERNAL=HDMI-A-1 $HOME/.local/bin/monitor-mode"
```

## sudo-askpass-popup

Shows a password window for `sudo -A`, along with the exact command that wants
root. Useful for scripts and tools without a terminal. The password goes straight
to sudo and is never stored or logged.

```sh
export SUDO_ASKPASS=~/.local/bin/sudo-askpass-popup
sudo -A true
```

Read the command in the window before you type your password.

## Needs

`niri` and `util-linux` for monitor-mode. `python` and `pinentry` with its GTK or
Qt window for sudo-askpass-popup.

## Use

```sh
./install.sh
./uninstall.sh
```
