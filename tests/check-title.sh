#!/usr/bin/env bash
# Is a pull request's title short enough, with the number GitHub adds when merging?
# Usage: check-title.sh "TITLE" NUMBER
cd "$(dirname "$0")/.." || exit 1
# shellcheck source=lib/title.sh
. lib/title.sh
length=$(title_length "$1 (#$2)")
echo "$length of $title_limit characters: $1 (#$2)"
[ "$length" -le "$title_limit" ] || { echo "Too long. Shorten the title, and this runs again." >&2; exit 1; }
