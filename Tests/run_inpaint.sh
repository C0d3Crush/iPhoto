#!/bin/bash
# Inpaint-Qualität mit echtem Modell gegen Ground Truth. INPAINT_ENGINE=lama|cmt, eigene Bilder: INPAINT_IMAGES=<ordner>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENGINE="${INPAINT_ENGINE:-lama}"
LAMA="${LAMA_MODEL:-$HOME/.iPhoto/LaMa/big-lama.pt}"
CMT="${CMT_DIR:-$HOME/.iPhoto/CMT}"
CKPT="${CMT_CKPT:-$CMT/checkpoints/places2.pth}"
PY="${PYTHON:-/usr/local/bin/python3.10}"

if [ "$ENGINE" = lama ]; then MODEL="$LAMA"; else MODEL="$CKPT"; fi
if [ ! -f "$MODEL" ] || ! "$PY" -c 'import cv2, numpy, torch' 2>/dev/null; then
    echo "SKIP: $ENGINE-Modell oder Python mit torch/cv2/numpy nicht installiert"
    exit 0
fi
[ -x "$ROOT/build/iphoto-cli" ] || { echo "Erst ./build.sh ausführen"; exit 1; }

# Feste Foto-Menge für die Zielwerte: macOS-Schreibtischbilder, lange Kante 3000 px.
PHOTOS="$(mktemp -d)"
trap 'rm -rf "$PHOTOS"' EXIT
for name in "Big Sur Mountains" "Big Sur Road" "Big Sur Shore Rocks" "Big Sur Night Succulents" \
            "Catalina Rock" "The Lake" "The Cliffs" "The Desert" "Tree" "Valley"; do
    src="/System/Library/Desktop Pictures/$name.heic"
    [ -f "$src" ] && sips -s format png -Z 3000 "$src" --out "$PHOTOS/${name// /_}.png" >/dev/null
done

"$PY" "$ROOT/Tests/inpaint_metrics.py" "$ROOT/build/iphoto-cli" "$CMT" "$CKPT" "$PY" "$ENGINE" "$LAMA" "$PHOTOS"
