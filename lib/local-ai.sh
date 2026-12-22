# Talks to a small AI model on this computer, through Ollama. Used by ask, explain
# and draft-commit. Source it, don't run it. Nothing leaves the computer.
# shellcheck source=/dev/null
. ~/.dotfiles/lib/machines.sh
prompts=$HOME/.dotfiles/common/shared/local-ai
model=${DOTFILES_MODEL:-gemma4:12b}
ollama=http://127.0.0.1:11434

local_ai() { # prompt-file "extra instructions" text -> the reply
  local reply
  [ "$(this_machine)" != hcmc_imac ] || { echo "This computer is too old and slow for AI models." >&2; return 1; }
  command -v jq > /dev/null || { echo "This needs jq. Run ./install.sh --extras in ~/.dotfiles" >&2; return 1; }
  if ! curl -fs --max-time 3 "$ollama/api/version" > /dev/null; then
    echo "Ollama isn't running. If it isn't installed, run ./install.sh --extras in ~/.dotfiles" >&2
    return 1
  fi
  # Cloud models would send the text away
  case $model in *cloud*) echo "$model runs in the cloud, so it isn't used here." >&2; return 1 ;; esac
  # Temperature 0 gives the most likely answer, and the same one each time
  reply=$(jq -n --arg model "$model" --arg system "$(cat "$prompts/$1")
$2" --arg text "$3" '{
      model: $model, stream: false, think: false, keep_alive: "10m",
      options: { temperature: 0, num_ctx: 16384, num_predict: 500 },
      messages: [{ role: "system", content: $system }, { role: "user", content: $text }]
    }' | curl -s --max-time 180 -d @- "$ollama/api/chat") || { echo "$model took too long." >&2; return 1; }
  case $reply in
    *'"error"'*not\ found*) echo "Get the model first (about 8 GB): ollama pull $model" >&2; return 1 ;;
  esac
  printf '%s' "$reply" | jq -er '.message.content' 2>/dev/null ||
    { echo "Ollama said: $(printf '%s' "$reply" | jq -r '.error // "nothing"' 2>/dev/null)" >&2; return 1; }
}

system_name() {
  if [ "$(uname)" = Darwin ]; then echo "macOS $(sw_vers -productVersion)"
  else (. /etc/os-release && echo "$PRETTY_NAME"); fi
}
