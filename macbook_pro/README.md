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

```bash
cd ~/.dotfiles/macbook_pro
stow -nv . --target=$HOME
stow -v . --target=$HOME
exec zsh
```

## Notes

- Uses macOS defaults and Homebrew where applicable.
- Keep machine-specific macOS overrides in this folder rather than the root repo.

## GitHub SSH Key

`.ssh/config` gets the key's passphrase from the macOS Keychain. Save it there once:

```bash
ssh-add --apple-use-keychain ~/.ssh/id_ed25519   # or whatever the key is called
ssh -T git@github.com
```

If `~/.ssh/config` already exists, copy the `Host github.com` section into it instead of linking the file with Stow.
