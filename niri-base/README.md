# niri-base

A complete niri config, split into short files, with keybindings that drive
Noctalia.

It replaces `~/.config/niri/config.kdl` (your old one is backed up) and adds the
folder `~/.config/niri/base/`. A small Noctalia file, `40-niri-base.toml`, turns on
the password window for apps that need admin rights.

## Needs

`niri` 26.04 or newer, `noctalia`, `kitty`. The browser key also uses `gtk-launch`
from `gtk3`.

## Main keys

Mod is the Super (Windows) key.

| Keys | Action |
|---|---|
| Mod+Return, Mod+B, Mod+E | Terminal, browser, files |
| Mod+Space | App launcher |
| Mod+S, Mod+V | Control center, clipboard history |
| Mod+Arrows | Move focus. Add Ctrl to move the window, Shift for the other monitor |
| Mod+1 to 9 | Switch workspace. Add Ctrl to move the window there |
| Mod+Q, Mod+F, Mod+T | Close, maximize, float |
| Mod+O | Overview |
| Mod+L | Lock |
| Print | Screenshot |
| Mod+Shift+/ | Show all keys |

## Your own changes

Put them in `~/.config/niri/local.kdl`. It is loaded last and is never touched
by this module. Monitor settings go there too, with an example in
`base/outputs.kdl`.

## Use

```sh
./install.sh
niri validate
./uninstall.sh
```
