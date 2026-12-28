#!/usr/bin/env bash
# Link every domains/<domain>/<name> into skills/<name> and ~/.claude/skills/<name>.
# Agents only discover skills one level deep. Links are generated per machine, not committed:
# symlinks on Linux/macOS, junctions on Windows (no admin or Developer Mode needed).
# Run after cloning, and after a pull that adds, moves or removes a skill.
set -euo pipefail
cd "$(dirname "$0")"
root=$(pwd -P)

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) windows=1 ;;
  *) windows= ;;
esac

make_link() { # target link
  if [ -n "$windows" ]; then
    MSYS2_ARG_CONV_EXCL='*' cmd /c mklink /J "$(cygpath -w "$2")" "$(cygpath -w "$1")" >/dev/null
  else
    ln -s "$1" "$2"
  fi
}

link_all() { # destination directory
  local dest=$1 link target d name count=0
  mkdir -p "$dest"
  # Remove only links that point into this repo; leave everything else alone.
  for link in "$dest"/*; do
    [ -L "$link" ] || continue
    target=$(readlink "$link")
    case "$target" in
      "$root"/domains/*|../domains/*) rm "$link" ;;
    esac
  done
  for d in "$root"/domains/*/*/; do
    d=${d%/}
    name=${d##*/}
    [ -f "$d/SKILL.md" ] || { echo "skip $d (no SKILL.md)" >&2; continue; }
    if [ -e "$dest/$name" ] || [ -L "$dest/$name" ]; then
      echo "skip $dest/$name (already exists, not managed by this repo)" >&2
      continue
    fi
    make_link "$d" "$dest/$name"
    count=$((count + 1))
  done
  echo "Linked $count skills into $dest"
}

dups=$(for d in domains/*/*/; do basename "$d"; done | sort | uniq -d)
[ -z "$dups" ] || { echo "Duplicate skill names: $dups" >&2; exit 1; }

link_all "$root/skills"

claude="$HOME/.claude/skills"
if [ -d "$claude" ] && [ "$(cd "$claude" && pwd -P)" = "$root/skills" ]; then
  echo "$claude already points to $root/skills"
else
  link_all "$claude"
fi
