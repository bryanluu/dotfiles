#!/usr/bin/env bash
# Set up this machine from the dotfiles, or bring it up to date. Safe to run again.
#
#   ./install.sh             link the settings, and install necessary programs that
#                            are missing (shows the list and asks first)
#   ./install.sh --dry-run   show what it would do, and change nothing
#   ./install.sh --extras    also offer bigger programs, such as Neovim and Ollama
#   ./install.sh --yes       install missing programs without asking
#   ./install.sh --links     only link the settings, and list missing programs
#   ./install.sh --machine NAME   use this folder instead of working it out
#
# It never overwrites your files: it makes a backup, then moves anything in the
# way into it. It never upgrades programs you already have.
set -euo pipefail

repo=$(cd "$(dirname "$0")" && pwd -P)
# shellcheck source=lib/links.sh
. "$repo/lib/links.sh"
# shellcheck source=lib/machines.sh
. "$repo/lib/machines.sh"
# shellcheck source=lib/paint.sh
. "$repo/lib/paint.sh"
# Homebrew isn't on the PATH over SSH
PATH=$PATH:/opt/homebrew/bin:/usr/local/bin

dry='' extras='' links_only='' yes='' machine=''
while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) dry=1 ;;
    --extras) extras=1 ;;
    --yes) yes=1 ;;
    --links) links_only=1 ;;
    --machine) machine=${2:-}; [ $# -gt 1 ] && shift ;;
    -h|--help) sed -n '2,/^set /p' "$0" | sed '$d; s/^# \{0,1\}//'; exit ;;
    *) echo "install.sh: unknown option: $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

die() { echo "install.sh: $*" >&2; exit 1; }
say() { printf '\n%s\n' "$*"; }
has() { command -v "$1" > /dev/null 2>&1; }

# ---- Which machine is this?
[ -n "$machine" ] || machine=$(this_machine)
[ -f "$repo/$machine/.stow-local-ignore" ] ||
  die "no folder for '$machine' that works with common/. Choose one with --machine NAME."
echo "Machine: $machine" | paint install

# ---- The settings look for the repo at ~/.dotfiles, so link it there if it's elsewhere
if [ ! -e ~/.dotfiles ] && [ ! -L ~/.dotfiles ]; then
  if [ -n "$dry" ]; then echo "It would link ~/.dotfiles to $repo"
  else ln -s "$repo" ~/.dotfiles; echo "Linked ~/.dotfiles to $repo"; fi | paint install
elif [ "$(cd ~/.dotfiles 2>/dev/null && pwd -P)" != "$repo" ]; then
  die "there is already a .dotfiles in your home folder, but it is not this copy ($repo). Run install.sh from there, or move it away first."
fi

# ---- Programs. Each line is "command to look for|package to install"
if [ "$(uname)" = Darwin ]; then manager=brew
elif has dnf; then manager=dnf
elif has apt-get; then manager=apt
else die "no supported package manager (Homebrew, dnf or apt)"; fi

every_machine='stow|stow
git|git
zsh|zsh
tmux|tmux
curl|curl
jq|jq'

# "necessary" is for this machine only. "bigger" is offered with --extras
case $manager in
  brew) # MacBook. It already has Vim
    necessary='asdf|asdf
direnv|direnv
fzf|fzf
gh|gh
thefuck|thefuck'
    bigger='fd|fd
nvim|neovim
ollama|ollama
rg|ripgrep' ;;
  dnf) # Main Framework
    necessary='fzf|fzf
gh|gh
shellcheck|ShellCheck
wl-copy|wl-clipboard'
    bigger='fd|fd-find
nvim|neovim
ollama|ollama
rg|ripgrep' ;;
  apt) # The iMac, which is too old and slow for the bigger ones
    necessary='keychain|keychain
notify-send|libnotify-bin
vim|vim
xcape|xcape
xsel|xsel'
    bigger='' ;;
esac
necessary="$every_machine
$necessary"

missing_from() { # list of "check|package" -> packages that aren't there
  local check package
  while IFS='|' read -r check package; do
    case $check in
      '') ;;
      # asdf can be a folder with its own loader instead of a command
      asdf) has asdf || [ -d ~/.asdf ] || echo "$package" ;;
      *) has "$check" || echo "$package" ;;
    esac
  done <<< "$1"
}

packages=$(missing_from "$necessary")
[ -n "$extras" ] && [ -n "$bigger" ] && packages=$(printf '%s\n%s' "$packages" "$(missing_from "$bigger")" | sed '/^$/d')

# Oh My Zsh and its add-ons come from GitHub: "folder|repo"
clones=''
want_clone() { [ -e "$1" ] || clones="$clones$1|$2
"; }
want_clone ~/.oh-my-zsh https://github.com/ohmyzsh/ohmyzsh.git
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
  [ -e ~/.oh-my-zsh/plugins/$plugin ] ||
    want_clone ~/.oh-my-zsh/custom/plugins/$plugin https://github.com/zsh-users/$plugin.git
done

install_programs() {
  local answer dir url
  [ -n "$packages$clones" ] || return 0
  {
    say "Missing programs:"
    [ -z "$packages" ] || printf '%s\n' "$packages" | sed "s/^/  /; s/\$/  ($manager)/"
    [ -z "$clones" ] || printf '%s' "$clones" | sed 's/^.*|/  /; s/$/  (GitHub)/'
  } | paint install
  [ -z "$dry" ] || return 0
  if [ -n "$links_only" ] || { [ -z "$yes" ] && [ ! -t 0 ]; }; then
    echo "Not installed. Run ./install.sh in a terminal on this machine to add them." | paint install
    return 0
  fi
  if [ -z "$yes" ]; then
    read -r -p "Install them now? [y/N] " answer
    case $answer in y|Y|yes) ;; *) echo "Skipped."; return 0 ;; esac
  fi
  if [ -n "$packages" ]; then
    # shellcheck disable=SC2086 # one word per package
    case $manager in
      brew) has brew || die "install Homebrew first: https://brew.sh"
            HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_UPGRADE=1 brew install $packages ;;
      dnf) sudo dnf install ${yes:+-y} $packages ;;
      apt) sudo apt-get install ${yes:+-y} --no-upgrade $packages ;;
    esac
  fi
  printf '%s' "$clones" | while IFS='|' read -r dir url; do
    git clone --depth 1 "$url" "$dir"
  done
}

# ---- Links
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# True if a folder on the way to $1 is itself one of our links
inside_our_link() {
  local parent
  parent=$(dirname "$1")
  while [ "$parent" != . ]; do
    if [ -L ~/"$parent" ]; then
      in_dotfiles "$(readlink ~/"$parent")" && return 0
    fi
    parent=$(dirname "$parent")
  done
  return 1
}

# Work out what's in the way, and which links Stow would add
check_links() {
  local path
  # A practice run in an empty folder gives the exact list of files Stow links
  mkdir -p "$tmp/practice"
  stow --no-folding -d "$repo" -t "$tmp/practice" common "$machine"
  : > "$tmp/in-the-way"; : > "$tmp/new"
  (cd "$tmp/practice" && find . -type l | sed 's|^\./||' | sort) > "$tmp/wanted"
  while IFS= read -r path; do
    if [ -e ~/"$path" ] && [ "$(real ~/"$path")" = "$(real "$tmp/practice/$path")" ]; then
      continue # already there
    fi
    echo "$path" >> "$tmp/new"
    inside_our_link "$path" && continue
    if [ -L ~/"$path" ]; then
      in_dotfiles "$(readlink ~/"$path")" && continue # Stow updates its own
    elif [ ! -e ~/"$path" ]; then
      continue
    fi
    echo "$path" >> "$tmp/in-the-way"
  done < "$tmp/wanted"
}
real() { realpath "$1" 2>/dev/null || true; }

dead_links() { # links into the repo whose file is gone
  dotfiles_links | cut -f1 | while IFS= read -r path; do
    [ -e ~/"$path" ] || echo "$path"
  done
}

link_settings() {
  local path backup
  if ! has stow; then
    say "Stow isn't installed yet, so the settings can't be linked."
    [ -n "$dry" ] && return 0
    return 1
  fi
  check_links
  dead_links > "$tmp/dead"
  # A dead link that's about to be replaced isn't worth mentioning twice
  grep -vxFf "$tmp/new" "$tmp/dead" > "$tmp/dead-only" || true

  if [ ! -s "$tmp/new" ] && [ ! -s "$tmp/dead-only" ]; then
    say "Settings: all $(wc -l < "$tmp/wanted" | tr -d ' ') links are up to date."
    return 0
  fi
  if [ -s "$tmp/new" ]; then say "Settings to link:"; sed 's/^/  /' "$tmp/new"; fi
  if [ -s "$tmp/in-the-way" ]; then say "In the way, to be moved into a backup:"; sed 's/^/  /' "$tmp/in-the-way"; fi
  if [ -s "$tmp/dead-only" ]; then say "Links to files no longer in the repo, to be removed:"; sed 's/^/  /' "$tmp/dead-only"; fi
  [ -z "$dry" ] || return 0

  backup=$(DOTFILES=$repo "$repo/backup.sh") || die "the backup failed, so nothing was changed"
  say "Backup: $backup"
  while IFS= read -r path; do
    mkdir -p "$backup/moved/$(dirname "$path")"
    mv ~/"$path" "$backup/moved/$path"
  done < "$tmp/in-the-way"
  # Make the folders first, so Stow links the files inside and not the whole
  # folder. Otherwise, other programs would save their files into the repo
  mkdir -p ~/.ssh
  while IFS= read -r path; do
    path=${path%%.workflow/*} # link a Mac workflow as one folder, or Automator can't open it
    inside_our_link "$path" || mkdir -p ~/"$(dirname "$path")"
  done < "$tmp/new"
  chmod 700 ~/.ssh
  stow -d "$repo" -t ~ common "$machine"
  dead_links | while IFS= read -r path; do rm ~/"$path"; done
  echo "Linked. To undo it: $backup/tools/backup.sh --restore $backup"
}

# Claude Code has one settings file per machine, and writes to it itself. So add the
# shared settings to it, and leave the rest alone. If both set something, shared wins
share_claude_settings() {
  local shared=$repo/common/shared/claude-settings.json mine=~/.claude/settings.json old=~/.local/state/dotfiles/claude-settings.before.json
  has jq || return 0
  if [ -s "$mine" ]; then
    if ! jq -s '.[0] * .[1]' "$mine" "$shared" > "$tmp/claude.json" 2>/dev/null; then
      say "Couldn't read $mine, so the shared Claude settings weren't added."; return 0
    fi
    [ "$(jq -S . "$mine")" != "$(jq -S . "$tmp/claude.json")" ] || return 0
  else
    cp "$shared" "$tmp/claude.json"
  fi
  if [ -n "$dry" ]; then say "It would add the shared Claude settings to $mine."; return 0; fi
  mkdir -p ~/.claude "$(dirname "$old")"
  [ ! -s "$mine" ] || cp "$mine" "$old"
  cat "$tmp/claude.json" > "$mine" # not mv, as it can be a link into the repo
  say "Added the shared Claude settings to $mine."
}

# Receive files sent with Tailscale. The Mac's Tailscale app does it by itself
start_receiving() {
  [ "$(uname)" = Linux ] && has tailscale && has systemctl || return 0
  systemctl --user show-environment > /dev/null 2>&1 || return 0 # not logged in, or in a container
  [ "$(systemctl --user is-enabled receive-files 2>/dev/null)" = enabled ] && return 0
  if [ -n "$dry" ]; then say "It would turn on receive-files, which saves files sent with Tailscale."; return 0; fi
  if systemctl --user daemon-reload && systemctl --user --quiet enable --now receive-files; then
    say "Turned on receive-files, which saves files sent with Tailscale to Downloads."
  else
    say "Couldn't turn on receive-files. Try: systemctl --user enable --now receive-files"
  fi
}

install_programs
{
  link_settings
  share_claude_settings
  start_receiving
  case ${SHELL:-} in
    */zsh) ;;
    *) has zsh && say "Your login shell isn't zsh. To change it: chsh -s $(command -v zsh)" ;;
  esac
  if [ -n "$dry" ]; then say "This was a dry run. Nothing was changed."; else say "Done. Open a new terminal, or run: exec zsh"; fi
} | paint install
