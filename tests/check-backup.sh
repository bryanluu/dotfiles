#!/usr/bin/env bash
# Try backup-files with a fake restic and a fake MacBook: only being offline gives code 75.
# Then try copying OpenCode's chats, with a made-up database
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failed=0 tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/home"
cat > "$tmp/bin/restic" <<'RESTIC'
#!/usr/bin/env bash
case " $* " in *" backup "*) exit "$BACKUP_CODE" ;; *" forget "*) exit "$FORGET_CODE" ;; esac
RESTIC
cat > "$tmp/bin/ssh" <<'SSH'
#!/usr/bin/env bash
[ -n "$SSH_SAYS" ] || exit 0
echo "$SSH_SAYS" >&2
exit 255
SSH
chmod +x "$tmp/bin/"*
unset RESTIC_REPOSITORY RESTIC_PASSWORD_FILE BACKUP_HOST
export HOME=$tmp/home PATH=$tmp/bin:$PATH
last=$HOME/.local/state/backup-files/last-backup

expect() { # what-it-is code saved|unsaved backup-code forget-code [what-ssh-says]
  local code saved=unsaved
  rm -f "$last"
  BACKUP_CODE=$4 FORGET_CODE=$5 SSH_SAYS=${6:-} main_framework/.local/bin/backup-files > /dev/null 2>&1; code=$?
  [ ! -s "$last" ] || saved=saved
  if [ "$code $saved" = "$2 $3" ]; then echo "ok    $1"; else echo "FAIL  $1 (got: $code, $saved)"; failed=1; fi
}

timeout='ssh: connect to host macbook-pro port 22: Connection timed out'
expect "it works" 0 saved 0 0
expect "a few files couldn't be read" 0 saved 3 0
expect "offline" 75 unsaved 1 0 "$timeout"
expect "offline, and its name isn't found" 75 unsaved 1 0 'ssh: Could not resolve hostname macbook-pro: Name or service not known'
expect "offline halfway, after the backup itself" 75 saved 0 1 "$timeout"
expect "wrong password for the backups" 12 unsaved 12 0
expect "damaged backups" 1 saved 0 1
expect "the MacBook refuses the key" 1 unsaved 1 0 'me@macbook-pro: Permission denied (publickey).'
expect "the MacBook's SSH is off" 1 unsaved 1 0 'ssh: connect to host macbook-pro port 22: Connection refused'

chats=$HOME/.local/share/opencode/opencode.db copy=$HOME/.local/state/opencode-chats/opencode.db
check() { # what-it-is command...
  local what=$1; shift
  if "$@"; then echo "ok    $what"; else echo "FAIL  $what"; failed=1; fi
}
chats_in() { python3 -c 'import sqlite3, sys; print(sqlite3.connect(sys.argv[1]).execute("SELECT count(*) FROM chat").fetchone()[0])' "$1"; }
has() { [ "$(chats_in "$copy")" = "$1" ]; }
check "no OpenCode, so no copy" [ ! -e "$copy" ]

# Like a session: keep the database open, with its newest chats still in the -wal file, and keep writing
mkdir -p "$(dirname "$chats")"
python3 - "$chats" "$tmp/ready" <<'PYTHON' &
import pathlib, sqlite3, sys, time
db = sqlite3.connect(sys.argv[1], isolation_level=None)
db.execute("PRAGMA journal_mode=WAL")
db.execute("PRAGMA wal_autocheckpoint=0")
db.execute("CREATE TABLE chat (text)")
db.execute("CREATE TABLE other (text)")
db.executemany("INSERT INTO chat VALUES (?)", [("hi",)] * 50)
pathlib.Path(sys.argv[2]).touch()
while True:
    db.execute("INSERT INTO other VALUES (?)", ("x" * 5000,))
    time.sleep(0.001)
PYTHON
writer=$!
for _ in {1..100}; do [ ! -e "$tmp/ready" ] || break; sleep 0.1; done
expect "OpenCode is writing" 0 saved 0 0
check "the copy has every chat" has 50
check "the copy is one file, only for me" [ "$(cd "$(dirname "$copy")" && stat -c '%n %a' -- *)" = "opencode.db 600" ]
kill "$writer"; wait "$writer" 2> /dev/null

rm -f "$chats"-*
echo "not a database, and long enough to look at" > "$chats"
expect "the chats can't be copied, but the rest is backed up" 1 saved 0 0
check "the last good copy is still there" has 50
expect "the chats can't be copied, and offline" 75 unsaved 1 0 "$timeout"
exit $failed
