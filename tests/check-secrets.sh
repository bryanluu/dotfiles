#!/usr/bin/env bash
# Look for private keys, tokens and private notes in every commit, as the repo is
# public. A simple net, not a guarantee.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failed=0

patterns='-----BEGIN [A-Z ]*PRIVATE KEY'
patterns="$patterns|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{50}"
patterns="$patterns|sk-(ant|proj)-[A-Za-z0-9_-]{20}|AKIA[0-9A-Z]{16}|xox[abpr]-[0-9A-Za-z-]{10}"
patterns="$patterns|tskey-[a-z]+-[A-Za-z0-9]{8}|BW_SESSION=[\"']?[A-Za-z0-9+/]{20}"
patterns="$patterns|ntfy\.sh/[0-9a-f]{20}"
# Every line ever added, with the commit it came from
found=$(git log --all --format='commit %h' -p | grep -aE "^commit [0-9a-f]+$|^[+].*($patterns)" |
  grep -B1 '^+' | grep '^commit' | sort -u)
if [ -n "$found" ]; then
  # Name the commits, but don't print the secrets into a public log
  echo "FAIL  these commits look like they contain a secret:"; printf '%s\n' "$found"; failed=1
fi

private=$(git log --all --format= --name-only --diff-filter=A | sort -u |
  grep -E '(^|/)(imac\.md|id_(rsa|dsa|ecdsa|ed25519)|authorized_keys|known_hosts|\.env|.*\.private\..*)$')
if [ -n "$private" ]; then echo "FAIL  private files were committed:"; printf '%s\n' "$private"; failed=1; fi

[ $failed = 1 ] || echo "ok    no secrets found in $(git rev-list --all --count) commits"
exit $failed
