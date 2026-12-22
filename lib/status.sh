# Prints this machine's dotfiles status. Run by "dotfiles status", here or over
# SSH with links.sh in front, so it works even if that machine's copy is old.
# It only reads. $1 is the latest commit on GitHub's main, if known.
latest=${1:-}
cd ~/.dotfiles 2>/dev/null || { echo "  no dotfiles at ~/.dotfiles"; exit 1; }

branch=$(git symbolic-ref --short -q HEAD || echo "no branch")
problems=0
note() { problems=1; echo "  $*"; }

echo "  branch: $branch, last commit $(git log -1 --format='%h, %cd' --date=short)"
[ "$branch" = main ] || note "not on main"
if [ -z "$latest" ]; then
  note "couldn't reach GitHub, so this may be out of date"
elif ! git cat-file -e "$latest" 2>/dev/null; then
  note "behind main on GitHub"
else
  behind=$(git rev-list --count "HEAD..$latest")
  ahead=$(git rev-list --count "$latest..HEAD")
  [ "$behind" = 0 ] || note "commits behind main on GitHub: $behind"
  [ "$ahead" = 0 ] || note "commits that aren't in main on GitHub: $ahead"
fi

changes=$(git status --porcelain)
if [ -n "$changes" ]; then
  note "uncommitted changes:"
  printf '%s\n' "$changes" | sed 's/^/    /'
fi
stashes=$(git stash list | wc -l | tr -d ' ')
[ "$stashes" = 0 ] || echo "  stashes: $stashes"

broken=$(dotfiles_links | cut -f1 | while IFS= read -r link; do [ -e ~/"$link" ] || echo "    ~/$link"; done)
[ -z "$broken" ] || { note "broken links (./install.sh fixes these):"; printf '%s\n' "$broken"; }

[ "$problems" = 1 ] || echo "  all good"
