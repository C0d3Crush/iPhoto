#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/build/iphoto-adjustments-test"

CLT="/Library/Developer/CommandLineTools"
if [ -x "$CLT/usr/bin/swiftc" ]; then
    SWIFTC="$CLT/usr/bin/swiftc"
    SDK="$CLT/SDKs/MacOSX.sdk"
    [ -d "$SDK" ] || SDK=$(xcrun --show-sdk-path --sdk macosx 2>/dev/null)
else
    SWIFTC=$(xcrun --find swiftc 2>/dev/null)
    SDK=$(xcrun --show-sdk-path --sdk macosx 2>/dev/null)
fi

ARCH=$(uname -m)
[ "$ARCH" = "arm64" ] && TARGET="arm64-apple-macosx11.0" || TARGET="x86_64-apple-macosx11.0"

echo "==> Kompiliere iphoto-adjustments-test …"
mkdir -p "$ROOT/build"
"$SWIFTC" \
    -target "$TARGET" \
    -sdk "$SDK" \
    -module-name iPhotoAdjustmentsTest \
    -Onone \
    "$ROOT/Sources/Models/AdjustmentState.swift" \
    "$ROOT/Sources/Models/LocalAdjustment.swift" \
    "$ROOT/Sources/Models/AdjustmentHistory.swift" \
    "$ROOT/Sources/Models/TargetScope.swift" \
    "$ROOT/Sources/Models/DuelSides.swift" \
    "$ROOT/Sources/Utilities/CropGeometry.swift" \
    "$ROOT/Sources/Models/MaskStrokes.swift" \
    "$ROOT/Tests/adjustments/main.swift" \
    -o "$BIN"
echo ""

"$BIN"
EXIT=$?

rm -f "$BIN"
exit $EXIT
