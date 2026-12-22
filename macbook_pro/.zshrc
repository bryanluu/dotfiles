# Prompt colours
export AGNOSTER_CONTEXT_BG="#E89B8C"
export AGNOSTER_CONTEXT_FG="#2B2B2B"
export AGNOSTER_DIR_BG="#A8D5BA"
export AGNOSTER_DIR_FG="#1E2D26"

export ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"

# Download Znap, if it's not there yet.
[[ -r "$ZSH_CUSTOM/plugins/znap/znap.zsh" ]] ||
    git clone --depth 1 -- \
        https://github.com/marlonrichert/zsh-snap.git "$ZSH_CUSTOM/plugins/znap"
source "$ZSH_CUSTOM/plugins/znap/znap.zsh"  # Start Znap
zstyle ':znap:*' repos-dir "$ZSH_CUSTOM/plugins"

# choose a pretty color for ZSH suggestions
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=4"

plugins=(
  git
  asdf
  zsh-autosuggestions
  zsh-syntax-highlighting
  python
)

# Settings shared by every machine, including Oh My Zsh
source ~/.dotfiles/common/shared/zshrc

# ZSH autocompletions
znap source marlonrichert/zsh-autocomplete

# Start clj with default repl
alias clj-repl="clojure -M:repl/rebel:inspect/portal-cli"

# iTerm2 shell integration
test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# Set default config directory
export XDG_CONFIG_HOME="$HOME/.config"

# Add pg_config from PostgreSQL.app
export PATH="/Applications/Postgres.app/Contents/Versions/latest/bin:$PATH"

# Keep my own commands first
export PATH=~/.local/bin:$PATH

# Hook up direnv, see https://direnv.net/docs/hook.html
eval "$(direnv hook zsh)"

# Only there once asdf-direnv has been set up
[[ -r $XDG_CONFIG_HOME/asdf-direnv/zshrc ]] && source "$XDG_CONFIG_HOME/asdf-direnv/zshrc"
eval $(thefuck --alias)

# Created by `userpath` on 2024-01-25 00:35:59
export PATH="$PATH:/Users/bluu/Library/Application Support/hatch/pythons/3.9/python/bin"

# Add Go to PATH
export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"

# Added by LM Studio CLI (lms)
export PATH="$PATH:/Users/bluu/.lmstudio/bin"
# End of LM Studio CLI section

export NVM_DIR="$HOME/.config/nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Over SSH, macOS doesn't say where its SSH agent is, so find it. The key then
# stays loaded for every session until the next restart.
if [[ -z $SSH_AUTH_SOCK ]]; then
  _agent_sock=$(launchctl print "gui/$UID/com.openssh.ssh-agent" 2>/dev/null |
    sed -n 's/^[[:space:]]*path = \(.*\/Listeners\)$/\1/p' | head -1)
  [[ -S $_agent_sock ]] && export SSH_AUTH_SOCK=$_agent_sock
  unset _agent_sock
fi
