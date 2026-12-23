# Prompt colours
export AGNOSTER_CONTEXT_BG="#000000"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#FF7447"
export AGNOSTER_DIR_FG="#000000"

# Settings shared by every machine, including Oh My Zsh
source ~/.dotfiles/common/shared/zshrc

# Add Go
export PATH=$PATH:/usr/local/go/bin
export PATH=$PATH:$HOME/go/bin

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/bluu/.lmstudio/bin"
# End of LM Studio CLI section

source ~/.dotfiles/common/shared/nvm.zsh

# Keep my own commands ahead of nvm's
export PATH="$HOME/.local/bin:$PATH"

# Quick fix for `code` issues on Wayland
alias code='code --ozone-platform=wayland'

# Start the desktop, so Jump Desktop can connect. This machine starts without one
alias desktop-on='sudo systemctl isolate graphical.target'
