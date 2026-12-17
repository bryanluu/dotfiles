# Framework Laptop

Deprecated machine. Keep this folder for reference and use sparingly.

## Prompt

Muted dark grey directory segment to make deprecated status visually obvious.

```zsh
export AGNOSTER_CONTEXT_BG="#000000"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#4B4E53"
export AGNOSTER_DIR_FG="#D0D0D0"
```

## Apply

```bash
cd ~/.dotfiles/framework_laptop
stow -nv . --target=$HOME
stow -v . --target=$HOME
exec zsh
```

## Notes

- Not expected to receive most new changes.
- Avoid relying on this machine for long-lived services or primary work.
