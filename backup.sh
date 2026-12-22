#!/usr/bin/env bash
# Back up this machine's dotfiles and the settings they touch, or put them back.
#
#   ./backup.sh                  make a backup, and print the folder it's in
#   ./backup.sh --list           list backups
#   ./backup.sh --restore DIR    put a backup back (asks first; --yes skips that)
#
# Backups stay on this machine, in ~/.local/state/dotfiles/backups, readable
# only by you. Private SSH keys are never copied. Restoring never deletes: it
# moves whatever is in the way into the backup's replaced-... folder.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
# shellcheck source=lib/links.sh
. "$here/lib/links.sh"
backups=${DOTFILES_BACKUPS:-$HOME/.local/state/dotfiles/backups}

# Settings worth keeping even when they aren't links into the repo
settings=(
  .zshrc .zshenv .zprofile .vimrc .tmux.conf .gitconfig .gitignore .wezterm.lua
  .config/git .config/nvim .config/zsh .config/autostart .config/mimeapps.list
  .config/containers/systemd .config/systemd/user .config/dotfiles
  .config/Code/User/settings.json .config/Code/User/keybindings.json .config/Code/User/tasks.json
  .claude/CLAUDE.md .claude/settings.json .claude/commands .claude/imac.md
  .ssh/config .ssh/known_hosts .ssh/authorized_keys
  .agent-browser/config.json .local/share/Thunar/sendto
)

die() { echo "backup.sh: $*" >&2; exit 1; }

find_repo() {
  if [ -n "${DOTFILES:-}" ]; then echo "$DOTFILES"
  elif [ -e "$here/.git" ]; then echo "$here"
  else echo "$HOME/.dotfiles"; fi
}

# True if a parent folder of $1 is already on the list ($2), or is itself a link
covered() {
  local parent
  parent=$(dirname "$1")
  while [ "$parent" != . ]; do
    [ -L "$HOME/$parent" ] && return 0
    grep -qxF "$parent" "$2" && return 0
    parent=$(dirname "$parent")
  done
  return 1
}

make_backup() {
  local repo dir path
  repo=$(cd "$(find_repo)" 2>/dev/null && pwd -P) || die "can't find the dotfiles repo"
  dir=$backups/$(date +%Y-%m-%d-%H%M%S)
  umask 077
  mkdir -p "$dir/tools/lib"

  dotfiles_links > "$dir/links.txt"
  : > "$dir/files.txt"
  for path in "${settings[@]}"; do
    if [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ]; then
      covered "$path" "$dir/files.txt" || echo "$path" >> "$dir/files.txt"
    fi
  done
  cut -f1 "$dir/links.txt" | while IFS= read -r path; do
    grep -qxF "$path" "$dir/files.txt" && continue
    covered "$path" "$dir/files.txt" || echo "$path" >> "$dir/files.txt"
  done

  # Links are saved as links. What they point to is in repo.tar.gz, which has
  # everything: all branches, stashes and uncommitted changes.
  tar -czf "$dir/home.tar.gz" -C "$HOME" -T "$dir/files.txt"
  tar -czf "$dir/repo.tar.gz" -C "$repo" .
  printf 'machine=%s\nrepo=%s\ncommit=%s\n' "$(hostname)" "$repo" \
    "$(git -C "$repo" rev-parse HEAD)" > "$dir/info.txt"
  cp "$here/backup.sh" "$dir/tools/"
  cp "$here/lib/links.sh" "$dir/tools/lib/"

  # Read both archives back, so a bad backup is noticed now and not later
  tar -tzf "$dir/home.tar.gz" > /dev/null
  # (not grep -q: it stops reading early, which makes tar fail)
  tar -tzf "$dir/repo.tar.gz" | grep '^\./\.git/HEAD$' > /dev/null || die "the copy of the repo is incomplete: $dir"
  echo "$dir"
}

restore_backup() {
  local dir=$1 yes=$2 repo aside path now answer
  dir=$(cd "$dir" 2>/dev/null && pwd -P) || die "no such backup: $1"
  [ -f "$dir/info.txt" ] || die "not a backup folder: $dir"
  repo=$(sed -n 's/^repo=//p' "$dir/info.txt")
  repo=${DOTFILES:-$repo}
  echo "This puts back $(wc -l < "$dir/files.txt" | tr -d ' ') settings files and folders, and the repo at $repo."
  echo "From: $(sed -n 's/^machine=//p' "$dir/info.txt"), $(basename "$dir")"
  if [ "$yes" != yes ]; then
    read -r -p "Continue? [y/N] " answer
    case $answer in y|Y|yes) ;; *) echo "Nothing changed."; return 1 ;; esac
  fi

  aside=$dir/replaced-$(date +%Y-%m-%d-%H%M%S)
  now=$aside/links-before.txt
  mkdir -p "$aside/home"
  dotfiles_links > "$now"

  # The repo first, as the links point into it
  [ -e "$repo" ] && mv "$repo" "$aside/repo"
  mkdir -p "$repo"
  tar -xzf "$dir/repo.tar.gz" -C "$repo"

  # Links made since the backup, then everything the backup will write
  { cut -f1 "$now"; cat "$dir/files.txt"; } | while IFS= read -r path; do
    [ -e "$HOME/$path" ] || [ -L "$HOME/$path" ] || continue
    mkdir -p "$aside/home/$(dirname "$path")"
    mv "$HOME/$path" "$aside/home/$path"
  done
  tar -xzf "$dir/home.tar.gz" -C "$HOME"
  echo "Restored. What was there before is in $aside"
}

case ${1:-} in
  "") make_backup ;;
  --list) ls -1 "$backups" 2>/dev/null || echo "No backups yet." ;;
  --restore)
    [ -n "${2:-}" ] || die "which one? See ./backup.sh --list"
    target=$2
    [ -d "$target" ] || target=$backups/$2
    if [ "${3:-}" = --yes ]; then restore_backup "$target" yes; else restore_backup "$target" no; fi ;;
  -h|--help) sed -n '2,/^set /p' "$0" | sed '$d; s/^# \{0,1\}//' ;;
  *) die "unknown option: $1 (try --help)" ;;
esac
