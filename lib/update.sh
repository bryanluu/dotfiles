# Brings this machine up to date with GitHub's main. Run by "dotfiles update",
# and by "dotfiles sync" over SSH. $1 is "apply" or "preview".
mode=${1:-preview}
github=https://github.com/bryanluu/dotfiles.git # HTTPS, as it never needs a key
cd ~/.dotfiles 2>/dev/null || { echo "no dotfiles at ~/.dotfiles"; exit 1; }

branch=$(git symbolic-ref --short -q HEAD || echo "no branch")
if [ "$branch" != main ]; then
  echo "Skipped: it's on $branch, not main."
  exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
  echo "Skipped: there are uncommitted changes. Commit or discard them first:"
  git status --short | sed 's/^/  /'
  exit 1
fi

git fetch -q "$github" +refs/heads/main:refs/remotes/origin/main || { echo "Couldn't reach GitHub."; exit 1; }
if ! git merge-base --is-ancestor HEAD origin/main; then
  if git merge-base --is-ancestor origin/main HEAD; then
    echo "Skipped: commits here that aren't on GitHub yet: $(git rev-list --count origin/main..HEAD). Push them first."
  else
    echo "Skipped: main here and on GitHub have both changed. Merge them by hand first."
  fi
  exit 1
fi

new=$(git rev-list --count HEAD..origin/main)
if [ "$new" != 0 ]; then
  echo "New commits: $new"
  git log --no-merges --format='  %h %s' HEAD..origin/main | head -20
fi

if [ "$mode" = preview ]; then
  # Links are checked against the version that's here now, not the new one
  [ "$new" = 0 ] || { echo "It would add these, then run ./install.sh."; exit 0; }
  [ -x ./install.sh ] || { echo "Up to date, but it has no install.sh yet."; exit 0; }
  ./install.sh --dry-run < /dev/null
  exit
fi

[ "$new" = 0 ] || git merge -q --ff-only origin/main || exit 1
# With no terminal, as over SSH, this links the settings and lists missing programs
if [ -t 0 ]; then ./install.sh; else ./install.sh < /dev/null; fi || exit 1
