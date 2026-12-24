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

before=$(git rev-parse HEAD)
[ "$new" = 0 ] || git merge -q --ff-only origin/main || exit 1
# With no terminal, as over SSH, this links the settings and lists missing programs
code=0
if [ -t 0 ]; then ./install.sh; else ./install.sh < /dev/null; fi || code=1

# tmux only reads its settings when it starts, so if they changed, have it read them again.
# Over SSH, Homebrew's tmux isn't on the PATH
PATH=$PATH:/opt/homebrew/bin:/usr/local/bin
if ! git diff --quiet "$before" HEAD -- '*tmux.conf' && tmux list-sessions > /dev/null 2>&1 < /dev/null; then
  if errors=$(tmux source-file ~/.tmux.conf 2>&1 < /dev/null); then echo "Reloaded tmux's settings"
  else printf "Couldn't reload tmux's settings:\n%s\n" "$errors" | sed '2,$s/^/  /'; fi | paint install
fi
exit $code
