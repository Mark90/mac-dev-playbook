#!/bin/bash
set -euo pipefail

TASKDATA="~/Documents/taskwarrior"
DEST="~/Documents/Backups/taskwarrior"
STAMP="$(date +%Y%m%d-%H%M%S)"
LOG="$DEST/backup.log"

notify_error() {
  osascript -e 'display notification "Taskwarrior backup FAILED — see backup.log and launchd.log" with title "com.local.taskwarrior-backup" sound name "Basso"' || true
}
trap notify_error ERR

exec 9>"$DEST/.backup.lock"
if ! flock -n 9; then
  printf '%s Skipping backup, another run still holds the lock.\n' \
    "$(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG"
  exit 0
fi

printf '%s Backup started.\n' "$(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG"

ARCHIVE="$DEST/task-$STAMP.tar.gz"
tar -czf "$ARCHIVE" "$TASKDATA"
SIZE=$(stat -f%z "$ARCHIVE")

find "$DEST" -name 'task-*.tar.gz' -mtime +14 -delete

printf '%s Backup finished successfully: %s (%s bytes).\n' \
  "$(date '+%Y-%m-%d %H:%M:%S')" "$ARCHIVE" "$SIZE" | tee -a "$LOG"
