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

## Notes

- It starts without a desktop. To connect with Jump Desktop, run `desktop-on` over SSH first. It asks for your password.
- Treat this as the reference Linux configuration for the repo.
- Review any `systemd/user/` services before applying if you do not want them enabled automatically.

## Backups

`backup-files` backs up `~/Programming`, Claude's chats and memory, and other files that aren't in git. The backups are encrypted, and kept on the MacBook in `~/Backups`. A timer runs it every day at 3:30, and `dotfiles health` warns when the last one is over 3 days old.

It doesn't back up the system, other folders such as Documents, or anything that can be downloaded again, such as `node_modules`. It keeps one backup a day for a week, one a week for 5 weeks, and one a month for a year.

See the backups:

```bash
backup-files list
```

Get a file or folder back. It goes in `~/Restored`, so it never replaces the original:

```bash
backup-files restore ~/Programming/some-file
```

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
