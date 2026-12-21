# User preferences (global — all projects)

## Commit messages

- Keep commit message titles at most 50 characters (count any `:gitmoji:` prefix).
- If Claude authored or modified the code contents, acknowledge the authoring model (for example, Qwen 3.8) in the commit message, e.g. a trailing line like `Generated with Claude Code (Qwen 3.8)`.

## Web verification with Playwright

- Playwright (global npm, v1.62.1 via nvm) with bundled Chromium + headless shell in `~/.cache/ms-playwright/` is installed on this Fedora 44 machine. Use it for verifying web apps: `playwright screenshot <url> <file>`, or small Node scripts for DOM/console/network checks.
- "BEWARE: your OS is not officially supported ... (ubuntu24.04 fallback)" messages are cosmetic — the browser works fine; ignore them.
- Never use `npx playwright install --with-deps` on this Fedora box (it shells out to apt and aborts); if a shared library is ever missing, install it via dnf instead.

## iMac

- Before working on the iMac, read `~/.claude/imac.md`. It covers connecting, what not to break, and how to ask for `sudo`.

## Chains of pull requests

- When asked for several PRs where each builds on the one before (stacked PRs), first check that the repo
  deletes merged branches by itself: `gh api repos/OWNER/REPO -q .delete_branch_on_merge`. If it's `false`,
  ask to turn it on (`gh api -X PATCH repos/OWNER/REPO -F delete_branch_on_merge=true`).
- Why: GitHub moves the next PR's base to `main` only when it deletes the merged branch itself. If the branch is
  deleted any other way, the next PR is closed. Bryan merges from the GitHub iOS app, where a PR's base can't be changed.
- In each PR, say which PR to merge first, and tell Bryan to merge in order and not delete the branches himself.

## After pull requests are merged

- When opening a PR, ask whether to delete the local branch (and the GitHub one, if still there) once it's merged.
  If yes, check later that it was merged into `main` (`git branch -d` refuses unmerged work), then delete it.
- After a merge, switch back to `main` (or the branch it was merged into) and pull, before deleting anything.
