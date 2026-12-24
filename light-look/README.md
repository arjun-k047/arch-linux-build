# light-look

A macOS-style look for niri, Noctalia and kitty. It is called "light" for its
feel: the colours are dark grey with blue accents.

## What it changes

| File | Effect |
|---|---|
| `~/.config/niri/light-look.kdl` | Blue focus ring, rounded corners, blur, cursor, animations |
| `~/.config/noctalia/60-light-look.toml` | Slim full-width bar, clock in the middle, see-through dock, wallpaper |
| `~/.config/noctalia/palettes/LightLook.json` | The grey and blue palette, also usable by itself in Noctalia |
| `~/.local/share/wallpapers/light-look-waves.png` | The wallpaper |
| `~/.config/kitty/light-look.conf` | Terminal colours and font |
| `~/.config/fontconfig/conf.d/60-light-look.conf` | Default fonts for all apps |

It also adds one line to your `niri/config.kdl` and `kitty/kitty.conf` to load
those files, and sets the GTK theme, icon and cursor theme if they are installed.
Uninstalling reverses all of it.

## Optional packages

The look works without these, but is closer to the original with them.

| For | Arch package |
|---|---|
| GTK theme `WhiteSur-Dark` | `whitesur-gtk-theme-git` (AUR) |
| Icons `WhiteSur-dark` | `whitesur-icon-theme` (AUR) |
| Cursor `macOS` | `apple_cursor` (AUR) |
| Terminal font | `nerd-fonts-sf-mono` (AUR), or `ttf-jetbrains-mono-nerd` |
| Interface font | SF Pro from [Apple](https://developer.apple.com/fonts/), or `inter-font` |

Install the themes first, then run `./install.sh`. If you add them later, run it
again.

## Use

```sh
./install.sh
./uninstall.sh
```

**The bar, dock or wallpaper did not change?** Settings saved from Noctalia's own settings window
win over config files. Reset them there, and pick the wallpaper once by hand. If you do not use
Noctalia, its file is simply ignored.
