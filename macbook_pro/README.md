# MacBook Pro

Primary macOS machine.

## Prompt

2A Soft Rainbow: peach context segment, mint directory segment.

```zsh
export AGNOSTER_CONTEXT_BG="#E89B8C"
export AGNOSTER_CONTEXT_FG="#2B2B2B"
export AGNOSTER_DIR_BG="#A8D5BA"
export AGNOSTER_DIR_FG="#1E2D26"
```

## Apply

See [Install or update](../README.md#install-or-update).

## Notes

- Uses macOS defaults and Homebrew where applicable.
- Keep machine-specific macOS overrides in this folder rather than the root repo.

## GitHub SSH Key

In windows opened on the MacBook, the macOS Keychain keeps the key's passphrase, so it's only asked for once. Over SSH the Keychain is locked, so `.zshrc` connects to the Mac's own SSH agent instead. If the key isn't loaded there yet, it's asked for once, then kept for every session until the next restart. After a restart, someone has to log in at the MacBook before that agent is available.

`~/.ssh/config` isn't in this repo, as it also lists private servers. It needs this section:

```
Host github.com
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519
```

Then run `ssh -T git@github.com` in a window on the MacBook and enter the passphrase once. Don't run the `keychain` tool in `.zshrc`: it starts its own agent and asks again.

## Sending files

In Finder, right-click files, then **Quick Actions → Send to iPad**, **iMac** or **Main Framework**. They go through Tailscale, so no key or passphrase is needed. If an entry is missing, choose **Quick Actions → Customize** and tick it, or log out and back in.

These are Automator workflows in `~/Library/Services`. Each one only runs `send-via-taildrop`. Each workflow is linked as a whole folder, so changes made in Automator show up in this repo.

## AI models

`ask`, `explain` and `draft-commit` use Main Framework's model until this is set up. Install Ollama, among other extras:

```bash
~/.dotfiles/install.sh --extras
```

Keep it running in the background, and get the model, about 8 GB:

```bash
brew services start ollama
ollama pull gemma4:12b
```
