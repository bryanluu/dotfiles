# Prints how this machine is doing. Run by "dotfiles health", here or over SSH
# with machines.sh in front. It only reads, and never asks for a password.
problems=0
ok() { echo "  $*"; }
warn() { problems=1; echo "! $*"; }
has() { command -v "$1" > /dev/null 2>&1; }
PATH=$PATH:/opt/homebrew/bin:/usr/local/bin

# ---- Every machine
used=$(df -Pk ~ | awk 'NR == 2 { sub("%", "", $5); print $5 }')
free=$(df -Pk ~ | awk 'NR == 2 { printf "%d GB", $4 / 1048576 }')
if [ "$used" -ge 90 ]; then warn "disk: $used% used, $free free"; else ok "disk: $used% used, $free free"; fi
ok "up: $(uptime | sed 's/^.*up *//; s/, *[0-9]* user.*//')"

if has systemctl; then
  failed=$({ systemctl --failed --no-legend --plain; systemctl --user --failed --no-legend --plain; } 2>/dev/null | awk '{ print $1 }' | tr '\n' ' ')
  if [ -n "$failed" ]; then warn "failed services: $failed"; else ok "services: none failed"; fi
fi

# As of the last time the system checked, as checking now can need a password
updates=''
if has brew; then updates=$(HOMEBREW_NO_AUTO_UPDATE=1 brew outdated -q 2>/dev/null | wc -l | tr -d ' ')
elif has dnf; then updates=$(dnf -C -q check-upgrade 2>/dev/null | sed '/^Obsoleting/,$d' | grep -c '^[^ ]')
elif has apt-get; then
  waiting=$(apt-get -s dist-upgrade 2>/dev/null | grep '^Inst ')
  updates=$(printf '%s' "$waiting" | grep -c .)
fi
[ -z "$updates" ] || ok "updates waiting: $updates"

if [ "$(uname)" = Darwin ]; then
  if tmutil destinationinfo 2>/dev/null | grep -q '^Name'; then
    last=$(tmutil latestbackup 2>/dev/null | tail -1)
    if [ -n "$last" ]; then ok "last backup: $(basename "$last")"; else warn "last backup: can't tell. Is the backup disk connected?"; fi
  else
    warn "no backups: Time Machine isn't set up"
  fi
elif [ -d /timeshift/snapshots ]; then
  last=$(ls /timeshift/snapshots | sort | tail -1)
  if [ -z "$last" ]; then warn "no Timeshift snapshots"
  elif [ "$(date -d "${last%%_*}" +%s)" -lt "$(date -d '3 days ago' +%s)" ]; then warn "last Timeshift snapshot is old: ${last%%_*}"
  else ok "last snapshot: ${last%%_*} (Timeshift, without your home folder)"; fi
else
  warn "no system backups found"
fi

# ---- The iMac's Mini DisplayPort output only works with a patched graphics driver
# (nouveau), and each patched driver only fits one kernel. Its own screen works without.
# A kernel hook builds it for new kernels, but only for the series its source came from.
# TODO: remove this check once the fix is in Linux Mint's own kernel. The ticket:
# https://app.notion.com/p/43ef662020b181ebac96c22aa5d1177d
check_graphics_driver() {
  local next new version
  # Installed by hand in updates/, or built by DKMS in updates/dkms/
  driver() { modinfo -k "$1" -n nouveau 2>/dev/null | grep "/updates/" > /dev/null; }
  # Will the hook build it for this kernel?
  rebuilds() {
    local only
    [ -x /etc/kernel/postinst.d/nouveau-imac91 ] || return 1
    only=$(cat /usr/src/nouveau-imac91-*/dkms.conf 2>/dev/null | sed -n 's/^BUILD_EXCLUSIVE_KERNEL="\(.*\)"/\1/p' | tail -1)
    [ -n "$only" ] && echo "$1" | grep -E "$only" > /dev/null
  }
  if driver "$(uname -r)"; then ok "graphics: patched driver in use"; else warn "graphics: this kernel, $(uname -r), has no patched driver"; fi
  # The newest installed kernel is the one that starts next
  next=$(for version in /boot/vmlinuz-*; do echo "${version#/boot/vmlinuz-}"; done | sort -V | tail -1)
  new=$(printf '%s\n' "$waiting" | sed -n 's/^Inst linux-image-\([0-9][^ ]*\) .*/\1/p' | tail -1)
  # Only warn about a restart or an update if it would lose the patched driver
  if driver "$next"; then
    [ -z "$new" ] || rebuilds "$new" || warn "graphics: updating would install kernel $new, without the patched driver"
  elif driver "$(uname -r)"; then
    warn "graphics: a restart would use kernel $next, without the patched driver"
  fi
}

# ---- Main Framework unlocks its disk by itself only while the Secure Boot
# settings stay the same. Otherwise it waits for the passphrase, out of reach.
# See main_framework/docs/tpm2-luks-autounlock.md
check_disk_unlock() {
  local safe=1 firmware='system firmware|bios|dbx|kek|uefi ca|"db"' found
  if journalctl -b 0 --no-pager 2>/dev/null | grep "TPM policy does not match current system state" > /dev/null; then
    warn "disk unlock: it needed the passphrase at the last start. Enroll it again first"; safe=''
  fi
  if ! found=$(fwupdmgr get-updates --json 2>/dev/null < /dev/null) || ! printf '%s' "$found" | grep '"Devices"' > /dev/null; then
    warn "disk unlock: couldn't check for firmware updates"; safe=''
  elif printf '%s' "$found" | grep -iE "\"Name\".*($firmware)" > /dev/null; then
    warn "disk unlock: a firmware or Secure Boot update is waiting"; safe=''
  fi
  # States 1 and 4: waiting to be applied, and waiting for a restart. (The
  # "needs-reboot" flag only means the device needs one when it's updated)
  if fwupdmgr get-history --json 2>/dev/null < /dev/null | grep -E '"UpdateState" *: *[14]\b' > /dev/null; then
    warn "disk unlock: a firmware update will be applied at the next restart"; safe=''
  fi
  for check in fwupd-fde-warn.timer tpm-boot-check.service; do
    systemctl is-enabled "$check" > /dev/null 2>&1 || warn "disk unlock: the phone alert $check is off"
  done
  if [ -n "$safe" ]; then ok "restart: should be safe. The disk should unlock by itself"
  else warn "restart: it may stop at the disk passphrase. Someone at home would need to type it"; fi
}

# ---- Ollama's settings must be a copy: /home isn't there yet when a link is read at
# startup, so it's skipped without an error. See main_framework/README.md
check_ollama_settings() {
  local file=ollama.service.d/override.conf
  if [ -L "/etc/systemd/system/$file" ]; then warn "Ollama: its settings are a link, so a restart skips them. Copy the file (see the README)"
  elif ! cmp -s "/etc/systemd/system/$file" ~/.dotfiles/main_framework/systemd-system-configs/$file; then
    warn "Ollama: its settings aren't the ones in the dotfiles. Copy the file (see the README)"
  else ok "Ollama: settings in place"; fi
}

# ---- Main Framework's files are backed up to the MacBook every day. The timer can stop, or
# the MacBook can be off, so go by when it last worked. See main_framework/README.md
check_file_backup() {
  local last when
  if ! last=$(cat ~/.local/state/backup-files/last-backup 2>/dev/null) || [ -z "$last" ] || ! when=$(date -d "$last" +%s 2>/dev/null); then
    warn "file backup: there isn't one yet. See the README"
  elif [ "$when" -lt "$(date -d '3 days ago' +%s)" ]; then warn "file backup: the last one is old, ${last% *}"
  else ok "file backup: $last, on the MacBook"; fi
}

case $(this_machine) in
  hcmc_imac) check_graphics_driver ;;
  main_framework) check_disk_unlock; check_ollama_settings; check_file_backup ;;
esac
[ "$problems" = 1 ] || ok "all good"
