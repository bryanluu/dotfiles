# User preferences (Main Framework, all projects)

Preferences for every machine are in `~/.claude/rules/shared.md`, which Claude Code loads by itself.

## Web verification with Playwright

- Playwright (global npm, v1.62.1 via nvm) with bundled Chromium + headless shell in `~/.cache/ms-playwright/` is installed on this Fedora 44 machine. Use it for verifying web apps: `playwright screenshot <url> <file>`, or small Node scripts for DOM/console/network checks.
- "BEWARE: your OS is not officially supported ... (ubuntu24.04 fallback)" messages are cosmetic — the browser works fine; ignore them.
- Never use `npx playwright install --with-deps` on this Fedora box (it shells out to apt and aborts); if a shared library is ever missing, install it via dnf instead.

## iMac

- Before working on the iMac, read `~/.claude/imac.md`. It covers connecting, what not to break, and how to ask for `sudo`.

## Sending files to Bryan's devices

- Before sharing, check which device Bryan is typing from right now. Not `$SSH_CONNECTION`: it's fixed when the
  session starts, and Bryan reattaches the same tmux session from different devices. Instead, take the most
  recently active tmux client (`tmux list-clients -F '#{client_activity} #{client_tty}' | sort -rn | head -1`),
  find its tty in `who` for the address it came from, and match that to a device in `tailscale status`.
- From the iPad (`ipad-pro`, Termius): also send each file with `tailscale file cp <file> ipad-pro:`, so he doesn't
  have to copy it over himself. It lands in the Tailscale app's files on the iPad.
- From the iMac (`hcmc-imac`): copy each file over SSH into `~/Downloads/claude/` there
  (`scp -o BatchMode=yes <file> bluu@HCMC-iMac:Downloads/claude/`). Taildrop to Linux waits for
  `tailscale file get`, so don't use it. Read `~/.claude/imac.md` first; it's a shared family PC.
