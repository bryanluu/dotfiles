#!/usr/bin/env bash
# Try backup-files with a fake restic and a fake MacBook: only being offline gives code 75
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
exit $failed
