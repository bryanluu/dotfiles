#!/usr/bin/env bash
# Try the hooks in common/shared/hooks with things they should allow and refuse
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
hooks=$PWD/common/shared/hooks failed=0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
expect() { # yes|no what-it-is exit-code
  local got=yes
  [ "$3" = 0 ] || got=no
  if [ "$got" = "$1" ]; then echo "ok    $2"; else echo "FAIL  $2 (allowed: $got, expected: $1)"; failed=1; fi
}

git init -q "$tmp/repo"
git -C "$tmp/repo" config remote.origin.url git@github.com:bryanluu/test.git
title() { # yes|no message
  printf '%s\n' "$2" > "$tmp/message"
  (cd "$tmp/repo" && "$hooks/commit-title" "$tmp/message" 2> /dev/null)
  expect "$1" "commit: ${2%%$'\n'*}" $?
}
title yes ':sparkles: Add a thing'
title yes ":memo: $(printf 'é%.0s' {1..43})" # exactly 50 characters, but 93 bytes
title no ":memo: $(printf 'x%.0s' {1..44})"
title no 'Add a thing'
title no ':not-a-gitmoji: Add a thing'
title no ':bug:Fix a thing'
title yes "Merge branch 'main' into $(printf 'x%.0s' {1..50})"
title yes 'fixup! Add a thing'
title yes $'# a comment\n:bug: Fix a thing\n\nA body, which can be as long as it likes, over 50 characters too'
touch "$tmp/repo/.git/CHERRY_PICK_HEAD"; title yes 'An old title, being copied'; rm "$tmp/repo/.git/CHERRY_PICK_HEAD"
git -C "$tmp/repo" config remote.origin.url https://github.com/someone-else/test.git
title yes "Someone else's project"

label='☁️ **Claude Code (Opus 5.6):**'
echo "$label Hi" > "$tmp/repo/labelled.md"; echo Hi > "$tmp/repo/plain.md"
git -C "$tmp/repo" config remote.origin.url git@github.com:bryanluu/test.git; git init -q "$tmp/other"
github() { # yes|no command [folder]
  jq -n --arg command "$2" --arg cwd "${3:-$tmp/repo}" '{tool_name: "Bash", cwd: $cwd, tool_input: {command: $command}}' | "$hooks/github-label" 2> /dev/null
  expect "$1" "github: ${2//$'\n'/ / }" $?
}
github no 'gh pr comment 1 --body "Hi"'
github yes "gh pr comment 1 --body \"$label Hi\""
github no 'gh pr comment 1 --body "🤖 Hi"'
github no 'cd x && gh issue comment 1 -b Hi'
github no $'gh pr \\\n  comment 1 -b Hi'
github no 'gh pr comment 1 --body-file plain.md'
github yes 'gh pr comment 1 --body-file labelled.md'
github yes "gh pr comment 1 -F $tmp/repo/labelled.md"
cp "$tmp/repo/labelled.md" "$tmp/home.md"
# shellcheck disable=SC2088 # the hook works out what it means
HOME=$tmp github yes 'gh pr comment 1 -F ~/home.md'
# shellcheck disable=SC2016 # it's meant to stay as it is
github no 'gh pr comment 1 --body-file "$X/labelled.md"'
github yes "gh pr comment 1 -F - <<'X'
$label Hi
X"
github no 'gh pr review 1 --request-changes -b "Fix it"'
github yes 'gh pr review 1 --approve'
github no 'gh pr close 1 --comment "Not needed"'
github yes 'gh pr close 1'
github no 'gh api repos/o/r/pulls/1/comments/2/replies -f body="Hi"'
github yes "gh api repos/o/r/pulls/1/comments/2/replies -f body=\"$label Hi\""
github yes 'gh api repos/o/r/pulls/1/comments'
github no 'gh pr comment 1 --body "🤖 **Claude Code (Opus 5.6):** Hi"' # the old icon
github yes 'gh pr comment 1 --body "☁ **Claude Code (Opus 5.6):** Hi"' # without the invisible character
github yes 'gh pr comment 1 --body "🏠 **OpenCode (Qwen 4):** Hi"'
github yes 'gh pr comment 1 --body "🏠 **Claude Code (Qwen 4):** Hi"' # the model counts, not the program
github no 'gh pr comment 1 --body "🏠 **Claude Code (Opus 5.6):** Hi"'
github no 'gh pr comment 1 --body "☁️ **OpenCode (qwen4:latest):** Hi"'
github no 'gh pr create --title x --body y'
github no 'gh pr create --title x --body y --label "🪶 XS"'
github no 'gh pr create --title "About 🏠 Local AI" --body y'
github yes 'gh pr create --title x --body y --label "☁️ Claude"'
github yes 'gh pr create --title x --body y --label "☁ Claude"'
github yes 'gh pr create --title x --body y -l "🏠 Local AI"'
github yes "gh pr create --title x --body y --label='🏠 Local AI'"
github yes 'gh pr create --label "🪶 XS,🏠 Local AI" --title x --body y'
github yes 'gh pr create --title x --label "🪶 XS" --label "☁️ Claude" --body y'
github yes $'gh pr create --title x \\\n  --label "🏠 Local AI" --body y'
github yes 'gh pr create --help'
github yes 'gh pr create -R someone-else/test --title x --body y' # their repo doesn't have my labels
github yes 'gh pr create --title x --body y' "$tmp/other"
github no 'gh pr create --repo bryanluu/test --title x --body y' "$tmp/other"
github yes 'gh pr edit 1 --add-label "🪶 XS"'
github yes 'git commit -m "About gh pr comment"'
github yes 'ls'
exit $failed
