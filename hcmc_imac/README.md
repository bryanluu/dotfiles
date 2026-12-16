# HCMC iMac

Early 2009 iMac (`iMac9,1`), Intel Core 2 Duo, 4 GB RAM, running Linux Mint 22.3 Xfce. Used as a Tailscale node in Ho Chi Minh City.

## Prompt

Jungle green context bar with lime green directory segment to distinguish Vietnam sessions from other machines.

```zsh
export AGNOSTER_CONTEXT_BG="#004B49"
export AGNOSTER_CONTEXT_FG="#FFFFFF"
export AGNOSTER_DIR_BG="#C7EA46"
export AGNOSTER_DIR_FG="#1A2400"
```

## Apply

```bash
cd ~/.dotfiles/hcmc_imac
stow -nv . --target=$HOME
stow -v . --target=$HOME
exec zsh
```

## Machine notes

- Boot uses the 64-bit EFI loader (`grubx64.efi`) on `sda1`; Boot-Repair reports locked NVRAM, so the iMac firmware may need manual `EFI Boot` selection after changes.
- Kernel parameters used for stability: `nomodeset` and `tsc=unstable`.
- Thermal control: `mbpfan` installed and running.
- Remote access: Tailscale plus OpenSSH server (`openssh-server`), with SSH enabled at boot.
- Auto-login is enabled so the node returns to the desktop after power restoration.
- Auto-power-on: `AutoBoot=%03` must be set from a macOS Recovery / macOS installer Terminal via `nvram AutoBoot=%03`; macOS Recovery was overwritten by Linux.
- Check the PRAM battery if NVRAM settings or clock time are lost after full power removal.
- If boot drops to `grub rescue>` or the display freezes, verify EFI loader bitness and re-check `nomodeset` / `tsc=unstable`.
