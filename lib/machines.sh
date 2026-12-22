# Shared by install.sh and the dotfiles command. Source it, don't run it.

# This machine's folder in the repo: its name, with _ instead of -
this_machine() {
  if [ "$(uname)" = Darwin ]; then echo macbook_pro
  else hostname | cut -d. -f1 | tr 'A-Z-' 'a-z_'; fi
}

# Every machine that uses common/, one folder name per line. On Tailscale they
# have the same names, with - instead of _
all_machines() { # repo
  local file
  for file in "$1"/*/.stow-local-ignore; do
    basename "$(dirname "$file")"
  done | grep -vx common
}
