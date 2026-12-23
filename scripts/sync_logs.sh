#!/bin/bash
# Kopiert die letzten 1000 Zeilen des iPhoto-Logs nach logs/latest.log (nur lokal).
# Logs enthalten private Pfade und Namen: nie committen, das Repo ist öffentlich (#205).
# Aufruf: ./scripts/sync_logs.sh

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG_SRC="$HOME/Library/Logs/iPhoto/iPhoto.log"
LOG_DEST="$REPO_ROOT/logs/latest.log"

if [ ! -f "$LOG_SRC" ]; then
    echo "Keine Log-Datei gefunden: $LOG_SRC"
    exit 1
fi

mkdir -p "$REPO_ROOT/logs"
tail -n 1000 "$LOG_SRC" > "$LOG_DEST"
echo "Log lokal kopiert: $LOG_DEST (wird nicht committet)"
