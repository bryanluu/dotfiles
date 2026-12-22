# User preferences (every project, every machine)

Linked from `common/` in the dotfiles. What only applies to one machine goes in that machine's `.claude/CLAUDE.md`.

## Commit messages

- Keep commit message titles at most 50 characters (count any `:gitmoji:` prefix).
- If Claude authored or modified the code contents, acknowledge the authoring model (for example, Qwen 3.8) in the commit message, e.g. a trailing line like `Generated with Claude Code (Qwen 3.8)`.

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

## Sharing files with Bryan (screenshots, mockups)

- Put files meant for Bryan to look at in a `tmp/` directory at the repo root (or the working directory when
  not in a repo), never in `/tmp/` or the scratchpad. `tmp/` is ignored in every repo
  by the shared ignore list, `~/.dotfiles/common/shared/gitignore`.
