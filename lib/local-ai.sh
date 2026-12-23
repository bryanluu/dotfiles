# Talks to a small AI model through Ollama, on this computer or else on another of my
# own, over SSH. Used by ask, explain and draft-commit. Source it, don't run it.
# Nothing goes to anyone else's computer.
# shellcheck source=/dev/null
. ~/.dotfiles/lib/machines.sh
prompts=$HOME/.dotfiles/common/shared/local-ai
ollama=http://127.0.0.1:11434

# Each machine's model: the best one that's quick there. DOTFILES_MODEL overrides it
model_on() { # machine
  if [ -n "${DOTFILES_MODEL:-}" ]; then echo "$DOTFILES_MODEL"; return; fi
  case $1 in
    main_framework) echo gemma4:26b ;;
    *) echo gemma4:12b ;;
  esac
}

# Run curl on a machine, so Ollama there never has to be open to the network. The SSH
# connection stays open for 10 minutes, as connecting takes longer than the answer
curl_on() { # machine "curl options, with no spaces or quotes inside them"
  # shellcheck disable=SC2086 # the options are separate words
  if [ "$1" = "$(this_machine)" ]; then curl $2
  else ssh -o BatchMode=yes -o ConnectTimeout=5 -o ControlMaster=auto -o ControlPersist=10m \
    -o ControlPath="$HOME/.ssh/ai-%C" "$(printf %s "$1" | tr _ -)" "curl $2"; fi
}

# True if a machine's model can be used. Otherwise, it says why
ready() { # machine model
  local tags errors
  errors=$(mktemp)
  if ! tags=$(curl_on "$1" "-fsS --max-time 5 $ollama/api/tags" 2> "$errors" < /dev/null); then
    case $(cat "$errors") in
      *"Permission denied"*) echo "couldn't log in. Run ssh-add first" ;;
      *"Host key verification"*) echo "never connected from here before. Run ssh to it once, by hand" ;;
      *curl*) echo "Ollama isn't installed or running" ;;
      *) echo "offline or asleep" ;;
    esac
    rm -f "$errors"
    return 1
  fi
  rm -f "$errors"
  printf '%s' "$tags" | jq -e --arg model "$2" 'any(.models[]; .name == $model or .name == $model + ":latest")' > /dev/null ||
    { echo "it doesn't have $2. Get it there with: ollama pull $2"; return 1; }
}

# Use Main Framework's model if it's ready, as the bigger one there makes fewer
# mistakes. Otherwise the MacBook's, which also works offline
choose_model() { # sets machine and model
  local me reason reasons=''
  me=$(this_machine)
  for machine in main_framework macbook_pro; do # never the iMac, it's too old
    model=$(model_on "$machine")
    # Cloud models would send the text away
    case $model in *cloud*) echo "$model runs in the cloud, so it isn't used here." >&2; return 1 ;; esac
    if reason=$(ready "$machine" "$model"); then
      [ "$machine" = "$me" ] || echo "Using $model on $(printf %s "$machine" | tr _ -)" >&2
      return 0
    fi
    reasons="$reasons
  $(printf %s "$machine" | tr _ -): $reason"
  done
  echo "No AI model to use:$reasons" >&2
  return 1
}

machine='' model=''
local_ai() { # prompt-file "extra instructions" text -> the reply
  local reply
  command -v jq > /dev/null || { echo "This needs jq. Run ~/.dotfiles/install.sh" >&2; return 1; }
  choose_model || return 1
  # Temperature 0 gives the most likely answer, and the same one each time
  reply=$(jq -n --arg model "$model" --arg system "$(cat "$prompts/$1")
$2" --arg text "$3" '{
      model: $model, stream: false, think: false, keep_alive: "10m",
      options: { temperature: 0, num_ctx: 16384, num_predict: 500 },
      messages: [{ role: "system", content: $system }, { role: "user", content: $text }]
    }' | curl_on "$machine" "-s --max-time 180 -d @- $ollama/api/chat") || { echo "$model took too long, or the connection was lost." >&2; return 1; }
  # Small models sometimes repeat themselves until they run out of space
  if printf '%s' "$reply" | jq -e '.done_reason == "length"' > /dev/null 2>&1; then
    echo "The answer was too long and got cut off. Try asking in another way." >&2
    [ "$1" != ask.md ] || return 1 # half a command is worse than none
  fi
  printf '%s' "$reply" | jq -er '.message.content' 2>/dev/null ||
    { echo "Ollama said: $(printf '%s' "$reply" | jq -r '.error // "nothing"' 2>/dev/null)" >&2; return 1; }
}

system_name() {
  if [ "$(uname)" = Darwin ]; then echo "macOS $(sw_vers -productVersion)"
  else (. /etc/os-release && echo "$PRETTY_NAME"); fi
}
