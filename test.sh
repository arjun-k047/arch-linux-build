#!/bin/bash
# Install and remove every module in a temporary folder, and check that everything
# is put back. Your own files and settings are not touched.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
modules=()
for dir in */module.sh; do modules+=("${dir%/module.sh}"); done

for m in "${modules[@]}"; do
  for f in lib.sh install.sh uninstall.sh; do
    cmp "${modules[0]}/$f" "$m/$f" || { echo "FAIL $m/$f differs from the other modules"; exit 1; }
  done
  [ -s "$m/README.md" ] || { echo "FAIL $m has no README.md"; exit 1; }
done

# Runs a module script with a temporary home and no access to the live desktop.
run() {
  local home=$1 script=$2; shift 2
  env -i PATH="$PATH" HOME="$home" DESTDIR="$home" GSETTINGS_BACKEND=memory \
    XDG_RUNTIME_DIR="$tmp" bash "$script" "$@" > "$tmp/log" 2>&1 || { cat "$tmp/log"; return 1; }
}
snapshot() { (cd "$1" && find . -printf '%y %m %p %l\n' | sort; find "$1" -type f -print0 | sort -z | xargs -0 -r sha256sum); }

for m in "${modules[@]}"; do
  for case in empty existing; do
    home=$tmp/$m-$case
    mkdir -p "$home/.local/state" "$home/var/lib"
    if [ $case = existing ]; then
      mkdir -p "$home/.config/niri" "$home/.config/kitty"
      printf '// mine\n\nlayout {}\n' > "$home/.config/niri/config.kdl"
      printf '# mine\nfont_size 11' > "$home/.config/kitty/kitty.conf"
      while IFS= read -r -d '' src; do
        rel=${src#"$m/files/"}
        [ ! -e "$home/$rel" ] || continue
        mkdir -p "$(dirname "$home/$rel")"
        echo "old $rel" > "$home/$rel"
      done < <(find "$m/files" -type f -print0)
    fi
    snapshot "$home" > "$tmp/before"
    run "$home" "$m/install.sh"
    run "$home" "$m/install.sh"    # a second run must be harmless
    while IFS= read -r -d '' src; do
      cmp "$src" "$home/${src#"$m/files/"}"
    done < <(find "$m/files" -type f -print0)
    run "$home" "$m/uninstall.sh"
    rm -rf "$home/.cache" "$home/.local/state/zsh"
    rmdir "$home/.local/state/arch-linux-build" "$home/var/lib/arch-linux-build" 2>/dev/null || true
    snapshot "$home" > "$tmp/after"
    diff "$tmp/before" "$tmp/after" || { echo "FAIL $m ($case home) left changes behind"; exit 1; }
  done
  echo "ok   $m"
done

# An edited file must survive both a second install and an uninstall.
home=$tmp/edited; mkdir -p "$home"
run "$home" noctalia-bar/install.sh
echo '# edited' >> "$home/.config/noctalia/50-bar.toml"
run "$home" noctalia-bar/install.sh
run "$home" noctalia-bar/uninstall.sh
grep -q '# edited' "$home/.config/noctalia/50-bar.toml" || { echo 'FAIL an edited file was lost'; exit 1; }
echo 'ok   edited files are kept'

# The two looks must refuse to be installed together.
home=$tmp/both; mkdir -p "$home"
run "$home" light-look/install.sh
if run "$home" emerald-look/install.sh >/dev/null; then echo 'FAIL both looks were installed'; exit 1; fi
echo 'ok   looks do not mix'
