# Short reports for the phone, for "dotfiles summary" and "alerts". Sourced by the dotfiles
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

# ---- Alerts: only for problems that weren't there before. The file has a line for
# each known problem: when it was last seen, the machine, and the problem with its
# numbers taken out, so "91% used" and "92% used" count as the same one
known=$HOME/.local/state/dotfiles/known-problems

# The disk unlock has its own alerts, see main_framework/docs/tpm2-luks-autounlock.md
current_problems() { # -> machine|problem
  local machine
  for machine in $(all_machines "$repo"); do
    answered "$machine" || continue
    sed -n 's/^! //p' "$tmp/$machine.out" | grep -vE '^(disk unlock|restart): ' | sed "s/ *\$//; s/^/$machine|/" || true
  done
}

without_numbers() { sed 's/[0-9][0-9.]*/#/g'; }

# Remember the problems on standard input. Others are forgotten a day after they were
# last seen, so something that comes and goes doesn't alert every hour
remember_problems() {
  local now
  now=$(date +%s)
  mkdir -p "$(dirname "$known")"
  touch "$known"
  without_numbers | awk -F'|' -v now="$now" '
    NR == FNR { seen[$0] = now; next }
    { key = $2 "|" $3; if (!(key in seen) && now - $1 < 86400) seen[key] = $1 }
    END { for (key in seen) print seen[key] "|" key }' - "$known" > "$known.new"
  mv "$known.new" "$known"
}

# What a problem means, from the local model. It only gets the line that's sent anyway,
# and its answer is only text to read. Fails quietly, as the alert matters more
explain_problem() { # machine problem
  (
    . "$repo/lib/local-ai.sh"
    # Facts that only apply to this machine are in its own folder
    facts=$(cat "$repo/$1/alert-facts.md" 2>/dev/null) || true
    local_ai alert.md "The computer: $(nickname "$1").${facts:+
Facts about this computer, if they fit:
$facts}" "$2"
  ) 2>/dev/null | tr '\n' ' ' | cut -c1-400
}

# Send an alert for each new problem
send_alerts() {
  local machine problem meaning failed=0
  current_problems > "$tmp/problems"
  : > "$tmp/sent"
  while IFS='|' read -r machine problem <&3; do
    if cut -d'|' -f2- "$known" 2>/dev/null | grep -Fx -- "$(printf '%s|%s' "$machine" "$problem" | without_numbers)" > /dev/null; then
      printf '%s|%s\n' "$machine" "$problem" >> "$tmp/sent"
      continue
    fi
    meaning=$(explain_problem "$machine" "$problem") || true
    # If it can't be sent, it isn't remembered, so the next check tries again
    if "$repo/common/.local/bin/notify" iphone --title "$(nickname "$machine"): new problem" "$problem${meaning:+

AI: $meaning}"; then printf '%s|%s\n' "$machine" "$problem" >> "$tmp/sent"; echo "Sent: $(nickname "$machine"): $problem"
    else failed=1; fi
  done 3< "$tmp/problems"
  remember_problems < "$tmp/sent"
  return $failed
}
