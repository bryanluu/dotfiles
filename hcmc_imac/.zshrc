# Prompt colours
export AGNOSTER_CONTEXT_BG="#004B49"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#C7EA46"
export AGNOSTER_DIR_FG="#1A2400"

plugins=(git zsh-autosuggestions)

# Settings shared by every machine, including Oh My Zsh
source ~/.dotfiles/common/shared/zshrc

# Share one SSH agent between terminals. The key is added on first use, see ~/.ssh/config
eval "$(keychain --eval --quiet --noask)"
