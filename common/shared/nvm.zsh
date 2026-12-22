# Node versions with nvm, on machines that have it. Loaded by the .zshrc of the
# MacBook and Main Framework, which keep nvm in different places.
for NVM_DIR in ~/.nvm ~/.config/nvm; do [[ -s $NVM_DIR/nvm.sh ]] && break; done
export NVM_DIR
[[ -s $NVM_DIR/nvm.sh ]] || return 0
source "$NVM_DIR/nvm.sh"
[[ -s $NVM_DIR/bash_completion ]] && source "$NVM_DIR/bash_completion"

# Switch Node version when entering a folder with an .nvmrc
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
    # Without a default, go back to the Node from elsewhere, such as asdf on the MacBook
    if [ "$(nvm version default)" = "N/A" ]; then nvm deactivate --silent
    else echo "Reverting to nvm default version"; nvm use default; fi
  fi
}
add-zsh-hook chpwd load-nvmrc
load-nvmrc
