#!/bin/bash
# Turn a basic Arch Linux install into this desktop: install the packages, then the
# niri-base, terminal and look modules. Shows everything and asks before it starts.
# Usage: ./setup.sh [light|emerald] [--dry-run] [--no-aur] [--yes]
#   --dry-run  show the plan and stop
#   --no-aur   skip the optional AUR themes
#   --yes      do not ask (pacman and the AUR helper will not ask either)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

look=light dry= aur=1 yes=
for arg in "$@"; do
  case $arg in
    light|emerald) look=$arg ;;
    --dry-run) dry=1 ;;
    --no-aur) aur= ;;
    --yes) yes=1 ;;
    *) sed -n '4,7s/^# //p' "$0"; exit 2 ;;
  esac
done
die() { printf '%s\n' "$*" >&2; exit 1; }
ask() { [ -n "$yes" ] && return; local answer; read -rp "$1 [y/N] " answer; [[ $answer == [yY]* ]]; }

command -v pacman >/dev/null || die "This script is for Arch Linux. On other systems, install the packages yourself and use the modules one by one."
[ "$(id -u)" != 0 ] || die "Run this as your normal user, not root. It asks for sudo when needed."
command -v sudo >/dev/null || die "sudo is missing. Install it and allow your user to use it first."

packages=(
  # desktop
  niri noctalia xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk
  polkit gtk3 xdg-utils nautilus
  # sound
  pipewire pipewire-pulse wireplumber
  # terminal
  kitty zsh starship fastfetch zsh-autosuggestions zsh-syntax-highlighting
  zsh-history-substring-search zsh-completions fzf fd zoxide eza bat neovim
  # fonts
  ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji
)
aur_packages=()
if [ "$look" = light ]; then
  aur_packages=(whitesur-gtk-theme-git whitesur-icon-theme apple_cursor nerd-fonts-sf-mono)
else
  packages+=(adw-gtk-theme tela-circle-icon-theme-green)
fi
mapfile -t missing < <(pacman -T "${packages[@]}" || true)
mapfile -t aur_missing < <([ ${#aur_packages[@]} = 0 ] || pacman -T "${aur_packages[@]}" || true)
helper=$(command -v paru || command -v yay || true)

echo "Look: $look"
echo
echo "- Update the whole system, and install from the Arch repos:"
echo "   ${missing[*]:-nothing, all packages are there}" | fold -sw 78
if [ -n "$aur" ] && [ ${#aur_missing[@]} -gt 0 ]; then
  echo "- Optional themes from the AUR: ${aur_missing[*]}" | fold -sw 78
  [ -n "$helper" ] || echo "   No AUR helper found, so these are skipped. The look works without them."
fi
echo "- Copy the settings of niri-base, terminal and $look-look to your home folder."
echo "   Files they replace are backed up, and ./uninstall.sh in each folder puts them back."
echo
[ -z "$dry" ] || exit 0
ask "Go ahead?" || die "Nothing was changed."

confirm=(); [ -z "$yes" ] || confirm=(--noconfirm)
sudo pacman -Syu --needed "${confirm[@]}" "${packages[@]}"

if [ -n "$aur" ] && [ -n "$helper" ] && [ ${#aur_missing[@]} -gt 0 ]; then
  echo
  echo "AUR packages are made by the community. Read what $(basename "$helper") shows you."
  if ask "Install the AUR themes?"; then
    "$helper" -S --needed "${confirm[@]}" "${aur_missing[@]}" ||
      echo "Some AUR packages failed. The look works without them."
  fi
fi

for module in niri-base terminal "$look-look"; do
  echo
  "./$module/install.sh"
done
niri validate

cat <<END

Done. Log out, log in on a text console and start the desktop with: niri-session
Win+Return opens a terminal, Win+Space the launcher, Win+Shift+/ shows all keys.
END
