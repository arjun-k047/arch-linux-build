#!/bin/bash
# Download this project and start setup.sh. Options are passed on to setup.sh.
#   bash <(curl -fsSL https://raw.githubusercontent.com/arjun-k047/arch-linux-build/main/get.sh)
# The project goes to ~/arch-linux-build. Set BUILD_DIR to use another folder.
set -euo pipefail

main() {
  local url=https://github.com/arjun-k047/arch-linux-build.git
  local dir=${BUILD_DIR:-$HOME/arch-linux-build}
  command -v pacman >/dev/null || { echo "This is for Arch Linux." >&2; exit 1; }
  [ "$(id -u)" != 0 ] || { echo "Run this as your normal user, not root." >&2; exit 1; }
  if ! command -v git >/dev/null; then
    echo "git is needed to download the project. This also updates the system."
    sudo pacman -Syu --needed git
  fi
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull --ff-only
  elif [ -e "$dir" ]; then
    echo "$dir already exists and is not this project. Move it, or set BUILD_DIR." >&2
    exit 1
  else
    git clone "$url" "$dir"
  fi
  exec "$dir/setup.sh" "$@"
}
main "$@"
