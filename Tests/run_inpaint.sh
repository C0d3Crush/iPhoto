#!/bin/bash
# Inpaint-Qualität mit echtem CMT-Modell (PSNR/SSIM/KL gegen Ground Truth). Eigene Bilder: INPAINT_IMAGES=<ordner>
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CMT="${CMT_DIR:-$HOME/.iPhoto/CMT}"
CKPT="${CMT_CKPT:-$CMT/checkpoints/places2.pth}"
PY="${PYTHON:-/usr/local/bin/python3.10}"

if [ ! -x "$CMT/run_inpaint.sh" ] || [ ! -f "$CKPT" ] || ! "$PY" -c 'import cv2, numpy' 2>/dev/null; then
    echo "SKIP: CMT, Checkpoint oder Python mit cv2/numpy nicht installiert"
    exit 0
fi
[ -x "$ROOT/build/iphoto-cli" ] || { echo "Erst ./build.sh ausführen"; exit 1; }

"$PY" "$ROOT/Tests/inpaint_metrics.py" "$ROOT/build/iphoto-cli" "$CMT" "$CKPT" "$PY"
