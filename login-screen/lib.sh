# Helpers shared by install.sh and uninstall.sh. The same file is in every module,
# so a module folder works on its own.
say() { printf '%s\n' "$*"; }
die() { printf '%s\n' "$*" >&2; exit 1; }

if [ "${scope:-home}" = system ]; then
  root=${DESTDIR:-}
  state=$root/var/lib/arch-linux-build/$name
  [ -n "$root" ] || [ "$(id -u)" = 0 ] || die "run this one with sudo, it changes files in /etc"
else
  [ "$(id -u)" != 0 ] || die "run this one without sudo, it changes your home folder"
  root=$HOME
  state=${XDG_STATE_HOME:-$HOME/.local/state}/arch-linux-build/$name
fi

hash_of() { sha256sum < "$1" | cut -d' ' -f1; }
recorded() { awk -v rel="$1" '{ h = $1; sub(/^[^ ]+ /, ""); if ($0 == rel) print h }' "$state/manifest"; }
record() {
  awk -v rel="$1" '{ line = $0; sub(/^[^ ]+ /, ""); if ($0 != rel) print line }' "$state/manifest" > "$state/manifest.new"
  printf '%s %s\n' "$2" "$1" >> "$state/manifest.new"
  mv "$state/manifest.new" "$state/manifest"
}

# Create missing folders and remember them, so uninstall removes only those.
make_dirs() {
  [ -d "$1" ] && return
  make_dirs "$(dirname "$1")"
  mkdir "$1"
  printf '%s\n' "$1" >> "$state/dirs"
}

# add_line FILE LINE TEXT: append LINE to FILE unless FILE already mentions TEXT.
add_line() {
  local created=
  if [ ! -e "$1" ]; then created=created; elif grep -qF -- "$3" "$1"; then return; fi
  if ! { printf '\n%s\n' "$2" >> "$1"; } 2>/dev/null; then
    say "could not edit $1, add this line yourself: $2"
    return
  fi
  printf '%s\t%s\t%s\n' "$1" "$2" "$created" >> "$state/lines"
  say "added to $1: $2"
}
remove_lines() {
  local file line created
  while IFS=$'\t' read -r file line created; do
    [ -w "$file" ] || continue
    if [ "$(tail -c $((${#line} + 2)) "$file"; echo .)" = $'\n'"$line"$'\n.' ]; then
      # Still the last thing in the file: cut off exactly what was added.
      truncate -s -$((${#line} + 2)) "$file"
    else
      grep -vxF -- "$line" "$file" > "$state/edit" || true
      cat "$state/edit" > "$file"
    fi
    if [ -n "$created" ] && ! grep -q '[^[:space:]]' "$file"; then rm -f "$file"; fi
    say "removed from $file: $line"
  done < "$state/lines"
}

# set_desktop KEY VALUE: change a GNOME interface setting and remember the old value.
set_desktop() {
  command -v gsettings >/dev/null || return 0
  touch "$state/gsettings"
  grep -q "^$1	" "$state/gsettings" ||
    printf '%s\t%s\t%s\n' "$1" "$(gsettings get org.gnome.desktop.interface "$1")" "$2" >> "$state/gsettings"
  gsettings set org.gnome.desktop.interface "$1" "$2"
}
restore_desktop() {
  [ -e "$state/gsettings" ] || return 0
  local key old new
  while IFS=$'\t' read -r key old new; do
    # Leave it alone if it was changed again after the install.
    [ "$(gsettings get org.gnome.desktop.interface "$key")" = "'$new'" ] || continue
    gsettings set org.gnome.desktop.interface "$key" "$old"
  done < "$state/gsettings"
}

# have_data KIND NAME: is a theme or icon theme installed? KIND is themes or icons.
have_data() {
  local dir dirs
  IFS=: read -ra dirs <<< "$HOME/.local/share:$HOME/.nix-profile/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
  for dir in "${dirs[@]}"; do [ ! -d "$dir/$1/$2" ] || return 0; done
  [ -d "$HOME/.$1/$2" ]
}

# Reload running programs, quietly skipping the ones that are not there.
reload_apps() {
  pkill -USR1 -x -u "$(id -u)" kitty 2>/dev/null || true
  if command -v noctalia >/dev/null; then noctalia msg config-reload >/dev/null 2>&1 || true; fi
}

# A module can replace any of these in module.sh.
declare -F after_install >/dev/null || after_install() { :; }
declare -F before_uninstall >/dev/null || before_uninstall() { :; }
declare -F after_uninstall >/dev/null || after_uninstall() { :; }
