# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/). Settings every machine shares are in `common/`. Each machine also has its own folder for what only applies there: extra configs, prompt colors and post-install notes.

## Machines

| Folder | Machine | Role | Prompt palette |
|---|---|---|---|
| [`common/`](common/README.md) | Every machine except the Framework Laptop | Shared settings and commands | |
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

3. Dry-run, then link `common/` and the folder for this machine:

   ```bash
   cd ~/.dotfiles
   mkdir -p ~/.local/bin ~/.config ~/.claude   # so Stow links the files, not the folders
   stow -nv -t ~ common macbook_pro   # or main_framework, hcmc_imac
   stow -v -t ~ common macbook_pro
   ```

   For the Framework Laptop, link `framework_laptop` on its own.

4. Reload the shell:

   ```bash
   exec zsh
   ```

If Stow reports existing conflicting files, move them out of the way first, then re-run the last command.
