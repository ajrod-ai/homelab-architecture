#!/bin/sh
# Runs inside the restic container.
set -eu

restic snapshots >/dev/null 2>&1 || restic init

restic backup /data/apps /data/dumps \
  --host "$BACKUP_HOST_NAME"

# Retention: 7 daily, 4 weekly, 12 monthly.
restic forget --host "$BACKUP_HOST_NAME" --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --prune

# A cheap integrity check on a slice of the data each night.
restic check --read-data-subset=1/30

# Heartbeat last, and only on success. Silence is the alert.
if [ -n "${MONITOR_PUSH_URL:-}" ]; then
  wget -qO- "${MONITOR_PUSH_URL%%\?*}?status=up&msg=OK" >/dev/null
fi
