# emerald-look

Green on near-black for niri, Noctalia and kitty: a floating pill bar, a gradient
focus ring, see-through windows with blur.

## What it changes

| File | Effect |
|---|---|
| `~/.config/niri/emerald-look.kdl` | Gradient focus ring, rounded corners, blur, animations |
| `~/.config/noctalia/60-emerald-look.toml` | Floating bar with a highlighted clock |
| `~/.config/noctalia/palettes/Emerald.json` | The colour palette, also usable by itself in Noctalia |
| `~/.config/kitty/emerald-look.conf` | Terminal colours and font |
| `~/.config/gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` | Green colours in GTK apps |

It also adds one line to your `niri/config.kdl` and `kitty/kitty.conf` to load
those files, and sets the GTK and icon theme if they are installed.
Uninstalling reverses all of it.

## Optional packages

| For | Arch package |
|---|---|
| GTK theme `adw-gtk3-dark` | `adw-gtk-theme` |
| Icons `Tela-circle-green-dark` | `tela-circle-icon-theme-green` |
| Terminal font | `ttf-jetbrains-mono-nerd` |

## Use

```sh
./install.sh
./uninstall.sh
```

**The bar did not change?** Settings saved from Noctalia's own settings window
win over config files. Reset the bar settings there.
