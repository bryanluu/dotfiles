# Prompt colours
export AGNOSTER_CONTEXT_BG="#000000"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#FF7447"
export AGNOSTER_DIR_FG="#000000"

plugins=(git zsh-autosuggestions)

# Settings shared by every machine, including Oh My Zsh
source ~/.dotfiles/common/shared/zshrc

# Add Go
export PATH=$PATH:/usr/local/go/bin
export PATH=$PATH:$HOME/go/bin

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/bluu/.lmstudio/bin"
# End of LM Studio CLI section

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Keep my own commands ahead of nvm's
export PATH="$HOME/.local/bin:$PATH"

# Quick fix for `code` issues on Wayland
alias code='code --ozone-platform=wayland'

# Switch Node version when entering a folder with an .nvmrc. Must come after nvm
autoload -U add-zsh-hook
load-nvmrc() {
  local nvmrc_path="$(nvm_find_nvmrc)"

  if [ -n "$nvmrc_path" ]; then
    local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

    if [ "$nvmrc_node_version" = "N/A" ]; then
      nvm install
    elif [ "$nvmrc_node_version" != "$(nvm version)" ]; then
      nvm use
    fi
  elif [ -n "$(PWD=$OLDPWD nvm_find_nvmrc)" ] && [ "$(nvm version)" != "$(nvm version default)" ]; then
    echo "Reverting to nvm default version"
    nvm use default
  fi
}
if (( $+functions[nvm] )); then
  add-zsh-hook chpwd load-nvmrc
  load-nvmrc
fi
