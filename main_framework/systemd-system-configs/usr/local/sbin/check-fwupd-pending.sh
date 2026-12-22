#!/bin/bash
STATE_DIR="/var/lib/fwupd-fde-warn"
STATE_FILE="$STATE_DIR/last-notified"
# Only the devices that have an update. The plain text also names the ones that
# are up to date, which set off false alerts
UPDATES=$(fwupdmgr get-updates --json 2>/dev/null | grep '"Name"')

if echo "$UPDATES" | grep -qiE 'system firmware|bios|dbx|kek|uefi ca|"db"'; then
  CURRENT_HASH=$(echo "$UPDATES" | sha256sum | cut -d' ' -f1)
  mkdir -p "$STATE_DIR"
  LAST_HASH=""
  [ -f "$STATE_FILE" ] && LAST_HASH=$(cat "$STATE_FILE")

  if [ "$CURRENT_HASH" != "$LAST_HASH" ]; then
    /usr/local/sbin/ntfy-notify.sh "Firmware update pending" \
      "A BIOS/firmware update is staged on main-framework and will likely break TPM auto-unlock on next reboot. After rebooting and entering your passphrase, re-enroll with: sudo systemd-cryptenroll /dev/nvme0n1p3 --wipe-slot=tpm2 --tpm2-device=auto --tpm2-pcrs=7"
    echo "$CURRENT_HASH" > "$STATE_FILE"
  fi
else
  rm -f "$STATE_FILE"
fi
