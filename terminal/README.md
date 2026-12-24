# terminal

kitty, zsh, a compact starship prompt and a short fastfetch greeting.

- Tabs on top, splits, and a cursor that glides as you type
- Suggestions from your history, coloured commands, fuzzy search with Ctrl+R
- `z` jumps to folders you use often
- Aliases for git and pacman

It replaces these files, with backups: `~/.zshrc`, `~/.config/zsh-aliases.zsh`,
`~/.config/starship.toml`, `~/.config/kitty/kitty.conf`,
`~/.config/fastfetch/config.jsonc`. **If you keep your own things in `.zshrc`,
copy them back from the backup afterwards.** Your login shell is not changed.

## Needs

```sh
sudo pacman -Syu --needed kitty zsh starship ttf-jetbrains-mono-nerd
```

Optional, used only if present:

```sh
sudo pacman -S --needed zsh-autosuggestions zsh-syntax-highlighting \
  zsh-history-substring-search zsh-completions fzf fd zoxide eza bat fastfetch neovim
```

## kitty shortcuts

| Keys | Action |
|---|---|
| Ctrl+Shift+T | New tab in the same folder |
| Ctrl+Shift+Enter | Split side by side |
| Ctrl+Shift+D | Split top and bottom |
| Alt+Arrows | Move between splits |
| Ctrl+Shift+Z | Zoom one split |

## Use

```sh
./install.sh
./uninstall.sh
```

Shell history is kept in `~/.local/state/zsh/history` and is not removed on
uninstall. To stop the cursor gliding, delete the `cursor_trail` lines in
`kitty.conf`.
