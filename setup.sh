#!/bin/bash
# Turn a basic Arch Linux install into this desktop: packages, graphics driver,
# network, login screen, and the settings of niri-base, terminal and a look.
# Shows the plan and asks everything first, then runs on its own.
# Usage: ./setup.sh [light|emerald] [options]
#   --dry-run    show the plan and stop
#   --yes        answer yes to every question
#   --no-driver  leave the graphics driver alone
#   --no-login   keep the text login
#   --no-aur     skip the macOS-style themes, which come from the AUR
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

look=light dry= yes= driver=1 login=1 aur=1
for arg in "$@"; do
  case $arg in
    light|emerald) look=$arg ;;
    --dry-run) dry=1 ;;
    --yes) yes=1 ;;
    --no-driver) driver= ;;
    --no-login) login= ;;
    --no-aur) aur= ;;
    *) sed -n '5,10s/^# //p' "$0"; exit 2 ;;
  esac
done

die() { printf '%s\n' "$*" >&2; exit 1; }
step() { printf '\n== %s\n' "$*"; }
plan() { printf '%s\n' "$*" | fold -sw 78 | sed 's/ *$//; 1s/^/- /; 2,$s/^/  /'; }
ask() {
  [ -z "$yes" ] || return 0
  local answer
  read -rp "$1 [y/N] " answer || return 1
  [[ $answer == [yY]* ]]
}
missing() { [ $# = 0 ] || pacman -T "$@" || true; }
enabled() { systemctl is-enabled --quiet "$1" 2>/dev/null; }

command -v pacman >/dev/null || die "This script is for Arch Linux. On other systems, install the packages yourself and use the modules one by one."
[ "$(id -u)" != 0 ] || die "Run this as your normal user, not root. It asks for sudo when needed."
command -v sudo >/dev/null || die "sudo is missing. Install it and allow your user to use it first."

notes=()

# ---- What to install

packages=(
  # desktop
  niri noctalia xwayland-satellite xdg-desktop-portal-gnome xdg-desktop-portal-gtk
  polkit gtk3 xdg-utils nautilus upower
  # sound
  pipewire pipewire-pulse wireplumber
  # terminal
  kitty zsh starship fastfetch zsh-autosuggestions zsh-syntax-highlighting
  zsh-history-substring-search zsh-completions fzf fd zoxide eza bat neovim
  # fonts
  ttf-jetbrains-mono-nerd inter-font noto-fonts noto-fonts-emoji
)
themes=()
if [ "$look" = light ]; then
  themes=(whitesur-gtk-theme-git whitesur-icon-theme apple_cursor nerd-fonts-sf-mono)
else
  packages+=(adw-gtk-theme tela-circle-icon-theme-green)
fi

# Graphics: read the vendor and model of every display adapter from the kernel.
gpus=() drivers=() nvidia=
for device in /sys/bus/pci/devices/*; do
  [[ $(cat "$device/class" 2>/dev/null) == 0x03* ]] || continue
  model=$(cat "$device/device")
  case $(cat "$device/vendor") in
    0x8086) gpus+=(Intel); drivers+=(mesa vulkan-intel intel-media-driver) ;;
    0x1002) gpus+=(AMD); drivers+=(mesa vulkan-radeon) ;;
    0x10de)
      gpus+=(NVIDIA)
      if pacman -T NVIDIA-MODULE >/dev/null; then
        :  # a driver is already there
      elif ((model >= 0x1e00)); then
        nvidia=1
      else
        notes+=("Your NVIDIA card is too old for the current driver, so none was installed. See https://wiki.archlinux.org/title/NVIDIA")
      fi ;;
    *) gpus+=(other); drivers+=(mesa) ;;
  esac
done
if [ -n "$nvidia" ]; then
  drivers+=(nvidia-open-dkms nvidia-utils)
  for kernel in /usr/lib/modules/*/pkgbase; do
    [ -e "$kernel" ] && drivers+=("$(cat "$kernel")-headers")
  done
fi
[ -n "$driver" ] || { drivers=(); nvidia=; }

# Network: add NetworkManager only if nothing else manages the connection.
network=
if enabled NetworkManager; then
  :
elif enabled systemd-networkd || enabled iwd || enabled dhcpcd || enabled connman; then
  notes+=("Your network setup was left alone. The Wi-Fi menu in the bar needs NetworkManager.")
else
  network=1
  packages+=(networkmanager)
fi
bluetooth=
if compgen -G '/sys/class/bluetooth/*' >/dev/null && ! enabled bluetooth; then
  bluetooth=1
  packages+=(bluez bluez-utils)
fi

# Login screen: never replace one that is already there.
if [ -n "$login" ] && [ -L /etc/systemd/system/display-manager.service ]; then
  login=
  [ -e /var/lib/arch-linux-build/login-screen ] ||
    notes+=("You already have a login screen, so it was kept. Choose niri there.")
fi

mapfile -t need < <(missing "${packages[@]}")
mapfile -t need_drivers < <(missing "${drivers[@]}" | sort -u)
mapfile -t need_themes < <([ -z "$aur" ] || missing "${themes[@]}")
helper=$(command -v paru || command -v yay || true)

# ---- Show the plan and ask

echo "This will set up the $look look:"
echo
plan "Update the whole system."
if [ ${#need[@]} -gt 0 ]; then plan "Install: ${need[*]}"; else plan "All desktop packages are already installed."; fi
if [ ${#need_drivers[@]} -gt 0 ]; then plan "Graphics driver for ${gpus[*]}: ${need_drivers[*]}"; fi
if [ ${#need_themes[@]} -gt 0 ]; then
  plan "Themes from the AUR: ${need_themes[*]}"
  [ -n "$helper" ] || plan "The AUR helper paru, built from source."
  plan "The AUR part can take 15 minutes or more."
fi
[ -z "$network" ] || plan "Turn on NetworkManager at the next boot."
[ -z "$bluetooth" ] || plan "Turn on Bluetooth at the next boot."
[ -z "$login" ] || plan "Add a graphical login screen at the next boot."
plan "Copy the settings of niri-base, terminal and $look-look to your home folder. Files they replace are backed up, and uninstall.sh in each folder puts them back."
echo
[ -z "$dry" ] || { [ ${#notes[@]} = 0 ] || printf 'Note: %s\n' "${notes[@]}"; exit 0; }

ask "Go ahead?" || die "Nothing was changed."
if [ ${#need_drivers[@]} -gt 0 ] && ! ask "Install the graphics driver too?"; then need_drivers=(); nvidia=; fi
if [ -n "$login" ] && ! ask "Add the login screen?"; then login=; fi
if [ ${#need_themes[@]} -gt 0 ]; then
  echo "AUR packages are made by the community, not checked by Arch."
  ask "Install the AUR themes?" || need_themes=()
fi

# ---- Do it

sudo -v
# Keep sudo alive during long builds, and stop when this script ends.
while sleep 50 && kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null || true; done &
keepalive=$!
work=$(mktemp -d)
trap 'kill $keepalive 2>/dev/null || true; rm -rf "$work"' EXIT

step "Updating the system and installing packages"
[ -z "$login" ] || need+=(greetd noctalia-greeter)
sudo pacman -Syu --needed --noconfirm "${need[@]}" "${need_drivers[@]}"

if [ -n "$nvidia" ]; then
  if command -v mkinitcpio >/dev/null; then
    step "Rebuilding the boot image, so the NVIDIA driver loads first"
    sudo mkinitcpio -P || notes+=("mkinitcpio reported a problem. Read its output above before you restart.")
  else
    notes+=("Rebuild your initramfs before you restart, so the NVIDIA driver loads first.")
  fi
  if [[ $(dkms status 2>/dev/null) != *nvidia*installed* ]]; then
    notes+=("The NVIDIA driver was not built for your kernel. Check: dkms status")
  fi
fi

[ -z "$network" ] || sudo systemctl enable NetworkManager.service
[ -z "$bluetooth" ] || sudo systemctl enable bluetooth.service

if [ ${#need_themes[@]} -gt 0 ]; then
  step "Installing the AUR themes"
  export TERM=${TERM:-linux}  # the WhiteSur build stops without a terminal type
  if [ -z "$helper" ]; then
    if sudo pacman -S --needed --noconfirm base-devel git &&
      git clone -q https://aur.archlinux.org/paru.git "$work/paru" &&
      (cd "$work/paru" && makepkg -sirc --noconfirm); then
      helper=$(command -v paru)
    fi
  fi
  options=(-S --needed)
  if [ -n "$yes" ]; then
    options+=(--noconfirm)
    [ "${helper##*/}" != paru ] || options+=(--skipreview)
  fi
  if [ -z "$helper" ] || ! "$helper" "${options[@]}" "${need_themes[@]}"; then
    notes+=("Some AUR themes were not installed. The look works without them.")
  fi
fi

step "Copying the settings"
for module in niri-base terminal "$look-look"; do
  "./$module/install.sh"
done
[ -z "$login" ] || sudo ./login-screen/install.sh
niri validate

step "Done"
[ ${#notes[@]} = 0 ] || printf 'Note: %s\n' "${notes[@]}"
if [ -L /etc/systemd/system/display-manager.service ]; then
  echo "Restart, then log in."
else
  echo "Restart, log in on the text screen and run: niri-session"
fi
echo "Super+Return opens a terminal, Super+Space the launcher, Super+Shift+/ shows all keys."
