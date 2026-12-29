#!/usr/bin/env bash
# Install on a brand new machine, then check it. This changes the machine it runs
# on, so it only runs on GitHub's throwaway ones.
# usage: check-install.sh MACHINE
set -euo pipefail
[ "${GITHUB_ACTIONS:-}" = true ] || { echo "Only for GitHub's checks: it installs programs." >&2; exit 1; }
machine=$1
export HOME; HOME=$(cd ~ && pwd -P) # in Fedora's container, GitHub changes it
fail() { echo "FAIL  $*"; exit 1; }
ok() { echo "ok    $*"; }

sudo git config --system --add safe.directory '*' # GitHub's copy belongs to another user
printf '# in the way\n' > ~/.tmux.conf

[ "$(uname)" = Darwin ] || ! command -v apt-get > /dev/null || sudo apt-get update -qq
./install.sh --machine "$machine" --dry-run
{ [ -L ~/.zshrc ] || [ -L ~/.dotfiles ]; } && fail "the dry run changed something"
./install.sh --machine "$machine" --yes

[ "$(cd ~/.dotfiles && pwd -P)" = "$(pwd -P)" ] || fail "the repo wasn't linked to ~/.dotfiles"
ok "the repo is linked to ~/.dotfiles"
[ -z "$(stow -nv . 2>&1 | grep '^LINK')" ] || fail "stow . in the main folder would link things"
ok "stow . in the main folder does nothing"

# shellcheck source=../lib/links.sh
. lib/links.sh
broken=$(dotfiles_links | cut -f1 | while IFS= read -r link; do [ -e ~/"$link" ] || echo "$link"; done)
[ -z "$broken" ] || fail "broken links: $broken"
ok "$(dotfiles_links | wc -l | tr -d ' ') links, none broken"
grep -q 'in the way' ~/.local/state/dotfiles/backups/*/moved/.tmux.conf || fail "the file in the way wasn't kept"
ok "a file in the way was kept"

again=$(./install.sh --machine "$machine" --links)
printf '%s' "$again" | grep 'up to date' > /dev/null || fail "running it again wasn't a no-op"
ok "running it again changes nothing"

errors=$(zsh -ic 'command -v term-copy dotfiles notify > /dev/null || echo "commands missing"; [[ -n $EDITOR ]] || echo "no EDITOR"' 2>&1 < /dev/null | grep -iE 'missing|no such file|not found|no EDITOR|error' || true)
[ -z "$errors" ] || fail "a new shell says: $errors"
ok "a new shell starts without errors"
[ "$(git config alias.co)" = checkout ] || fail "Git doesn't have the shared settings"
ok "Git has the shared settings"

backup=$(find ~/.local/state/dotfiles/backups -mindepth 1 -maxdepth 1 | head -1)
[ -d "$backup" ] || fail "no backup"
ok "it made a backup"

if [ "$machine" = main_framework ]; then
  # Only listed, as the extras take several GB
  ./install.sh --machine "$machine" --extras --dry-run | grep '@opencode/cli' > /dev/null || fail "OpenCode isn't one of the extras"
  ok "OpenCode is one of the extras"
fi
