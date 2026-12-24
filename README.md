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

First install Arch itself, for example with
[`archinstall`](https://wiki.archlinux.org/title/Archinstall) and its *Minimal*
profile. Create a user that can use `sudo`. Then log in as that user, with an
internet connection, and run:

```sh
bash <(curl -fsSL https://raw.githubusercontent.com/arjun-k047/arch-linux-build/main/get.sh)
```

For the green look, add ` emerald` at the end. The project is saved in
`~/arch-linux-build`. If you prefer to read the scripts first, clone it yourself and
run `./setup.sh`.

The script shows its plan, asks its questions at the start, and then:

1. updates the system and installs the desktop packages
2. installs the graphics driver for Intel, AMD, or NVIDIA (GTX 16 series, RTX 20
   series and newer)
3. sets up NetworkManager if nothing else manages your network, and Bluetooth if you
   have an adapter
4. installs the macOS-style themes from the AUR for the light look, and `paru` to
   build them if you have no AUR helper. This can take 15 minutes or more
5. copies the settings of `niri-base`, `terminal` and the look
6. adds a graphical login screen, unless you already have one

Restart when it is done, and log in.

The driver, the login screen and the AUR themes each have their own question. The
light look works without the themes, with plainer icons.

| Option | Effect |
|---|---|
| `--dry-run` | Show the plan and stop |
| `--yes` | Answer yes to every question. AUR build files are not shown for review |
| `--no-driver` | Leave the graphics driver alone |
| `--no-login` | Keep the text login. Start the desktop with `niri-session` |
| `--no-aur` | Skip the AUR themes |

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
| [login-screen](login-screen) | Graphical login screen that matches Noctalia | yes |
| [battery-limit](battery-limit) | Stop charging at 80% | yes |
| [wifi-tdls-off](wifi-tdls-off) | Fix Wi-Fi stalls caused by TDLS on some cards | yes |

Already using niri, Noctalia and kitty, and only want the light look?

```sh
cd arch-linux-build/light-look
./install.sh --dry-run    # shows what would change
./install.sh
```

Use `sudo ./install.sh` for the modules that need root.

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
sudo ./login-screen/uninstall.sh
./light-look/uninstall.sh    # or emerald-look
./terminal/uninstall.sh
./niri-base/uninstall.sh
```

Packages stay installed, and so do the driver, NetworkManager and Bluetooth.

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
- **No login screen, or a black screen after restarting:** press Ctrl+Alt+F2, log in,
  and run `sudo systemctl disable greetd`. Then restart and check your graphics
  driver.
- **niri does not start:** run `niri validate`, and check that your graphics driver
  is installed.
- **Your monitor needs another mode or position:** add it to
  `~/.config/niri/local.kdl`. There is an example in `~/.config/niri/base/outputs.kdl`.

## Tested with

The desktop itself is used daily on one laptop with Intel and NVIDIA graphics, with
niri 26.04, Noctalia 5.8 and kitty 0.51.

`get.sh` and `setup.sh` were run from start to finish in clean Arch containers, with
both looks and the NVIDIA driver, and the AUR themes were built there too. A container cannot start a desktop,
so **the driver and login screen steps have not been tried on other hardware**, and
AMD is untested. `./test.sh` installs and removes every module in a temporary folder
and checks that nothing is left over.

## Licence

[MIT](LICENSE). Themes, icons, cursors and fonts are not included. They come from
their own projects, linked in each module.
