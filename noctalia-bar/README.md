# noctalia-bar

Only the layout and click behaviour of the Noctalia bar. Colours, size and fonts
stay as you have them.

- Left: launcher, workspaces, window title
- Middle: clock with the date
- Right: media, tray, battery, network, Bluetooth, volume, notifications,
  control center
- Panels open under the icon you click.
- Right-click on network, Bluetooth or notifications opens the panel. By default
  it can switch the thing off, which is easy to do by accident.

It adds one file, `~/.config/noctalia/50-bar.toml`. Both look modules already
include this layout, so you do not need it with them.

## Needs

`noctalia` 5.8 or newer.

## Use

```sh
./install.sh
./uninstall.sh
```

If the bar did not change, reset the bar in Noctalia's settings window. Settings
saved there win over config files.
