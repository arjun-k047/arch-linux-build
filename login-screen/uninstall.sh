#!/bin/bash
# Remove this module and put back the files it replaced.
# Files you edited since installing are left alone.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
. "$here/module.sh"
. "$here/lib.sh"
[ -e "$state/manifest" ] || die "$name is not installed"

before_uninstall
remove_lines
kept=
while read -r hash rel; do
  dest=$root/$rel
  if [ -e "$dest" ] && [ "$(hash_of "$dest")" != "$hash" ]; then
    say "kept your edited $dest"
    [ ! -e "$state/backup/$rel" ] || say "  the original is in $state/backup/$rel"
    kept=1
    continue
  fi
  rm -f "$dest"
  if [ -e "$state/backup/$rel" ] || [ -L "$state/backup/$rel" ]; then
    mkdir -p "$(dirname "$dest")"
    mv "$state/backup/$rel" "$dest"
    say "restored $dest"
  else
    say "removed $dest"
  fi
done < "$state/manifest"
sort -r "$state/dirs" | while IFS= read -r dir; do rmdir "$dir" 2>/dev/null || true; done
after_uninstall
if [ -n "$kept" ]; then
  mv "$state/manifest" "$state/manifest.old"
else
  rm -rf "$state"
fi
say "$name: removed"
