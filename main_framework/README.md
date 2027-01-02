# Main Framework

Primary Linux workstation.

## Prompt

Black context bar with Framework orange directory segment.

```zsh
export AGNOSTER_CONTEXT_BG="#000000"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#FF7447"
export AGNOSTER_DIR_FG="#000000"
```

## Apply

See [Install or update](../README.md#install-or-update).

## Files

- **Send:** in Files, right-click a file, then **Scripts → Send to iPad**, **iPhone**, **iMac** or **MacBook Pro**. The menu only shows up while there are scripts in `~/.local/share/nautilus/scripts`.
- **Receive:** files sent with Tailscale land in `~/Downloads`. They need this once, so Tailscale works without `sudo`: `sudo tailscale set --operator=$USER`.
- **Text files:** to open them in Neovim, in a WezTerm window, run this once:

  ```bash
  xdg-mime default nvim-wezterm.desktop text/plain
  ```

## OpenCode

A coding agent like Claude Code, but for the models on this computer, with no account. A session started in the terminal can be continued on a phone.

`install.sh --extras` installs it along with Ollama, and runs it in the background so its sessions can be opened from a phone. The model in `opencode.jsonc` has to be downloaded separately, with `ollama pull`.

1. Start it in a project's folder:

   ```bash
   opencode
   ```

2. For a phone or tablet with Tailscale on, get a sign-in link and QR code, needed once per device:

   ```bash
   opencode-phone
   ```

   There, sessions from the terminal are under **Home**, in the menu at the top.

To carry on in the terminal with a session from the phone, run this in the same project's folder. It opens the latest one:

```bash
opencode --continue
```

`opencode-phone off` stops other devices from reaching it, and `opencode-phone reset` signs them all out, such as after losing a phone.

- It asks before running a command or changing a file, except what a project's own list allows. On the phone, the big button is **Allow always**. For **once**, tap the arrow next to it.
- Choose **once** for anything that deletes, sends or runs code. **Allow always** saves a broad rule for the whole project: after allowing one `rm` that way, it never asks about `rm` there again.
- A signed-in device can run anything here, so keep a passcode on it.
- Use OpenCode for local models, and Claude Code with Remote Control for Claude.
- Its sessions are separate from Claude Code's: neither can open, change or delete the other's. Both can change the same project files though, so don't have them work in the same folder at once.
- It follows the rules in `~/.claude`. `sudo` and merging pull requests are refused, but a command can hide them inside another, so still read what it asks to run.
- It only uses Ollama's models, and is only reachable over Tailscale. Don't use `opencode pair --remote`, which puts it on the internet.
- `install.sh` never updates it. To do that:

  ```bash
  npm install --global --prefix ~/.local @opencode/cli
  ```

<img src="../docs/opencode-phone.png" alt="A session from the terminal, asking for permission on a phone" width="300">

## Notes

- It starts without a desktop. To connect with Jump Desktop, run `desktop-on` over SSH first. It asks for your password.
- Treat this as the reference Linux configuration for the repo.
- Review any `systemd/user/` services before applying if you do not want them enabled automatically.

## Backups

`backup-files` backs up `~/Programming`, Claude's chats and memory, OpenCode's chats, and other files that aren't in git. The backups are encrypted, and kept on the MacBook in `~/Backups`. A timer runs it every day at 3:30, and `dotfiles health` warns when the last one is over 3 days old. If the MacBook is offline, it tries again every hour. Other failures, such as a wrong password, show up in `dotfiles health` straight away.

It doesn't back up the system, other folders such as Documents, or anything that can be downloaded again, such as `node_modules`. It keeps one backup a day for a week, one a week for 5 weeks, and one a month for a year.

See the backups:

```bash
backup-files list
```

Get a file or folder back. It goes in `~/Restored`, so it never replaces the original:

```bash
backup-files restore ~/Programming/some-file
```

OpenCode's chats are in a database that's in use, so `backup-files` first makes a clean copy, and backs that up. Get it back with:

```bash
backup-files restore ~/.local/state/opencode-chats/opencode.db
```

To use it, close OpenCode everywhere. In `~/.local/share/opencode`, move `opencode.db`, `opencode.db-wal` and `opencode.db-shm` somewhere else, then put the restored file there.

**The password** is in `~/.config/restic/password`. Without it nobody can open the backups, so keep a copy in a password manager. This copies it without showing it, here or from Termius:

```bash
term-copy < ~/.config/restic/password
```

The iMac's Terminal ignores text copied that way over SSH. There, run this on the iMac itself:

```bash
ssh main-framework cat .config/restic/password | tr -d '\n' | xsel --clipboard --input
```

Then clear the clipboard, as the family shares that computer:

```bash
xsel --clipboard --clear
```

To set it up on a new computer, install a recent [restic](https://restic.net). To make new backups, run `backup-files setup`. To open the old ones, put the old password in that file first. Then turn on the timer:

```bash
systemctl --user enable --now backup-files.timer
```

## Ollama

Its settings are in `systemd-system-configs/ollama.service.d/override.conf`. After changing them, copy the file into place:

```bash
sudo install -m 644 ~/.dotfiles/main_framework/systemd-system-configs/ollama.service.d/override.conf /etc/systemd/system/ollama.service.d/override.conf
```

Don't link it instead: the computer reads it before `/home` is available, so the settings would be skipped after a restart. `dotfiles health` warns about a link, or an outdated copy.

Then have the system read it:

```bash
sudo systemctl daemon-reload
```

A new priority works right away. Any other setting needs `sudo systemctl restart ollama`, which stops what the models are doing.
