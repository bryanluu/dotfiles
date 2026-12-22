# User preferences (Main Framework, all projects)

Preferences for every machine are in `~/.claude/rules/shared.md`, which Claude Code loads by itself.

## Web verification with Playwright

- Playwright (global npm, v1.62.1 via nvm) with bundled Chromium + headless shell in `~/.cache/ms-playwright/` is installed on this Fedora 44 machine. Use it for verifying web apps: `playwright screenshot <url> <file>`, or small Node scripts for DOM/console/network checks.
- "BEWARE: your OS is not officially supported ... (ubuntu24.04 fallback)" messages are cosmetic — the browser works fine; ignore them.
- Never use `npx playwright install --with-deps` on this Fedora box (it shells out to apt and aborts); if a shared library is ever missing, install it via dnf instead.

## iMac

- Before working on the iMac, read `~/.claude/imac.md`. It covers connecting, what not to break, and how to ask for `sudo`.
