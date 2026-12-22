#!/usr/bin/env bash
# Look for mistakes in every script and settings file. Needs shellcheck, zsh and tmux.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
failed=0
check() { # name command...
  local name=$1 out
  shift
  if out=$("$@" 2>&1); then echo "ok    $name"; else echo "FAIL  $name"; printf '%s\n' "$out" | sed 's/^/      /'; failed=1; fi
}

while IFS= read -r file; do
  case $file in framework_laptop/*) continue ;; esac # no longer looked after
  case $file in
    *.zshrc|*.zshenv|common/shared/zshrc) check "$file" zsh -n "$file"; continue ;;
    lib/*.sh) check "$file" shellcheck -S warning -s bash -e SC2034 "$file"; continue ;;
  esac
  case $(head -1 "$file" 2>/dev/null | tr -d '\0') in
    '#!'*bash*|'#!/bin/sh'*) check "$file" shellcheck -S warning -x "$file" ;;
  esac
done < <(git ls-files)

check common/shared/gitconfig git config --file common/shared/gitconfig --list
# On its own server, so it can't touch a tmux that's running
check common/shared/tmux.conf bash -c '
  tmux -L dotfiles-check -f /dev/null new-session -d "sleep 5" &&
  tmux -L dotfiles-check source-file common/shared/tmux.conf; code=$?
  tmux -L dotfiles-check kill-server; exit $code'
exit $failed
