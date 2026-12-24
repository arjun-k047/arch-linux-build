# arch-linux-build

A [niri](https://github.com/YaLTeR/niri) and
[Noctalia](https://github.com/noctalia-dev/noctalia) desktop for Arch Linux, in two
looks. Set up all of it with one script, or take only the parts you want.

**light-look**

![Slim top bar, dark terminal with a blue border, blue wave wallpaper and a dock](images/light-look.png)

**emerald-look**

![Floating green bar with a highlighted clock, and a green terminal](images/emerald-look.png)

The app icons, some fonts and the wallpaper of the green look come from other
projects and may differ on your system.

## Quick start

For a basic Arch install with no desktop yet. You need:

- a normal user that can use `sudo`
- an internet connection
- the graphics driver for your machine: `mesa` for Intel and AMD, or see the
  [Arch wiki](https://wiki.archlinux.org/title/NVIDIA) for NVIDIA

```sh
sudo pacman -Syu --needed git
git clone https://github.com/arjun-k047/arch-linux-build.git
cd arch-linux-build
./setup.sh              # or: ./setup.sh emerald
```

The script shows what it will install and asks before it starts. It updates the
system, installs the packages (about 400 MB to download), then installs
`niri-base`, `terminal` and the look.

When it is done, log out, log in on the text screen and run:

```sh
niri-session
```

| Option | Effect |
|---|---|
| `--dry-run` | Show the plan and stop |
| `--no-aur` | Skip the optional themes from the AUR |
| `--yes` | Do not ask anything |

The light look is closest to the picture with the macOS-style theme, icons and
cursor. They come from the AUR, so they are only offered if you have `paru` or
`yay`. Without them it still works, with plainer icons.

## First keys to know

| Keys | Action |
|---|---|
| Super+Return | Terminal |
| Super+Space | App launcher |
| Super+Arrows | Move between windows |
| Super+Q | Close a window |
| Super+Shift+/ | Show all keys |

The rest are in [niri-base](niri-base).

## Take only what you want

Each folder works on its own and has its own README.

| Module | What you get | Root? |
|---|---|---|
| [light-look](light-look) | macOS-style look: slim bar, dock, blue accents, blur, wallpaper. Dark grey despite the name | no |
| [emerald-look](emerald-look) | Green on near-black: floating bar, gradient borders, blur | no |
| [niri-base](niri-base) | A complete, short niri config with keys for Noctalia | no |
| [noctalia-bar](noctalia-bar) | Only the bar layout and click behaviour, no colours | no |
| [terminal](terminal) | kitty, zsh, starship prompt, fastfetch greeting | no |
| [scripts](scripts) | Focus follows the charger, and a password window for `sudo -A` | no |
| [battery-limit](battery-limit) | Stop charging at 80% | yes |
| [wifi-tdls-off](wifi-tdls-off) | Fix Wi-Fi stalls caused by TDLS on some cards | yes |

Already using niri, Noctalia and kitty, and only want the light look?

```sh
cd arch-linux-build/light-look
./install.sh --dry-run    # shows what would change
./install.sh
```

Use `sudo ./install.sh` for the two modules that need root.

## Switch looks

Only one look can be installed at a time:

```sh
./light-look/uninstall.sh
./emerald-look/install.sh
```

## Remove it

Run `./uninstall.sh` in each module folder, in the reverse order you installed them.
After `setup.sh`:

```sh
./light-look/uninstall.sh    # or emerald-look
./terminal/uninstall.sh
./niri-base/uninstall.sh
```

Packages stay installed.

## What happens to your files

- An installer copies the files in its `files/` folder. The looks also add one line
  to your niri and kitty configs, and set the GTK theme, icons and cursor.
- Files it replaces are backed up in `~/.local/state/arch-linux-build/`, and
  `uninstall.sh` puts them back. Root modules use `/var/lib/arch-linux-build/`.
- Files you edit afterwards are kept, unless you pass `--force`.
- Only `setup.sh` installs packages. The modules never do.

**On NixOS, or if a tool manages your dotfiles,** copy files by hand instead.
Everything under `files/` mirrors your home folder, or `/` for the root modules.

## Something looks wrong?

- **The bar, dock or colours did not change:** settings saved in Noctalia's own
  settings window win over config files. Reset them there.
- **niri does not start:** run `niri validate`, and check that your graphics driver
  is installed.
- **Your monitor needs another mode or position:** add it to
  `~/.config/niri/local.kdl`. There is an example in `~/.config/niri/base/outputs.kdl`.

## Tested with

niri 26.04, Noctalia 5.8 and kitty 0.51. `setup.sh` was run with the light look on
a clean Arch container, without the AUR themes. `./test.sh` installs and removes
every module in a temporary folder and checks that nothing is left over.

## Licence

[MIT](LICENSE). Themes, icons, cursors and fonts are not included. They come from
their own projects, linked in each module.
