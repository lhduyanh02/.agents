#!/usr/bin/env bash
# Rebuild the flat index skills/<name> -> ../domains/<domain>/<name>.
# Agents only discover skills one level deep, so run this after adding or moving a skill.
set -euo pipefail
cd "$(dirname "$0")"
dups=$(find domains -mindepth 2 -maxdepth 2 -type d -printf '%f\n' | sort | uniq -d)
[ -z "$dups" ] || { echo "Duplicate skill names: $dups" >&2; exit 1; }
mkdir -p skills
find skills -mindepth 1 -maxdepth 1 -type l -delete
for d in domains/*/*/; do
  d=${d%/}
  [ -f "$d/SKILL.md" ] || { echo "skip $d (no SKILL.md)" >&2; continue; }
  ln -s "../$d" "skills/${d##*/}"
done
echo "Linked $(find skills -maxdepth 1 -type l | wc -l) skills"
