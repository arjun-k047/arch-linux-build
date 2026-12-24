#!/bin/bash
# Install this module. Files it replaces are backed up and come back on uninstall.
# Usage: ./install.sh [--dry-run] [--force]
#   --dry-run  show what would change, change nothing
#   --force    also replace files you edited since the last install
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
. "$here/module.sh"
. "$here/lib.sh"

dry= force=
for arg in "$@"; do
  case $arg in
    --dry-run) dry=1 ;;
    --force) force=1 ;;
    *) sed -n '3,5s/^# //p' "$0"; exit 2 ;;
  esac
done

for other in ${conflicts:-}; do
  [ ! -e "$(dirname "$state")/$other/manifest" ] || die "uninstall $other first, it styles the same things"
done
for cmd in ${needs:-}; do
  command -v "$cmd" >/dev/null || say "note: $cmd is not installed, see README.md"
done

if [ -n "$dry" ]; then
  while IFS= read -r -d '' src; do
    rel=${src#"$here/files/"}
    if [ -e "$root/$rel" ]; then say "would replace $root/$rel (with a backup)"; else say "would add $root/$rel"; fi
  done < <(find "$here/files" -type f -print0 | sort -z)
  exit
fi

mkdir -p "$state/backup"
touch "$state/manifest" "$state/dirs" "$state/lines"
while IFS= read -r -d '' src; do
  rel=${src#"$here/files/"} dest=$root/${src#"$here/files/"}
  old=$(recorded "$rel")
  if [ -z "$old" ]; then
    if [ -e "$dest" ] || [ -L "$dest" ]; then
      mkdir -p "$(dirname "$state/backup/$rel")"
      cp -a "$dest" "$state/backup/$rel"
    fi
  elif [ -e "$dest" ] && [ "$(hash_of "$dest")" != "$old" ] && [ -z "$force" ]; then
    say "kept your edited $dest (--force replaces it)"
    continue
  fi
  make_dirs "$(dirname "$dest")"
  rm -f "$dest"
  install -m "$(stat -c %a "$src")" "$src" "$dest"
  record "$rel" "$(hash_of "$dest")"
  say "installed $dest"
done < <(find "$here/files" -type f -print0 | sort -z)
after_install
say "$name: done"
