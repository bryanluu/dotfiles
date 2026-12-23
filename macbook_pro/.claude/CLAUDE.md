# User preferences (MacBook Pro, all projects)

Preferences for every machine are in `~/.claude/rules/shared.md`, which Claude Code loads by itself.

## This machine

- Scripts here run with bash 3.2 and macOS's own `sed`, `date` and `stat`, which differ from Linux's.
- Homebrew isn't on the `PATH` in commands run over SSH. Add `/opt/homebrew/bin` first.
- Node and Python come from asdf. nvm is only for projects with an `.nvmrc`.
- The dotfiles are really in `~/Programming/settings/dotfiles`. `~/.dotfiles` is a link to it.

## Restarting and GitHub

- Never restart it from afar: someone has to log in at the MacBook before its SSH agent is available again.
- The GitHub key has a passphrase. If a push asks for it, have Bryan run `ssh-add`, and don't look for a way around it.
