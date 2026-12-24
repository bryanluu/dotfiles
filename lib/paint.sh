# Colours for what install.sh and the dotfiles command print. Source it, don't run it.
# The scripts print plain text, and paint adds the colours at the end. So output from
# another machine looks the same, and pipes and files still get plain text.

# Colours only in a terminal. NO_COLOR turns them off, DOTFILES_COLOUR=always forces them
colour_on() {
  [ "${DOTFILES_COLOUR:-}" != always ] || return 0
  [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ]
}

# A machine's name in the colours of its tmux bar, or in bold without colours
machine_title() { # repo machine extra-text
  local name bar=$1/$2/.tmux.conf bg fg
  name=$(printf %s "$2" | tr _ -)
  if ! colour_on; then printf '%s%s\n' "$name" "${3:+ ($3)}"; return; fi
  bg=$(sed -n 's/^set -g @bar_bg "#\(.*\)"/\1/p' "$bar"); fg=$(sed -n 's/^set -g @bar_fg "#\(.*\)"/\1/p' "$bar")
  printf '\033[1;48;2;%d;%d;%d;38;2;%d;%d;%dm %s \033[0m\033[2m%s\033[0m\n' \
    "0x${bg:0:2}" "0x${bg:2:2}" "0x${bg:4:2}" "0x${fg:0:2}" "0x${fg:2:2}" "0x${fg:4:2}" "$name" "${3:+  $3}"
}

# Colour the text on standard input. $1 says what it is: install, sync (the
# same, but shorter), status, health, summary, error or help. The colours are the terminal's own, so they fit its theme
paint() {
  if ! colour_on; then cat; return; fi
  awk -v kind="$1" '
    function c(code, text) { return "\033[" code "m" text "\033[0m" }
    function good(text) { print "  " c(32, "✓") " " text }
    function warn(text) { print "  " c("1;33", "!") " " c(33, text) }
    function info(text) { print "  " c(36, "•") " " text }
    function commands(text) { # commands to run stand out
      gsub(/dotfiles sync --apply|(\.|~\/\.dotfiles)\/install\.sh|exec zsh|ssh-add|systemctl --user [a-z -]*receive-files/, "\033[1;36m&\033[0m", text)
      return text
    }
    function label(text,   i) { # "disk: 5 GB" -> a dim label
      i = index(text, ": ")
      return i ? c(2, substr(text, 1, i)) substr(text, i + 1) : text
    }
    function bar(percent,   i, out) {
      for (i = 5; i <= 100; i += 10) out = out (percent >= i ? "█" : "░")
      return c(percent >= 90 ? 31 : percent >= 75 ? 33 : 32, out)
    }
    { text = $0; sub(/^ +/, "", text) }
    text == "" { if (kind == "install" && !squeezed) print ""; squeezed = 1; next }
    { squeezed = 0 }

    kind == "help" {
      if (match($0, /^  [^ ].*   +/)) print c(36, substr($0, 1, RLENGTH)) substr($0, RLENGTH + 1)
      else print
      next
    }
    kind == "error" { print "  " c(31, "✗") " " commands(text); next }
    kind == "health" {
      bad = sub(/^! /, "", text)
      if (text ~ /^disk: [0-9]+% used/) { split(text, part, /[ %]/); sub(/^disk: /, "disk: " bar(part[2]) " ", text) }
      if (bad) print "  " c("1;33", "!") " " c(33, substr(text, 1, index(text, ":"))) substr(text, index(text, ":") + 1)
      else if (text ~ /^(up|updates waiting): /) info(label(text))
      else good(label(text))
      next
    }
    kind == "status" {
      if ($0 ~ /^    /) print "      " c(2, text)
      else if (text == "all good") good(text)
      else if (text ~ /^(branch|stashes): /) info(label(text))
      else warn(text)
      next
    }
    kind == "summary" {
      if (text == "Summary") print c(1, text)
      else if (text ~ /^(Updated|Already up to date): /) good(label(text))
      else if (text ~ /^Would update: /) info(label(text))
      else if (text ~ /^Missed: /) print "  " c(31, "✗") " " c(31, "Missed:") substr(text, 8)
      else if (text ~ /^Missing programs: /) print "  " c("1;33", "!") " " commands(label(text))
      else print commands(text)
      next
    }
    # What install.sh and an update print. Lists get a sign that says what happens
    /^  / {
      if (list == "commits") { i = index(text, " "); print "    " c(33, substr(text, 1, i - 1)) substr(text, i) }
      else if (list != "") print "    " list " " text
      else print "    " commands(text)
      next
    }
    { list = "" }
    kind == "sync" && /^(Machine: |Done\.|This was a dry run)/ { next }
    /^Machine: / { info(label(text)); next }
    /^New commits: / { list = "commits"; info(c(1, text)); next }
    /^Settings to link:/ { list = c(32, "+"); info(c(1, text)); next }
    /^Links to files no longer/ { list = c(31, "-"); info(c(1, text)); next }
    /^In the way/ { list = c(33, ">"); warn(text); next }
    /^Missing programs:/ { list = c(33, "+"); warn(text); next }
    /^Not installed/ { print "    " commands(text); next }
    /^(Skipped|Couldn.t|Stow isn.t)/ { warn(text); next }
    /^(Settings: all|Linked|Turned on|Reloaded|Done|Up to date)/ { good(commands(text)); next }
    /^(Backup: )/ { info(label(text)); next }
    { info(commands(text)) }'
}
