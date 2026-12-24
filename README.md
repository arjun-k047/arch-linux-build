# arch-linux-build

Small, separate pieces of a [niri](https://github.com/YaLTeR/niri) and
[Noctalia](https://github.com/noctalia-dev/noctalia) desktop on Arch Linux.
Take one, take a few, leave the rest. Each folder works on its own.

![Desktop with a slim top bar, a dark terminal and a blue focus ring](images/light-look.png)

*`light-look` with `niri-base` and `terminal`. The wallpaper and dock are Noctalia's own.*

## Pick a module

| Module | What you get | Root? |
|---|---|---|
| [light-look](light-look) | macOS-style look: slim bar, blue accents, rounded windows, matching kitty colours. Dark grey despite the name | no |
| [emerald-look](emerald-look) | Green on near-black: floating pill bar, gradient focus ring, blur | no |
| [niri-base](niri-base) | A complete, short niri config with keybindings for Noctalia | no |
| [noctalia-bar](noctalia-bar) | Only the bar layout and click behaviour, no colours | no |
| [terminal](terminal) | kitty, zsh, starship prompt, fastfetch greeting | no |
| [scripts](scripts) | Focus follows the charger, and a password window for `sudo -A` | no |
| [battery-limit](battery-limit) | Stop charging at 80% | yes |
| [wifi-tdls-off](wifi-tdls-off) | Fix Wi-Fi stalls caused by TDLS on some cards | yes |

**Only want the light setup?** You need just `light-look`.

**Starting from nothing?** Install `niri-base`, then `terminal`, then one look.

## Install one

```sh
git clone https://github.com/arjun-k047/arch-linux-build.git
cd arch-linux-build/light-look
./install.sh --dry-run    # shows what would change
./install.sh
```

To remove it again, run `./uninstall.sh` in the same folder.

The two modules that need root are run with `sudo ./install.sh`.

## What the installer does

- It copies the files in that module's `files/` folder, and nothing else.
- Files it replaces are backed up in `~/.local/state/arch-linux-build/`, and
  `uninstall.sh` puts them back. Root modules use `/var/lib/arch-linux-build/`.
- Files you edit afterwards are never overwritten or deleted, unless you pass
  `--force`.
- It never installs packages. Each README lists what the module needs.

Prefer to do it by hand? Everything under `files/` mirrors your home folder (or
`/` for the root modules), so you can copy single files yourself. That is also
the way to go on NixOS, or if another tool manages your dotfiles.

If you installed several modules, remove them in the reverse order.

## Tested with

niri 26.04, Noctalia 5.8 and kitty 0.51 on Arch Linux. `./test.sh` installs and
removes every module in a temporary folder and checks that nothing is left over.

## Licence

[MIT](LICENSE). Themes, icons, cursors and fonts are not included. They come from
their own projects, linked in each module.
