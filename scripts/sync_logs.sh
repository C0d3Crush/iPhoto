#!/bin/bash
# Pusht anonymisierte Bildwechsel-Latenzen für Remote-Agents. Das Repo ist öffentlich:
# nur Datum, Ladepfad und Millisekunden verlassen den Rechner, nie ganze Logzeilen (#205).
# Aufruf: ./scripts/sync_logs.sh [--dry-run]

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="${IPHOTO_LOG_DIR:-$HOME/Library/Logs/iPhoto}"
DEST="logs/switch_metrics.txt"

if ! ls "$LOG_DIR"/iPhoto*.log >/dev/null 2>&1; then
    echo "Keine Log-Datei gefunden in: $LOG_DIR" >&2
    exit 1
fi

# Positivliste: nur exakt passende SWITCH-Zeilen, Dateiname und Rest werden verworfen.
# Alle Logdateien: die neueste enthält oft keine Messungen. Zeitstempel vorn → sort ist chronologisch.
METRICS=$(cat "$LOG_DIR"/iPhoto*.log | LC_ALL=C sort | LC_ALL=C sed -nE 's/^\[([0-9]{4}-[0-9]{2}-[0-9]{2}) [0-9:.]+\] \[INFO \] \[ImageLoadingOrchestrator\.[^]]*\] SWITCH ([a-z-]+) ([0-9]+\.[0-9]) ms.*/\1 SWITCH \2 \3 ms/p' | tail -n 1000)

if [ -z "$METRICS" ]; then
    echo "Keine SWITCH-Messungen in: $LOG_DIR"
    exit 0
fi

if [ "${1:-}" = "--dry-run" ]; then
    printf '%s\n' "$METRICS"
    exit 0
fi

cd "$REPO_ROOT"
printf '%s\n' "$METRICS" > "$DEST"
git add "$DEST"
if git diff --cached --quiet -- "$DEST"; then
    echo "Keine neuen Messungen — nichts zu committen."
    exit 0
fi

git commit -m "chore: SWITCH-Metriken aktualisiert ($(date '+%Y-%m-%d'))" -- "$DEST"
git push origin main
echo "Metriken gepusht."
