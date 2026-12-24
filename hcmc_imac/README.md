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

See [Install or update](../README.md#install-or-update).

## Machine notes

- Boot uses the 64-bit EFI loader (`grubx64.efi`) on `sda1`; Boot-Repair reports locked NVRAM, so the iMac firmware may need manual `EFI Boot` selection after changes.
- Kernel parameter used for stability: `tsc=unstable`. Don't add `nomodeset`: it stops the external display from working.
- Thermal control: `mbpfan` installed and running.
- Remote access: Tailscale plus OpenSSH server (`openssh-server`), with SSH enabled at boot.
- Auto-login is enabled so the node returns to the desktop after power restoration.
- Auto-power-on: `AutoBoot=%03` must be set from a macOS Recovery / macOS installer Terminal via `nvram AutoBoot=%03`; macOS Recovery was overwritten by Linux.
- Check the PRAM battery if NVRAM settings or clock time are lost after full power removal.
- If boot drops to `grub rescue>` or the display freezes, verify EFI loader bitness and re-check `tsc=unstable`.

## TV

A TV works as a second screen, through the Mini DisplayPort and a passive HDMI adapter (UGREEN MD112). Plug or unplug the adapter only with the iMac shut down.

- **Resolution:** 1280x720 at 60 Hz, set in **Settings → Display**. The picture flickers at 1920x1080.
- **Driver:** it needs a patched graphics driver (`nouveau`), as the normal one doesn't find the port. A kernel hook, `/etc/kernel/postinst.d/nouveau-imac91`, builds it for each new 7.0.0 kernel. On any other series, the TV stops working until the driver is updated. The iMac's own screen isn't affected.
- **Check it:** `dotfiles health` warns if a kernel has no patched driver.
- **If the screens stay black:** choose **Advanced options** in the boot menu, then an older kernel.

## Night Mode & Screen Warmth (Theme Schedule)

Uses the community `xfce-patches` PPA, which adds a **Schedule** tab to **Settings → Appearance** for automatic light/dark switching and color temperature (Night Shift equivalent). Do not run Redshift alongside this.

1. Install the PPA and upgrade:

   ```bash
   sudo add-apt-repository ppa:gtubolcev/xfce-patches
   sudo apt update && sudo apt upgrade -y
   ```

   This also installs any new kernel, which can drop the [patched graphics driver](#tv). Run `dotfiles health` first: if it warns about the kernel, update only these packages instead.

2. Log out and back in (or run `xfsettingsd --replace &`).

3. Open **Settings → Appearance → Schedule**:
   - Enable **Change the style automatically at set times**.
   - Set location to **Asia/Ho_Chi_Minh** (sunrise 06:04, sunset 17:33).
   - **Sunrise:** Light variant / Light color scheme, 6500K.
   - **Sunset:** Dark variant / Dark color scheme, 3000K (warm).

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

## Keyboard Shortcuts

Window keys match Main Framework, and screenshot keys match macOS. Command acts as Super, and Option as Alt.

### Windows and apps

- **Command, tapped alone:** Whisker menu
- **Command+Left / Right:** fill that half of the screen
- **Command+Up / Down:** maximize / restore
- **Command+H:** minimize
- **Command+Tab:** switch apps
- **Option+Tab:** switch windows (add Shift to go backwards)
- **Command+`:** switch windows of the same app
- **Control+Option+Left / Right:** change workspace (add Shift to take the window along)
- **Command+A or Space:** search all apps
- **Command+, (comma):** Settings Manager
- **Command+L:** lock the screen

### Screenshots

The small Apple keyboard has no Print Screen key.

- **Command+Shift+3:** save the whole screen to `~/Pictures/Screenshots`
- **Command+Shift+4:** drag to select an area, then save it there
- **Option+Shift+3 or 4:** same, but choose the name and folder
- **Control+Command+Shift+3 or 4:** same, but copy to the clipboard
- **Command+Shift+5:** open the screenshot window (whole screen, active window, area, delay)

All but the last show a notification, with the file's name and folder if it was saved. Press Escape to cancel an area.

### Set up

Run `install.sh` first. It links the files, and offers to install `xcape`, which tells a tap of Command from holding it. Then set the shortcuts in Xfce:

```bash
set-shortcuts
```

Xfce keeps the keys in a file it rewrites itself, so Stow can't link them. To change one, edit `.local/bin/set-shortcuts` and run it again. `set-shortcuts --undo` goes back to Xfce's defaults for these keys.

The window manager only honours one key per action, so `set-shortcuts` removes any other key for the ones it sets, such as the number pad's for tiling.

### Through Jump Desktop

The iPad keeps some Command shortcuts for itself, such as Command+Space and Command+Tab. So in Jump, **use Option wherever a shortcut above says Command**, and the other way round. For example, Option+Left tiles a window, and Option+Shift+3 saves a screenshot.

- **Start menu:** tap Command, as on the iMac.
- **Workspaces:** still Control+Option+Left / Right.

`swap-jump-keys` does this at login, for Jump's virtual keyboard only, so the iMac's own keyboard works as usual even while Jump is connected. `swap-jump-keys --undo` turns it off until the next login.

### Workspace indicator

The panel shows workspaces 1 to 4 next to the menu, with the current one highlighted. Click one to switch. To set it up again:

1. Right-click the panel, then **Panel → Add New Items → Workspace Switcher**.
2. In its properties, turn off the miniature view.
3. Rename the workspaces to 1, 2, 3 and 4 in **Settings → Workspaces**.

## Clipboard and Files

Share text and files with the iPad, through Jump Desktop or Termius.

### Text

- **Copy in tmux:** drag, or press `v` then `y` in copy mode. It reaches both the desktop clipboard, which Jump shares, and the terminal you're connected from, such as Termius.
- **Copy over SSH:** connect from inside tmux here, and text copied in tmux on the other computer, or with `term-copy`, reaches this desktop too.
- **Copy from a command:** `echo hello | term-copy` or `term-copy "hello"`.
- **Copy in an app or terminal window:** as usual. Jump shares the desktop clipboard both ways.
- **Paste from the iPad:** in Jump, Control+V, or Control+Shift+V in the terminal. In Termius, use its own paste.

In tmux, hold Shift while dragging to use the terminal's own selection. Prefix then `P` pastes what was last copied in tmux.

### Files

Jump and Termius don't pass files on, so these use Tailscale (Taildrop):

- **iMac to iPad or iPhone:** right-click a file, then **Send To → iPad** or **iPhone**. Or run `send-via-taildrop ipad FILE...`.
- **iMac to MacBook Pro:** the same, with **Send To → MacBook Pro** or `send-via-taildrop macbook FILE...`. It arrives in `~/Downloads`, and the path it should have there is copied.
- **iMac to Main Framework:** right-click a file, then **Send To → Main Framework**. It goes to `~/Downloads/HCMC-iMac` there over SSH, and its path is copied. `send-via-ssh HOST FILE...` does the same for any computer this one can reach over SSH without a passphrase.
- **iPad to iMac:** in Files, tap **Share → Tailscale**, then the iMac. It's saved in `~/Downloads`, with a notification saying which device sent it. `receive-files` does this in the background, and starts at login.

### Set up

Turn on Taildrop in the Tailscale admin console, then run this before linking the files as above:

```bash
sudo apt install xsel   # install.sh offers this too
sudo tailscale set --operator=$USER   # send and receive without sudo
```

The operator setting also lets this account change Tailscale's settings without `sudo`.

## Browser

Brave is the default browser: in a quick test it loaded Notion faster than Firefox and used less memory when idle. Install it with the [official steps](https://brave.com/linux/), then:

```bash
xdg-settings set default-web-browser brave-browser.desktop
xdg-mime default brave-browser.desktop x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml
```

### Control it from the terminal

[`agent-browser`](https://github.com/vercel-labs/agent-browser) drives Brave from the terminal, or over SSH:

```bash
agent-browser open https://example.com
agent-browser snapshot -i            # list the links and buttons, as @e1, @e2...
agent-browser click @e1
agent-browser screenshot page.png
agent-browser close
```

The window is hidden unless you add `--headed` to `open`. It has its own profile in `~/.local/share/agent-browser/brave`, set in `.agent-browser/config.json`, so it can't use the logins in your normal Brave. Anything you sign in to there stays signed in.

To install it, download `agent-browser-linux-x64` from its [releases](https://github.com/vercel-labs/agent-browser/releases), check it against the checksum listed there, and save it as `~/.local/bin/agent-browser`:

```bash
install -m 755 agent-browser-linux-x64 ~/.local/bin/agent-browser
mkdir -p ~/.local/share/agent-browser
```
