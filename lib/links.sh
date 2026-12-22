# Shared by backup.sh, install.sh and the dotfiles command. Source it, don't run it.
# Works with bash 3.2, the version macOS comes with.

# Print every link in the home folder that points into the dotfiles repo, as
# "path relative to home<TAB>target". Only looks in the places the repo uses,
# as searching the whole home folder is slow on the iMac.
dotfiles_links() {
  local home=${1:-$HOME} dir link target
  {
    find "$home" -maxdepth 1 -type l 2>/dev/null
    for dir in .config .claude .local/bin .local/share/Thunar .ssh .agent-browser; do
      [ -d "$home/$dir" ] && [ ! -L "$home/$dir" ] || continue
      # Skip big app folders that never hold our links
      find "$home/$dir" -maxdepth 7 \( -name node_modules -o -name BraveSoftware \
        -o -name '*[Cc]ache*' -o -name workspaceStorage -o -name History \
        -o -name projects \) -prune -o -type l -print 2>/dev/null
    done
  } | sort -u | while IFS= read -r link; do
    target=$(readlink "$link")
    # The slash matters: it leaves out ~/.dotfiles itself, a link on the MacBook
    case $target in *dotfiles/*) printf '%s\t%s\n' "${link#"$home"/}" "$target" ;; esac
  done
}
