# Brings this machine up to date with GitHub's main. Run by "dotfiles update",
# and by "dotfiles sync" over SSH. $1 is "apply" or "preview".
mode=${1:-preview}
github=https://github.com/bryanluu/dotfiles.git # HTTPS, as it never needs a key
cd ~/.dotfiles 2>/dev/null || { echo "no dotfiles at ~/.dotfiles"; exit 1; }

# Prints what's new. Fails if this machine can't be updated
whats_new() {
  local branch new
  branch=$(git symbolic-ref --short -q HEAD || echo "no branch")
  if [ "$branch" != main ]; then
    echo "Skipped: it's on $branch, not main."
    return 1
  fi
  if [ -n "$(git status --porcelain)" ]; then
    echo "Skipped: there are uncommitted changes. Commit or discard them first:"
    git status --short | sed 's/^/  /'
    return 1
  fi

  git fetch -q "$github" +refs/heads/main:refs/remotes/origin/main || { echo "Couldn't reach GitHub."; return 1; }
  if ! git merge-base --is-ancestor HEAD origin/main; then
    if git merge-base --is-ancestor origin/main HEAD; then
      echo "Skipped: commits here that aren't on GitHub yet: $(git rev-list --count origin/main..HEAD). Push them first."
    else
      echo "Skipped: main here and on GitHub have both changed. Merge them by hand first."
    fi
    return 1
  fi

  new=$(git rev-list --count HEAD..origin/main)
  if [ "$new" != 0 ]; then
    echo "New commits: $new"
    git log --no-merges --format='  %h %s' HEAD..origin/main | head -20
  fi
}
set -o pipefail
whats_new | paint install || exit 1
new=$(git rev-list --count HEAD..origin/main)

if [ "$mode" = preview ]; then
  # Links are checked against the version that's here now, not the new one
  [ "$new" = 0 ] || { echo "It would add these, then run ./install.sh." | paint install; exit 0; }
  [ -x ./install.sh ] || { echo "Up to date, but it has no install.sh yet." | paint install; exit 0; }
  ./install.sh --dry-run < /dev/null
  exit
fi

# Over SSH, Homebrew's tmux isn't on the PATH
PATH=$PATH:/opt/homebrew/bin:/usr/local/bin
tmux_is_running() { tmux list-sessions > /dev/null 2>&1 < /dev/null; }

# Every setting and key a tmux started now would have, as tmux commands. It asks a
# separate, temporary tmux
fresh_tmux() { # a name for it
  local tmux="tmux -S $settings/$1.socket"
  $tmux -f ~/.tmux.conf new-session -d 'sleep 60' || return
  $tmux show-options -s | sed 's/^/set-option -s /'
  $tmux show-options -g | sed 's/^/set-option -g /'
  $tmux show-options -gw | sed 's/^/set-option -gw /'
  { $tmux show-hooks -g; $tmux show-hooks -gw; } | sed 's/^/set-hook -g /'
  # The spaces that line up the columns can change, so leave them out
  $tmux list-keys | sed -E 's/^bind-key +(-r +)?-T +([^ ]+) +([^ ]+) +/bind-key \1-T \2 \3 /; s/^bind-key -r +/bind-key -r /'
  $tmux kill-server
} < /dev/null 2> /dev/null

# Commands that undo what the old settings had and the new ones don't. tmux's own
# defaults come back. Anything set by hand in the running tmux stays
undo_old_tmux() { # old new
  grep -vxFf "$2" "$1" | awk '
    /^set-/ { sub(/\[.*/, "", $3); print $1, $2 "u", $3 }
    /^bind-key/ { i = $2 == "-r" ? 4 : 3; print "unbind-key -T", $i, $(i + 1) }' | sort -u
  grep -vxFf "$1" "$2" | grep '^bind-key' || true
}

before=$(git rev-parse HEAD)
settings=$(mktemp -d)
trap 'rm -rf "$settings"' EXIT
if ! git diff --quiet HEAD origin/main -- '*tmux.conf' && tmux_is_running; then fresh_tmux old > "$settings/old"; fi

[ "$new" = 0 ] || git merge -q --ff-only origin/main || exit 1
# With no terminal, as over SSH, this links the settings and lists missing programs
code=0
if [ -t 0 ]; then ./install.sh; else ./install.sh < /dev/null; fi || code=1

# tmux only reads its settings when it starts, so if they changed, have it read them again
if ! git diff --quiet "$before" HEAD -- '*tmux.conf' && tmux_is_running; then
  fresh_tmux new > "$settings/new"
  if [ -s "$settings/old" ] && [ -s "$settings/new" ]; then undo_old_tmux "$settings/old" "$settings/new" > "$settings/undo"
  else : > "$settings/undo"; fi
  if errors=$({ tmux source-file "$settings/undo" && tmux source-file ~/.tmux.conf; } 2>&1 < /dev/null); then echo "Reloaded tmux's settings"
  else printf "Couldn't reload tmux's settings:\n%s\n" "$errors" | sed '2,$s/^/  /'; fi | paint install
fi
exit $code
