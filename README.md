# Dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/). Settings every machine shares are in `common/`. Each machine also has its own folder for what only applies there: extra configs, prompt colors and post-install notes.

## Machines

| Folder | Machine | Role | Prompt palette |
|---|---|---|---|
| [`common/`](common/README.md) | Every machine | Shared settings and commands | |
| `macbook_pro/` | MacBook Pro (macOS) | Primary mobile machine | 2A Soft Rainbow |
| `main_framework/` | Framework Desktop | Primary Linux workstation | Black + Framework Orange |
| `hcmc_imac/` | Early 2009 iMac (`iMac9,1`) | Linux Mint Xfce Tailscale node in Ho Chi Minh City | Jungle Green + Lime |

Each machine folder has its own `README.md` with hardware notes and machine-specific setup.

The Framework Laptop's folder was removed in December 2026. The tag [`last-with-framework-laptop`](https://github.com/bryanluu/dotfiles/tree/last-with-framework-laptop/framework_laptop) still has it.

## Install or update

On a new machine, get the repo. It can go anywhere, as `install.sh` links it to `~/.dotfiles`:

```bash
git clone https://github.com/bryanluu/dotfiles.git ~/.dotfiles
```

This works before the machine has an SSH key. GitHub only turned off passwords, which pushing over HTTPS used. So to push from this machine, [add its key to GitHub](https://github.com/settings/keys), then switch to SSH:

```bash
git -C ~/.dotfiles remote set-url origin git@github.com:bryanluu/dotfiles.git
```

See what it would do. This changes nothing:

```bash
~/.dotfiles/install.sh --dry-run
```

If that looks right, run it:

```bash
~/.dotfiles/install.sh
```

Then open a new terminal.

After that, `dotfiles update` does the same and gets the latest changes first. `dotfiles sync` does it for every machine. See [`common/`](common/README.md#dotfiles).

`install.sh` works out which machine it's on, and is safe to run again:

- **Programs:** lists any that are missing, and asks before installing them with Homebrew, `dnf`, `apt` or `npm`. It never upgrades what's already there. Add `--extras` for bigger ones, such as Neovim, Ollama and OpenCode.
- **Settings:** links `common/` and the machine's own folder with Stow, and removes links to files that are gone from the repo.
- **Your files:** makes a backup first, and moves anything in the way into it.

**Don't run Stow yourself:** `install.sh` does it, with a backup first. In case you forget, `stow .` in the main folder does nothing, and Stow stops if a file is in the way.

### Back up and undo

Save a copy of the repo and the settings it touches:

```bash
./backup.sh
```

List the backups:

```bash
./backup.sh --list
```

Restore one. It asks first, and keeps what it replaces:

```bash
./backup.sh --restore 2026-12-22-230515
```

Backups are kept in `~/.local/state/dotfiles/backups`, on that machine only. They leave out private SSH keys.

## Checks

GitHub runs `tests/` on every pull request, to catch problems before they reach a machine:

- **Script errors:** `shellcheck` on every script, and whether zsh, Git and tmux accept their settings. It also tries the [hooks](common/README.md#rules-that-are-checked), and what the backup does when the MacBook is offline.
- **Pull request title:** at most 50 characters, with the number GitHub adds.
- **Leaked secrets:** private keys, tokens and private notes, in every commit. It's a simple net, so still look before you commit.
- **Install:** runs `install.sh` on a fresh Ubuntu and Fedora machine, including the programs, then checks the links and starts a shell.
- **Install on macOS:** the same for the MacBook, but only when started by hand, as GitHub often has no macOS machine free. Worth doing after changing `install.sh`, `lib/` or `macbook_pro/`: `gh workflow run macos.yml --ref BRANCH`, or on GitHub, Actions > macOS check > Run workflow.

Some also run here: `tests/check-scripts.sh` (needs `shellcheck`), `tests/check-hooks.sh` and `tests/check-secrets.sh`.
