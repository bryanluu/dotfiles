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

## Install or update

On a new machine, or to bring one up to date:

```bash
git clone https://github.com/bryanluu/dotfiles.git ~/.dotfiles   # new machine only
cd ~/.dotfiles
./install.sh --dry-run   # shows what it would do, and changes nothing
./install.sh
exec zsh
```

After that, `dotfiles update` does the same and gets the latest changes first. `dotfiles sync` does it for every machine. See [`common/`](common/README.md#dotfiles).

`install.sh` works out which machine it's on, and is safe to run again:

- **Programs:** lists any that are missing, and asks before installing them with Homebrew, `dnf` or `apt`. It never upgrades what's already there. Add `--extras` for bigger ones, such as Neovim and Ollama.
- **Settings:** links `common/` and the machine's own folder with Stow, and removes links to files that are gone from the repo.
- **Your files:** makes a backup first, and moves anything in the way into it.

It covers every machine except the Framework Laptop, which is linked on its own: `cd ~/.dotfiles/framework_laptop && stow -v . --target=$HOME`.

### Back up and undo

```bash
./backup.sh                 # save a copy of the repo and the settings it touches
./backup.sh --list
./backup.sh --restore 2026-12-22-230515
```

Backups are kept in `~/.local/state/dotfiles/backups`, on that machine only. They leave out private SSH keys. Restoring asks first, and keeps what it replaces.

### Link by hand

`install.sh` runs Stow for you. To do it yourself:

```bash
cd ~/.dotfiles
mkdir -p ~/.local/bin ~/.config ~/.claude   # so Stow links the files, not the folders
stow -nv -t ~ common macbook_pro   # or main_framework, hcmc_imac
stow -v -t ~ common macbook_pro
```

If Stow says a file is in the way, move it first.

## Checks

GitHub runs `tests/` on every pull request, to catch problems before they reach a machine:

- **Script errors:** `shellcheck` on every script, and whether zsh, Git and tmux accept their settings.
- **Leaked secrets:** private keys, tokens and private notes, in every commit. It's a simple net, so still look before you commit.
- **Install:** runs `install.sh` on a fresh Ubuntu, Fedora and macOS machine, including the programs, then checks the links and starts a shell.

The first two also run here: `tests/check-scripts.sh` (needs `shellcheck`) and `tests/check-secrets.sh`.
