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

## Notes

- It starts without a desktop. To connect with Jump Desktop, run `desktop-on` over SSH first. It asks for your password.
- Treat this as the reference Linux configuration for the repo.
- Review any `systemd/user/` services before applying if you do not want them enabled automatically.
