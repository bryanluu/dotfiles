# Common

Settings and commands shared by the MacBook Pro, Main Framework and the iMac. Link it together with the machine's own folder, as in the [main README](../README.md).

## How it fits together

There are two kinds of file here:

- **Linked into the home folder by Stow**, because they're the same everywhere: `.vimrc`, the commands in `.local/bin`, and Claude Code's shared instructions in `.claude`.
- **Loaded by path**, in `shared/`. Each machine's own `.zshrc`, `.tmux.conf` and `.gitconfig` loads the shared file first, then adds its own colours, paths and extras. This needs the repo at `~/.dotfiles`.

| Shared file | Loaded by |
|---|---|
| `shared/zshrc` | `.zshrc`, after its colours and any `plugins` of its own |
| `shared/nvm.zsh` | `.zshrc` on the MacBook and Main Framework, for Node versions |
| `shared/tmux.conf` | `.tmux.conf` |
| `shared/gitconfig` | `.gitconfig` |
| `shared/gitignore` | `shared/gitconfig`, as the ignore list for every repo |

To change something on every machine, edit it here. To change it on one, edit that machine's file: whatever comes after the shared file wins.

## Commands

- **`term-copy`:** copies text to the clipboard, wherever you're connected from. `echo hello | term-copy` or `term-copy "hello"`.

### `dotfiles`

Looks after the dotfiles on every machine, from any of them. It reaches the others over SSH by their Tailscale names, and says so if one is offline or asleep.

- **`dotfiles status`:** each machine's branch, whether it's behind GitHub, uncommitted changes and broken links. It only reads.
- **`dotfiles update`:** brings the machine you're on up to date: gets the latest from GitHub, runs `./install.sh`, then shows its status. Add `--dry-run` to see what's new first.
- **`dotfiles sync`:** shows what that would do on every machine. `dotfiles sync --apply` does it. It ends with a summary: which were updated, and which were missed and why.
- **`dotfiles health`:** disk space, uptime, failed services, waiting updates and the last backup. A `!` marks anything to look at. On the iMac it also checks the patched graphics driver against kernel updates, and on Main Framework whether it's safe to restart from afar, whether Ollama's settings are in place, and when its files were last backed up.
- **`dotfiles summary`:** the same in a few lines. `dotfiles summary send` sends it to the iPhone, through `notify`. On Main Framework, `dotfiles summary on` sends it every day at 8:00 in that computer's time zone, and `dotfiles summary off` stops it.
- **`dotfiles alerts on`:** on Main Framework, checks every computer's health each hour from 8:15 to 22:15, and tells the iPhone when there's a new problem. The local model adds what it means, marked `AI:`, so check that part before acting on it. Problems that are already there don't alert, nor does a computer that's off. `dotfiles alerts off` stops it.
- **`dotfiles each 'df -h /'`:** runs one command on every machine that's online.

`update` and `sync` skip a machine that isn't on `main`, or has uncommitted or unpushed work. `sync` can't type passwords, so it lists missing programs instead of installing them.

In a terminal, the output has colours: green ticks for what's fine, yellow `!` for anything to look at, and each machine's name in the colours of its tmux bar. `lib/paint.sh` adds them. To turn them off, set `NO_COLOR=1`.

![The output of dotfiles sync and dotfiles health, with made-up machines](../docs/dotfiles-output.png)

Main Framework can reach the other two without a passphrase. From the iMac or MacBook, run `ssh-add` first.

Only Main Framework's key has no passphrase: it runs jobs with nobody there to type one, only Bryan uses it, and its disk is encrypted. The iMac's disk isn't, and the family shares it. The MacBook's Keychain remembers the passphrase.

### `notify` and sending files

- **`notify macbook-pro "Backup finished"`:** shows a notification on another computer, by its Tailscale name. It goes over SSH, so nobody has to be waiting for it, but someone must be logged in there. Anyone using the iMac can see its notifications.
- **`notify iphone "Done"`:** the same on a phone or tablet, through the [ntfy](https://ntfy.sh) app. These pass through a public service, so don't put anything private in them. Handy after a long command: `make; notify iphone "Done"`. With `--link URL`, tapping it opens that page. The link passes through the same service.
- **`send-via-ssh main-framework FILE...`:** sends files to `~/Downloads/` on another computer, in a folder named after this one, and copies their paths here.
- **`send-via-taildrop ipad FILE...`:** sends files with Tailscale, which also reaches devices without SSH: `ipad`, `iphone`, `macbook`, `imac` or `framework`.
- **Several at once:** separate devices with commas, as in `send-via-taildrop ipad,macbook FILE...`. All three commands can do this. If one device fails, the others still get it, and it says which one didn't.
- **`receive-files`:** saves files sent with Tailscale to `~/Downloads` on the iMac and Main Framework, and shows a notification. It runs in the background, and `install.sh` turns it on. Sending over SSH works without it.

To set up a phone, run `notify --setup iphone` and follow what it says. The topic it makes is like a password. It's kept in `~/.config/dotfiles`, not in this repo.

### Small AI models

These use a small AI model through [Ollama](https://ollama.com): Main Framework's if it can be reached, or else the MacBook's. When that's another computer, they connect over SSH, and say so. They're free, and nothing goes to anyone else's computer. They're for simple jobs, and can be wrong.

- **`ask "find files over 1 GB"`:** puts a command on your prompt. Check it, then press Return to run it. It warns about common commands that change or delete things, but not every one.
- **`explain 'tar -xzf file.tar.gz'`:** explains a command. Or pipe an error into it: `make 2>&1 | explain`.
- **`draft-commit`:** drafts a message for your staged changes. `draft-commit | git commit -e -F -` opens it in your editor.

Both use `gemma4:26b`. It needs 16 GB of memory, so the MacBook's own is only the backup. `DOTFILES_MODEL` chooses another. The instructions they follow are in `shared/local-ai/`, and the gitmoji in `shared/gitmoji.txt`, which Neovim uses too. Add your own there.

## tmux inside tmux

Each machine's status bar shows its name, in the colours of its zsh prompt, so you can tell which is which with tmux inside tmux. They're set at the end of its `.tmux.conf`; if you change them, change the `AGNOSTER_` colours in its `.zshrc` too.

![The bar on each machine, and the iMac's tmux with Main Framework's inside it](../docs/tmux-bars.png)

Two ways to control the inner one:

- **Control+]** sends every key to it, until you press it again. The outer bar turns grey meanwhile. Good for working inside it for a while.
- **Control+Space twice** sends it one shortcut.

Vim uses Control+] to follow help links. In tmux, press Control+Space first to send it. Settings: the end of `shared/tmux.conf`.

tmux only reads its settings when it starts. `dotfiles update` and `dotfiles sync --apply` reload them when they've changed, and undo any that were deleted. Your sessions stay open. After editing them by hand, press Control+Space, then r, though that doesn't undo deleted lines.

## Neovim

The setup in `.config/nvim` is shared by Main Framework and the MacBook. The iMac gets the links too, but doesn't have Neovim. Each machine's own folder has:

- **`lazy-lock.json` and `lazyvim.json`:** plugin versions and LazyVim extras. Neovim writes these itself, so updating plugins on one machine doesn't affect the other.
- **`lua/config/machine.lua`:** options for that machine only. A new machine with Neovim needs this file, even if it's empty.
- **`lua/plugins/`:** plugins for that machine only. To share one, move its file to `common/`.

## Claude Code

- **`.claude/rules/shared.md`:** instructions for every project on every machine, such as how to write commit messages. Claude Code loads everything in `~/.claude/rules` by itself.
- **`.claude/commands/`:** shared commands, such as `/draft-commit`.
- **For a single machine:** put instructions in its own `.claude/CLAUDE.md`, and permissions and other settings in its own `.claude/settings.json`. Main Framework and the MacBook each have their own instructions.
- **In both `settings.json` files:** `theme` follows the terminal's light or dark background. `attribution` is what Claude Code adds to its commits (`commit`), and whether it adds a link to the chat (`sessionUrl`). `pr` isn't set, so pull requests get its standard credit line.

## Reviews and merges

Claude notices what I do on its pull requests, so I don't have to tell it. It runs `watch-pr` in the background, which asks GitHub once a minute, and wakes it up when I:

- **Comment or submit a review:** it addresses the comments, replies and pushes. It waits for 2 quiet minutes first, in case I write more. Comments in a review I haven't submitted yet don't count until I do, and don't hold up others outside it.
- **Merge:** it cleans up.
- **Close without merging:** it changes nothing, and asks.

Only comments from my own account (`bryanluu`) count, even when the agent is logged in to GitHub as someone else, and not those that start with ☁️, 🏠 or a robot, which an AI wrote. To stop it, tell Claude to wait. It works while the session is open; a resumed one starts watching again.

## Rules that are checked

AI models can forget instructions, so two rules also have a hook, in `shared/hooks/`:

- **`commit-title`:** Git refuses a commit in my own GitHub repos if its title is over 50 characters, or doesn't start with a gitmoji from `shared/gitmoji.txt`. It applies to everyone, me included. `git commit --no-verify` skips it once. Some projects come with Git hooks of their own, for example to run tests before each commit. Those still run as well: this one is added to them, and doesn't replace them. That needs Git 2.54, which Main Framework and the MacBook (from Homebrew) have. The iMac's is older and ignores it.
- **`github-label`:** Claude Code refuses to post a comment on GitHub that doesn't say which program and model wrote it, and to open a pull request without the label ☁️ Claude or 🏠 Local AI, whichever model it runs. It doesn't apply to OpenCode. To add it to a machine, copy `hooks` from another machine's `.claude/settings.json`.

A third one, **`watch-reminder`**, refuses nothing. It tells Claude Code to start `watch-pr` after opening a pull request, or when a session is resumed.

On Main Framework, Claude Code also runs `~/.local/bin/agent-context` when a session starts. It comes from my private agentic-workflow repo, and prints the role and instructions of the agent whose project it is. Without that repo, nothing happens.

They catch slips, and can be got around. What really protects things is asking for permission first, and GitHub's rules for `main`.

## Keep it private

This repo is public. Name private notes `something.private.md`, and Git and Stow both skip them.
