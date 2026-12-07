#!/usr/bin/env bash
# usage: research-preflight.sh <root> <folder> — checks a research's request.md, in <folder>,
# against the form of roles/RESEARCHER.md and the current tree, before its audit: each section of
# the form there, no <…> of the form left, a hypothesis written, and each backticked
# `path:line[-line]` (a bare `:line` takes the path cited before it): the file there and that
# long. Prints one `problem:` line per fault and exits 1, or one `ok:` line and exits 0.
set -u
usage='usage: research-preflight.sh <root> <folder>'
[ $# -eq 2 ] || { echo "$usage" >&2; exit 2; }
root=$(cd "$1" && pwd) || exit 2
request="$(cd "$2" && pwd)/request.md" || exit 2
[ -f "$request" ] || { echo "no $request" >&2; exit 2; }
role="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)/roles/RESEARCHER.md"
[ -f "$role" ] || { echo "no $role" >&2; exit 2; }
cd "$root" || exit 2
form=$(awk '/^````markdown$/ {on = 1; next} /^````$/ {on = 0} on' "$role")
problems=0
problem() { echo "problem: $*"; problems=$((problems + 1)); }

while IFS= read -r section; do
  grep -qxF "$section" "$request" || problem "no section \"$section\""
done < <(grep '^## ' <<<"$form")
while IFS= read -r placeholder; do
  line=$(grep -nF -m1 "$placeholder" "$request" | cut -d: -f1)
  [ -z "$line" ] || problem "request.md:$line still holds $placeholder"
done < <(grep -o '<[^<>]*>' <<<"$form" | sort -u)
awk '/^## /{on = ($0 == "## Hypothesis to attack")} on && !/^## / && NF {found = 1} END {exit !found}' "$request" ||
  problem 'nothing under "## Hypothesis to attack"'

citations=0 file=""
while IFS=: read -r at token; do
  token=${token//\`/}
  case "$token" in *//*) continue;; esac
  if [[ $token =~ ^([^[:space:]:]+):([0-9]+)(-([0-9]+))?$ ]]; then
    file=${BASH_REMATCH[1]}
  elif [[ $token =~ ^():([0-9]+)(-([0-9]+))?$ ]] && [ -n "$file" ]; then
    :
  else
    continue
  fi
  last=${BASH_REMATCH[4]:-${BASH_REMATCH[2]}}
  citations=$((citations + 1))
  if [ ! -f "$file" ]; then problem "request.md:$at cites $file, which is not there"
  elif [ "$last" -gt "$(wc -l < "$file")" ]; then problem "request.md:$at cites $file:$last, past its $(wc -l < "$file") lines"
  fi
done < <(grep -on '`[^`]*`' "$request")

[ "$problems" -eq 0 ] || exit 1
echo "ok: the form's sections, a hypothesis, $citations citations of a file and line"
