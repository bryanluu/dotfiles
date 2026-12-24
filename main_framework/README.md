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

1. Install it, and later update it, with:

   ```bash
   npm install --global --prefix ~/.local @opencode/cli
   ```

2. Start it in a project's folder:

   ```bash
   opencode
   ```

3. For a phone or tablet with Tailscale on, get a sign-in link and QR code, needed once per device:

   ```bash
   opencode-phone
   ```

   There, sessions from the terminal are under **Home**, in the menu at the top.

`opencode-phone off` stops other devices from reaching it, and `opencode-phone reset` signs them all out, such as after losing a phone.

- It asks before running a command or changing a file. On the phone, the big button is **Allow always**. For **once**, tap the arrow next to it.
- A signed-in device can run anything here, so keep a passcode on it.
- It only uses Ollama's models, and is only reachable over Tailscale. Don't use `opencode pair --remote`, which puts it on the internet.

<img src="../docs/opencode-phone.png" alt="A session from the terminal, asking for permission on a phone" width="300">

## Notes

- It starts without a desktop. To connect with Jump Desktop, run `desktop-on` over SSH first. It asks for your password.
- Treat this as the reference Linux configuration for the repo.
- Review any `systemd/user/` services before applying if you do not want them enabled automatically.
