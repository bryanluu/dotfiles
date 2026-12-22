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

## Night Mode & Screen Warmth (Theme Schedule)

Uses the community `xfce-patches` PPA, which adds a **Schedule** tab to **Settings → Appearance** for automatic light/dark switching and color temperature (Night Shift equivalent). Do not run Redshift alongside this.

1. Install the PPA and upgrade:

   ```bash
   sudo add-apt-repository ppa:gtubolcev/xfce-patches
   sudo apt update && sudo apt upgrade -y
   ```

2. Log out and back in (or run `xfsettingsd --replace &`).

3. Open **Settings → Appearance → Schedule**:
   - Enable **Change the style automatically at set times**.
   - Set location to **Asia/Ho_Chi_Minh** (sunrise 06:04, sunset 17:33).
   - **Sunrise:** Light variant / Light color scheme, 6500K.
   - **Sunset:** Dark variant / Dark color scheme, 3500K (warm).

Settings are stored in xfconf under `xsettings` at `/Xfce/ThemeSchedule/*`. To inspect:

```bash
xfconf-query -c xsettings -l | grep ThemeSchedule
```

To revert the PPA later:

```bash
sudo ppa-purge ppa:gtubolcev/xfce-patches
```

## GitHub SSH Key

The key keeps its passphrase, as the disk isn't encrypted and the account is shared. It's asked for the first time GitHub is used after a restart, then kept in memory for every terminal:

- `.zshrc` starts one SSH agent with `keychain --noask`, so opening a terminal never asks.
- `.ssh/config` adds the key to that agent on first use.

## Screenshot Shortcuts (macOS style)

The small Apple keyboard has no Print Screen key, so these use the macOS shortcuts instead. Command acts as Super, and Option as Alt.

- **Command+Shift+3:** save the whole screen to `~/Pictures/Screenshots`
- **Command+Shift+4:** drag to select an area, then save it there
- **Option+Shift+3 or 4:** same, but choose the name and folder
- **Control+Command+Shift+3 or 4:** same, but copy to the clipboard
- **Command+Shift+5:** open the screenshot window (whole screen, active window, area, delay)

All but the last show a notification, with the file's name and folder if it was saved. Press Escape to cancel an area.

With Command, press Shift first. The other way round opens the Whisker menu, which can end up in the picture.

`.local/bin/take-screenshot` does the work, and is linked by Stow. Xfce rewrites its shortcuts file itself, so set the keys with `xfconf-query` instead. Run this in a terminal on the iMac's desktop:

```bash
add() { xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/$1" -n -t string -s "$2"; }
add '<Shift><Super>numbersign' "take-screenshot full save"
add '<Shift><Super>dollar' "take-screenshot area save"
add '<Shift><Alt>numbersign' "take-screenshot full ask"
add '<Shift><Alt>dollar' "take-screenshot area ask"
add '<Primary><Shift><Super>numbersign' "take-screenshot full copy"
add '<Primary><Shift><Super>dollar' "take-screenshot area copy"
add '<Shift><Super>percent' "xfce4-screenshooter"
```

With Shift held, Xfce sees `#`, `$` and `%`, so `<Shift><Super>3` never triggers.

To remove them:

```bash
for key in '<Shift><Super>'{numbersign,dollar,percent} '<Shift><Alt>'{numbersign,dollar} '<Primary><Shift><Super>'{numbersign,dollar}; do
  xfconf-query -c xfce4-keyboard-shortcuts -p "/commands/custom/$key" -r
done
```
