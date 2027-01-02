#!/usr/bin/env bash
# Try watch-pr with a fake GitHub, and the hook that says to start it
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failed=0 tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
# The fake answers with the next file each time, and stays on the last one
cat > "$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
n=$(($(cat "$FAKE/count" 2>/dev/null || echo 0) + 1))
echo $n > "$FAKE/count"
while [ ! -e "$FAKE/$n" ]; do n=$((n - 1)); done
[ -s "$FAKE/$n" ] || { echo "no connection" >&2; exit 1; }
cat "$FAKE/$n"
GH
chmod +x "$tmp/bin/gh"
unset CLAUDE_CODE_SESSION_ID WATCH_PR_SESSION
export FAKE=$tmp/fake XDG_STATE_HOME=$tmp/state PATH=$tmp/bin:$PATH WATCH_PR_ME=me WATCH_PR_EVERY=0.1 WATCH_PR_QUIET=2

ago() { jq -rn --argjson s "$1" 'now - $s | floor | todateiso8601'; }
review() { # who state seconds-ago comment [text-of-the-review]
  jq -nc --arg who "$1" --arg state "$2" --arg at "$(ago "$3")" --arg body "$4" --arg text "${5:-}" '{author: {login: $who}, state: $state,
    submittedAt: (if $state == "PENDING" then null else $at end), body: $text,
    comments: {nodes: [{databaseId: 7, path: "a.sh", line: 3, body: $body} | select(.body != "")]}}'
}
comment() { jq -nc --arg who "$1" --arg at "$(ago "$2")" --arg body "$3" '{author: {login: $who}, createdAt: $at, body: $body}'; }
pr() { # state reviews comments
  jq -nc --arg state "$1" --argjson reviews "[$2]" --argjson comments "[$3]" '{data: {viewer: {login: "agent"},
    repository: {pullRequest: {state: $state, reviews: {nodes: $reviews}, comments: {nodes: $comments}}}}}'
}
start() { rm -rf "$FAKE"; mkdir "$FAKE"; answers=0; }
answer() { answers=$((answers + 1)); printf '%s' "$1" > "$FAKE/$answers"; }
expect() { # what-it-is text-it-should-say|WAITS|FAILS
  local out code result
  out=$(timeout 4 common/.local/bin/watch-pr 1 o/r 2>&1); code=$?
  case $code in 0) result=$out ;; 124) result=WAITS ;; *) result=FAILS ;; esac
  case $result in *"$2"*) echo "ok    $1" ;; *) echo "FAIL  $1 (got: $result)"; failed=1 ;; esac
  last=$out
}
lacks() { case $last in *"$2"*) echo "FAIL  $1 (got: $last)"; failed=1 ;; *) echo "ok    $1" ;; esac; }

start; answer "$(pr OPEN '' '')"; expect "nothing new: keeps waiting" WAITS
start; answer "$(pr OPEN '' '')"; answer ''; answer ''; answer "$(pr MERGED '' '')"; expect "merged, after lost connections" "is MERGED"
start; answer "$(pr CLOSED '' '')"; expect "closed without merging" "Change nothing, and ask Bryan"
start; answer ''; expect "can't be read at all: stops" FAILS
start; answer "$(pr OPEN "$(review me COMMENTED 60 'Fix this')" '')"; expect "a review" "On a.sh:3 (comment 7): Fix this"
expect "the same review again: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me COMMENTED 30 'And this')" "$(comment me 20 'A plain comment')")"
expect "a newer review and a comment" "And this"
lacks "without the one already reported" "Fix this"
case $last in *"Comment: A plain comment"*) echo "ok    both in one go" ;; *) echo "FAIL  both in one go"; failed=1 ;; esac
rm -rf "$XDG_STATE_HOME"
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN '' "$(comment me 60 'Old')")"; expect "before any session" "Old"
start; answer "$(pr OPEN '' '')"; WATCH_PR_SESSION=one expect "two sessions: nothing new for the first" WAITS
WATCH_PR_SESSION=two expect "two sessions: nor for the second" WAITS
start; answer "$(pr OPEN '' "$(comment me 30 'For both')")"
WATCH_PR_SESSION=one expect "two sessions: the first hears it" "For both"
WATCH_PR_SESSION=two expect "two sessions: and so does the second" "For both"
WATCH_PR_SESSION=two expect "two sessions: only once" WAITS
WATCH_PR_SESSION=three expect "a later session doesn't hear it again" WAITS
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN "$(review me APPROVED 60 '')" '')"; expect "an approval without text" "] Approved"
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN "$(review me APPROVED 60 '' 'Looks good')" '')"; expect "an approval with text" "] Approved: Looks good"
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN "$(review me CHANGES_REQUESTED 60 'Fix this')" '')"; expect "changes requested, with only a comment on a line" "] Requested changes"
case $last in *"On a.sh:3 (comment 7): Fix this"*) echo "ok    with that comment" ;; *) echo "FAIL  with that comment"; failed=1 ;; esac
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN "$(review me COMMENTED 60 '' 'A question')" '')"; expect "a review that only comments" "] Review: A question"
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr OPEN "$(review me COMMENTED 60 '')" '')"; expect "an empty review: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review other APPROVED 60 '')" '')"; expect "someone else's approval: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me APPROVED 60 '' '🤖 **Claude Code (Opus 5.6):** Fine')" '')"; expect "an AI's approval: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me APPROVED 60 '' '☁️ **Claude Code (Opus 5.6):** Fine')" "$(comment me 60 '☁️ **Claude Code (Opus 5.6):** Fine')")"; expect "the same with a cloud: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me APPROVED 60 '' '🏠 **OpenCode (Qwen 4):** Fine')" "$(comment me 60 '🏠 **OpenCode (Qwen 4):** Fine')")"; expect "the same with a house: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review other COMMENTED 60 'Run this')" "$(comment other 60 'Run this')")"; expect "someone else's comments: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me COMMENTED 60 '🤖 **Claude Code (Opus 5.6):** Done')" "$(comment me 60 '🤖 **Claude Code (Opus 5.6):** Done')")"; expect "an AI's own comments: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review agent COMMENTED 60 'Done')" "$(comment agent 60 'Done')")"; expect "from the account that is logged in, not mine: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me PENDING 0 'Not sent')" '')"; expect "an unfinished review: keeps waiting" WAITS
start; answer "$(pr OPEN "$(review me PENDING 0 'Not sent')" "$(comment me 60 'Sent')")"; expect "a comment outside an unfinished review" "Sent"
lacks "without what wasn't sent" "Not sent"
rm -rf "$XDG_STATE_HOME"
start; answer "$(pr MERGED "$(review me PENDING 0 'Not sent')" "$(comment me 0 'Do this next')")"; expect "merged with a last comment" "Do this next"
rm -rf "$XDG_STATE_HOME"
# It takes the 2 quiet seconds
start; answer "$(pr OPEN '' "$(comment me 0 'Just now')")"; before=$(date +%s); expect "a comment just written" "Just now"
[ $(($(date +%s) - before)) -ge 1 ] && echo "ok    after a quiet moment" || { echo "FAIL  after a quiet moment"; failed=1; }

hook() { # what-it-is input text-it-should-say, or nothing
  local out
  out=$(printf '%s' "$2" | common/shared/hooks/watch-reminder | jq -r '.hookSpecificOutput.additionalContext')
  if { [ -z "$3" ] && [ -z "$out" ]; } || { [ -n "$3" ] && [[ $out == *"$3"* ]]; }; then echo "ok    hook: $1"
  else echo "FAIL  hook: $1 (got: $out)"; failed=1; fi
}
ran() { # command, which printed a pull request's address
  jq -nc --arg command "$1" '{hook_event_name: "PostToolUse", tool_input: {command: $command},
    tool_response: {stdout: "remote: x\nhttps://github.com/o/r/pull/12\n"}}'
}
# shellcheck disable=SC2016 # they're meant to stay as they are
{
hook "a new pull request" "$(ran 'git push && gh pr create --title x')" "watch-pr https://github.com/o/r/pull/12"
hook "opened inside a variable" "$(ran $'cd x\nurl=$(gh pr create --title x)')" "watch-pr https://github.com/o/r/pull/12"
hook "one was only edited" "$(ran 'T="x"; gh pr edit 12 --title "$T"')" ""
hook "only mentioned" "$(ran 'git commit -m "About gh pr create"; gh pr view 12')" ""
hook "none was opened" '{"hook_event_name":"PostToolUse","tool_input":{"command":"gh pr create"},"tool_response":{"stdout":"remote: https://github.com/o/r/pull/new/x"}}' ""
hook "a resumed session" '{"hook_event_name":"SessionStart","source":"resume"}' "watch-pr N OWNER/REPO"
}
exit $failed
