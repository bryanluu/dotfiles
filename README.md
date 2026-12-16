# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/). Each machine has its own folder so host-specific configs, prompt colors, and post-install notes stay isolated.

## Machines

| Folder | Machine | Role | Prompt palette |
|---|---|---|---|
| `macbook_pro/` | MacBook Pro (macOS) | Primary mobile machine | 2A Soft Rainbow |
| `main_framework/` | Framework Desktop | Primary Linux workstation | Black + Framework Orange |
| `framework_laptop/` | Framework Laptop | Deprecated / sparing use | Muted Dark Grey |
| `hcmc_imac/` | Early 2009 iMac (`iMac9,1`) | Linux Mint Xfce Tailscale node in Ho Chi Minh City | Jungle Green + Lime |

Each machine folder has its own `README.md` with hardware notes and machine-specific setup.

## Install

1. Clone the repo:

   ```bash
   git clone https://github.com/bryanluu/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

2. Install GNU Stow:

   - Debian / Ubuntu / Linux Mint:

     ```bash
     sudo apt install stow
     ```

   - macOS with Homebrew:

     ```bash
     brew install stow
     ```

3. Dry-run, then apply the folder for this machine:

   ```bash
   cd ~/.dotfiles/macbook_pro   # or main_framework, framework_laptop, hcmc_imac
   stow -nv . --target=$HOME
   stow -v . --target=$HOME
   ```

4. Reload the shell:

   ```bash
   exec zsh
   ```

If Stow reports existing conflicting files, remove the conflicting targets in `$HOME` first, then re-run `stow -v . --target=$HOME`.
