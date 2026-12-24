# Short reports for the phone, for "dotfiles summary". Sourced by the dotfiles
# command, after ask_every_machine has run the health check. They go through ntfy.sh,
# a public service, so only send what "dotfiles health" says, never logs or file names.
# shellcheck disable=SC2154 # $repo and $tmp come from the dotfiles command

nickname() { # machine -> the name in its tmux bar
  sed -n 's/^set -g @name "\(.*\)"/\1/p' "$repo/$1/.tmux.conf"
}

answered() { [ "$(cat "$tmp/$1.code")" = 0 ]; } # machine

# The first line is the title, the rest is the text
health_report() {
  local machine name problems updates count=0 body=''
  for machine in $(all_machines "$repo"); do
    name=$(nickname "$machine")
    if ! answered "$machine"; then
      # A computer that's off isn't a problem
      body="$body
$name:$(explain_ssh_error "$tmp/$machine.err" | head -1 | sed 's/^ */ /; s/\. .*//')"
      continue
    fi
    updates=$(sed -n 's/^  updates waiting: //p' "$tmp/$machine.out")
    problems=$(sed -n 's/^! /- /p' "$tmp/$machine.out")
    if [ -n "$problems" ]; then
      count=$((count + $(printf '%s\n' "$problems" | wc -l)))
      body="$body
$name: ${updates:-0} updates waiting
$problems"
    else
      body="$body
$name: all good, ${updates:-0} updates waiting"
    fi
  done
  case $count in
    0) echo "Your computers: all good" ;;
    1) echo "Your computers: 1 thing to look at" ;;
    *) echo "Your computers: $count things to look at" ;;
  esac
  printf '%s\n' "${body#?}"
}

# Turn one of the timers on or off. "systemctl disable" would also delete the link to
# the timer in this repo, so a file says whether it's on, and the timer checks for it
switch_timer() { # name on|off
  local file=$HOME/.config/dotfiles/$1-on
  [ -e "$HOME/.config/systemd/user/$1.timer" ] || {
    echo "Only Main Framework does this, as it's always on. Run it there." >&2; return 1; }
  if [ "$2" = on ]; then
    [ -f "$HOME/.config/dotfiles/ntfy-iphone" ] || { echo "First run: notify --setup iphone" >&2; return 1; }
    touch "$file"
    systemctl --user daemon-reload && systemctl --user --quiet enable "$1.timer" && systemctl --user restart "$1.timer"
  else
    rm -f "$file"
    systemctl --user stop "$1.timer"
  fi
}

timer_is_on() { [ -e "$HOME/.config/dotfiles/$1-on" ] && systemctl --user --quiet is-active "$1.timer" 2>/dev/null; } # name
