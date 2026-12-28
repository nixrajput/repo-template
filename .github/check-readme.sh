#!/usr/bin/env bash
# Checks README.md: Contents matches the headings, each link inside the page has a heading, and the references match.
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C

# The README without HTML comments and fenced code blocks, where a "#" is no heading.
# shellcheck disable=SC2016 # nothing in the awk program may expand
prose=$(awk '
  fence != "" { if (index($1, fence) == 1) fence = ""; next }
  comment { end = index($0, "-->"); if (!end) next; $0 = substr($0, end + 3); comment = 0 }
  {
    while (start = index($0, "<!--")) {
      rest = substr($0, start + 4); $0 = substr($0, 1, start - 1); end = index(rest, "-->")
      if (!end) { comment = 1; break }
      $0 = $0 substr(rest, end + 3)
    }
  }
  match($0, /^ *(````*|~~~~*)/) { fence = substr($0, 1, RLENGTH); sub(/^ */, "", fence); next }
  { sub(/[ \t\r]+$/, ""); print }
' README.md)

# Every heading as "level [text](#anchor)".
# shortcut: the anchor drops non-ASCII letters, which GitHub keeps. Change this when a heading needs one.
all=$(awk '/^##* / {
  level = index($0, " ") - 1; text = substr($0, level + 2)
  anchor = tolower(text); gsub(/[^a-z0-9 _-]/, "", anchor); gsub(/ /, "-", anchor)
  if (count = seen[anchor]++) anchor = anchor "-" count
  print level " [" text "](#" anchor ")"
}' <<<"$prose")
title=$(awk 'sub(/^1 /, "") { print; exit }' <<<"$all")
headings=$(sed -n 's/^[2-6] //p' <<<"$all")
contents=$(awk '/^##* / { inside = tolower($0) ~ /^## (table of )?contents$/; next } inside && sub(/^ *[-*] /, "")' <<<"$prose")
# Contents can list the title as its first entry.
if [ -n "$title" ] && [ "${contents%%$'\n'*}" = "$title" ]; then headings=$title$'\n'$headings; fi

# shellcheck disable=SC2001,SC2016 # sed removes inline code, and nothing in it may expand
text=$(sed 's/`[^`]*`//g' <<<"$prose")
anchors=$(sed 's/.*](#/#/; s/)$//' <<<"$all")
links=$({ grep -oE '\]\(#[^)]*\)' <<<"$text" || true; } | sed 's/^](//; s/)$//' | sort -u)
dead=$(grep -vxF -e "$anchors" <<<"$links" || true)

# A reference is used as [text][name] and defined as [name]: url.
used=$({ grep -oE '\]\[[^]]+\]' <<<"$text" || true; } | sed 's/^..//; s/.$//' | sort -u)
defined=$(sed -nE 's/^\[([^]^][^]]*)\]: .*/\1/p' <<<"$prose" | sort -u)

status=0
if ! found=$(diff <(echo "$headings") <(echo "$contents")); then
  printf 'README.md: Contents and the headings differ. "<" is a heading, ">" is a Contents entry.\n%s\n' "$found" >&2
  status=1
fi
if [ -n "$dead" ]; then
  printf 'README.md: these links inside the page have no heading:\n%s\n' "$dead" >&2
  status=1
fi
if ! found=$(diff <(echo "$used") <(echo "$defined")); then
  printf 'README.md: link references differ. "<" is used but not defined, ">" is defined but not used.\n%s\n' "$found" >&2
  status=1
fi
exit $status
