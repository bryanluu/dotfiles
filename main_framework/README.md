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
