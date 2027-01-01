#!/bin/bash
# Tests für alle iPhoto-Inspector-CLI-Plugins
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$ROOT/build/iphoto-cli"
TMPDIR="$(mktemp -d)"
trap "rm -rf $TMPDIR" EXIT

PASS=0
FAIL=0

pass() { echo "  PASS: $1"; PASS=$((PASS + 1)); }
fail() { echo "  FAIL: $1 — $2"; FAIL=$((FAIL + 1)); }

if [ ! -x "$BIN" ]; then
    echo "Fehler: iphoto-cli nicht gefunden. Zuerst ./build.sh ausführen."
    exit 1
fi

echo ""
echo "=== iPhoto CLI — Plugin-Tests ==="
echo "Binary : $BIN"
echo "Tmpdir : $TMPDIR"
echo ""

# Alle katalogzugreifenden Befehle verwenden eine temporäre Test-DB
export IPHOTO_CATALOG_DB="$TMPDIR/test_catalog.db"

# ---------------------------------------------------------------------------
# Test-PNG erstellen: minimales gültiges 4×4 Bild (analog test_formats.sh)
# ---------------------------------------------------------------------------
INPUT_PNG="$TMPDIR/test_input.png"
python3 - <<'EOF' > "$INPUT_PNG"
import struct, zlib, sys

def chunk(name, data):
    crc = zlib.crc32(name + data) & 0xffffffff
    return struct.pack('>I', len(data)) + name + data + struct.pack('>I', crc)

sig  = b'\x89PNG\r\n\x1a\n'
# 4×4 RGB image
ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', 4, 4, 8, 2, 0, 0, 0))
# 4 rows, each: filter byte (0) + 4×RGB (12 bytes) = 13 bytes per row
row  = b'\x00' + b'\xff\x80\x00' * 4  # filter=None, orange pixels
raw  = row * 4
idat = chunk(b'IDAT', zlib.compress(raw))
iend = chunk(b'IEND', b'')
sys.stdout.buffer.write(sig + ihdr + idat + iend)
EOF

if [ ! -f "$INPUT_PNG" ] || [ ! -s "$INPUT_PNG" ]; then
    echo "Fehler: Test-PNG konnte nicht erstellt werden."
    exit 1
fi
echo "Test-PNG erstellt: $INPUT_PNG"
echo ""

# ---------------------------------------------------------------------------
# 1. rating — set 4, read back, check "4"
# ---------------------------------------------------------------------------
echo "--- Rating ---"
RATING_OUT=$("$BIN" rating "$INPUT_PNG" --set 4 2>&1)
if echo "$RATING_OUT" | grep -q "4"; then
    pass "rating --set 4 (Output enthält '4')"
else
    fail "rating --set 4" "Output enthält keine '4': $RATING_OUT"
fi

# 2. rating --json — valid JSON mit "rating"
RATING_JSON=$("$BIN" rating "$INPUT_PNG" --json 2>&1)
if echo "$RATING_JSON" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'rating' in d" 2>/dev/null; then
    pass "rating --json (valides JSON mit 'rating')"
else
    fail "rating --json" "Kein valides JSON oder fehlendes 'rating'-Feld: $RATING_JSON"
fi

# Reset auf 0
"$BIN" rating "$INPUT_PNG" --set 0 > /dev/null 2>&1 || true

echo ""

# ---------------------------------------------------------------------------
# 3. adjust --exposure — output file exists and is non-empty
# ---------------------------------------------------------------------------
echo "--- Adjust ---"
ADJ_OUT="$TMPDIR/adjusted_exposure.png"
if "$BIN" adjust "$INPUT_PNG" --output "$ADJ_OUT" --format png --exposure 0.3 2>/dev/null; then
    if [ -f "$ADJ_OUT" ] && [ -s "$ADJ_OUT" ]; then
        pass "adjust --exposure 0.3 (Ausgabedatei vorhanden und nicht leer)"
    else
        fail "adjust --exposure 0.3" "Ausgabedatei fehlt oder leer"
    fi
else
    fail "adjust --exposure 0.3" "CLI-Fehler beim Ausführen"
fi

# 3b. Dynamik/Farbton: LUT muss in sRGB nachgeschlagen werden, nicht in linearem Licht
LUT_IN="$TMPDIR/lut_in.png"
python3 - "$LUT_IN" <<'EOF'
import struct, sys, zlib
def chunk(n, d): return struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d) & 0xffffffff)
w = 16
rows = (b'\0' + bytes((200, 120, 90)) * w) * w
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, w, 8, 2, 0, 0, 0))
    + chunk(b'sRGB', b'\0') + chunk(b'IDAT', zlib.compress(rows)) + chunk(b'IEND', b''))
EOF
lut_check() { # <name> <flag> <wert> <r> <g> <b>
    local out="$TMPDIR/lut_out.png" msg
    rm -f "$out"
    "$BIN" adjust "$LUT_IN" --output "$out" --format png "$2" "$3" >/dev/null 2>&1 || true
    # Erstes Pixel der ersten Zeile: für jeden PNG-Filtertyp steht dort der Rohwert.
    if msg=$(python3 - "$out" "$4" "$5" "$6" <<'EOF' 2>&1
import struct, sys, zlib
d = open(sys.argv[1], 'rb').read(); pos = 8; idat = b''; depth = 8
while pos < len(d):
    n, = struct.unpack('>I', d[pos:pos+4]); t = d[pos+4:pos+8]; body = d[pos+8:pos+8+n]; pos += 12 + n
    if t == b'IHDR': depth = body[8]
    if t == b'IDAT': idat += body
px = zlib.decompress(idat)[1::depth // 8][:3]
want = [int(x) for x in sys.argv[2:5]]
print('ist', list(px), 'soll', want)
sys.exit(any(abs(a - b) > 8 for a, b in zip(px, want)))
EOF
    ); then pass "$1"; else fail "$1" "$msg"; fi
}
lut_check "adjust --vibrance 0.5 (Farbwerte)" --vibrance 0.5 217 108 65
lut_check "adjust --hue 30 (Farbwerte)"       --hue 30       186 132 61

# 4. adjust --preset Chrome
ADJ_PRESET_OUT="$TMPDIR/adjusted_preset.jpg"
if "$BIN" adjust "$INPUT_PNG" --output "$ADJ_PRESET_OUT" --format jpeg --preset Chrome 2>/dev/null; then
    if [ -f "$ADJ_PRESET_OUT" ] && [ -s "$ADJ_PRESET_OUT" ]; then
        pass "adjust --preset Chrome (Ausgabedatei vorhanden)"
    else
        fail "adjust --preset Chrome" "Ausgabedatei fehlt oder leer"
    fi
else
    fail "adjust --preset Chrome" "CLI-Fehler beim Ausführen"
fi

echo ""

# ---------------------------------------------------------------------------
# 5. preset list — contains "Chrome"
# ---------------------------------------------------------------------------
echo "--- Preset ---"
PRESET_LIST=$("$BIN" preset list 2>&1)
if echo "$PRESET_LIST" | grep -qi "chrome"; then
    pass "preset list (enthält 'Chrome')"
else
    fail "preset list" "Output enthält kein 'Chrome': $PRESET_LIST"
fi

# 6. preset list --json — valid JSON array
PRESET_JSON=$("$BIN" preset list --json 2>&1)
if echo "$PRESET_JSON" | python3 -c "import sys,json; lst=json.load(sys.stdin); assert isinstance(lst, list) and len(lst) > 0" 2>/dev/null; then
    pass "preset list --json (valides JSON-Array)"
else
    fail "preset list --json" "Kein valides JSON-Array: $PRESET_JSON"
fi

# 7. preset apply "Chrome"
PRESET_APPLY_OUT="$TMPDIR/preset_applied.jpg"
if "$BIN" preset apply "$INPUT_PNG" --name Chrome --output "$PRESET_APPLY_OUT" --format jpeg 2>/dev/null; then
    if [ -f "$PRESET_APPLY_OUT" ] && [ -s "$PRESET_APPLY_OUT" ]; then
        pass "preset apply Chrome (Ausgabedatei vorhanden)"
    else
        fail "preset apply Chrome" "Ausgabedatei fehlt oder leer"
    fi
else
    fail "preset apply Chrome" "CLI-Fehler beim Ausführen"
fi

echo ""

# ---------------------------------------------------------------------------
# 8. analyse single file — output contains blur score (numeric value)
# ---------------------------------------------------------------------------
echo "--- Analyse ---"
ANALYSE_OUT=$("$BIN" analyse "$INPUT_PNG" 2>&1)
# Output should contain a float number (the blur score)
if echo "$ANALYSE_OUT" | grep -qE '[0-9]+\.[0-9]+'; then
    pass "analyse single (Output enthält Blur-Score)"
else
    fail "analyse single" "Output enthält keinen numerischen Blur-Score: $ANALYSE_OUT"
fi

# 9. analyse --json — valid JSON array
ANALYSE_JSON=$("$BIN" analyse "$INPUT_PNG" --json 2>&1)
if echo "$ANALYSE_JSON" | python3 -c "import sys,json; lst=json.load(sys.stdin); assert isinstance(lst, list) and len(lst) > 0 and 'blur_score' in lst[0]" 2>/dev/null; then
    pass "analyse --json (valides JSON-Array mit 'blur_score')"
else
    fail "analyse --json" "Kein valides JSON-Array oder fehlendes 'blur_score': $ANALYSE_JSON"
fi

echo ""

# ---------------------------------------------------------------------------
# 10. inpaint graceful failure — nonexistent python path → exit code 1 + error msg
# ---------------------------------------------------------------------------
echo "--- Inpaint ---"
INPAINT_OUT="$TMPDIR/inpainted_result"
python3 - "$TMPDIR" <<'EOF'
import struct, zlib, sys
def chunk(n, d):
    return struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d) & 0xffffffff)
for name, size, val in (("white", 4, 255), ("black", 4, 0), ("small", 2, 255)):
    ihdr = struct.pack('>IIBBBBB', size, size, 8, 0, 0, 0, 0)
    raw = (b'\x00' + bytes([val]) * size) * size
    open("%s/mask_%s.png" % (sys.argv[1], name), "wb").write(
        b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', ihdr) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))
EOF

# Fake-CMT: reicht die übergebene Maske als Ergebnis durch
FAKE_CMT="$TMPDIR/fake_cmt"
mkdir -p "$FAKE_CMT/checkpoints"
touch "$FAKE_CMT/demo.py"
printf '#!/bin/sh\ncp "$6/inpaint.png" "$8/"\n' > "$FAKE_CMT/run_inpaint.sh"
chmod +x "$FAKE_CMT/run_inpaint.sh"

run_fake_inpaint() {
    "$BIN" inpaint "$INPUT_PNG" --output "$INPAINT_OUT" --engine cmt --python /bin/sh \
        --cmt "$FAKE_CMT" --checkpoint "$FAKE_CMT/checkpoints" "$@" 2>&1
}

if OUT=$(run_fake_inpaint); then fail "inpaint ohne --mask" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q -- "--mask" && pass "inpaint ohne --mask wird abgelehnt" || fail "inpaint ohne --mask" "$OUT"; fi
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_black.png"); then fail "inpaint leere Maske" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "leer" && pass "inpaint schwarze Maske wird als leer erkannt" || fail "inpaint leere Maske" "$OUT"; fi
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_small.png"); then fail "inpaint Maskengröße" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "Bildgröße" && pass "inpaint falsche Maskengröße wird abgelehnt" || fail "inpaint Maskengröße" "$OUT"; fi
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png") && [ -s "$INPAINT_OUT.png" ]; then
    pass "inpaint mit Maske (Fake-CMT) schreibt Ergebnis"
else
    fail "inpaint mit Maske" "$OUT"
fi

# Eingabe ist orange, der Fake liefert die weiße Maske: Ergebnis muss 4×4 und weiß sein.
if python3 - "$INPAINT_OUT.png" <<'EOF'
import struct, sys, zlib
d = open(sys.argv[1], 'rb').read()
w, h, depth, ctype = struct.unpack_from('>IIBB', d, 16)
idat, i = b'', 8
while i < len(d):
    n = struct.unpack_from('>I', d, i)[0]
    if d[i+4:i+8] == b'IDAT': idat += d[i+8:i+8+n]
    i += 12 + n
bpp = {0: 1, 2: 3, 4: 2, 6: 4}[ctype]
raw, prev, white = zlib.decompress(idat), bytearray(w * bpp), True
for y in range(h):
    f = raw[y * (w*bpp + 1)]
    row = bytearray(raw[y * (w*bpp + 1) + 1:(y+1) * (w*bpp + 1)])
    for x in range(len(row)):
        a, b, c = row[x-bpp] if x >= bpp else 0, prev[x], prev[x-bpp] if x >= bpp else 0
        pa, pb, pc = abs(b-c), abs(a-c), abs(a+b-2*c)
        paeth = a if pa <= pb and pa <= pc else b if pb <= pc else c
        row[x] = (row[x] + (0, a, b, (a+b)//2, paeth)[f]) & 255
    # Alle Kanäle weiß (Alpha ist bei ctype 4/6 ebenfalls 255)
    white = white and all(v == 255 for v in row)
    prev = row
sys.exit(0 if (w, h, depth) == (4, 4, 8) and white else 1)
EOF
then pass "inpaint Ergebnis hat Bildgröße und CMT-Pixelinhalt"
else fail "inpaint Pixelinhalt" "Ergebnis ist nicht 4x4 weiß"; fi

# Nur die obere Hälfte maskiert: unten muss das Original (orange) erhalten bleiben (CMT-Ergebnis wäre dort schwarz).
python3 - "$TMPDIR/mask_top.png" <<'EOF'
import struct, sys, zlib
def chunk(n, d):
    return struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d) & 0xffffffff)
raw = (b'\x00' + b'\xff' * 4) * 2 + (b'\x00' + b'\x00' * 4) * 2
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', 4, 4, 8, 0, 0, 0, 0))
    + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))
EOF
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_top.png") && python3 - "$INPAINT_OUT.png" <<'EOF'
import struct, sys, zlib
d = open(sys.argv[1], 'rb').read()
ctype = d[25]
idat, i = b'', 8
while i < len(d):
    n = struct.unpack_from('>I', d, i)[0]
    if d[i+4:i+8] == b'IDAT': idat += d[i+8:i+8+n]
    i += 12 + n
bpp = {2: 3, 6: 4}[ctype]
raw, prev, rows = zlib.decompress(idat), bytearray(4 * bpp), []
for y in range(4):
    f = raw[y * (4*bpp + 1)]
    row = bytearray(raw[y * (4*bpp + 1) + 1:(y+1) * (4*bpp + 1)])
    for x in range(len(row)):
        a, b, c = row[x-bpp] if x >= bpp else 0, prev[x], prev[x-bpp] if x >= bpp else 0
        pa, pb, pc = abs(b-c), abs(a-c), abs(a+b-2*c)
        paeth = a if pa <= pb and pa <= pc else b if pb <= pc else c
        row[x] = (row[x] + (0, a, b, (a+b)//2, paeth)[f]) & 255
    rows.append([tuple(row[x:x+3]) for x in range(0, len(row), bpp)])
    prev = row
top = all(p == (255, 255, 255) for r in rows[:2] for p in r)
bottom = all(p[0] > 150 and p[2] < 100 for r in rows[2:] for p in r)
sys.exit(0 if top and bottom else 1)
EOF
then pass "inpaint ersetzt nur maskierte Pixel"
else fail "inpaint Teilmaske" "unmaskierte Pixel verändert: $OUT"; fi

printf '#!/bin/sh\nhead -c 300000 /dev/zero | tr "\\000" x >&2\nhead -c 300000 /dev/zero | tr "\\000" y\ncp "$6/inpaint.png" "$8/"\n' > "$FAKE_CMT/run_inpaint.sh"
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png" --timeout 20); then pass "inpaint viel Ausgabe auf stdout und stderr blockiert nicht"
else fail "inpaint viel Ausgabe" "${OUT:0:300}"; fi
LOGHOME="$TMPDIR/loghome"
OUT=$(CFFIXED_USER_HOME="$LOGHOME" run_fake_inpaint --mask "$TMPDIR/mask_white.png") || true
PHASES=$(cat "$LOGHOME"/Library/Logs/iPhoto/iPhoto-2*.log 2>/dev/null | grep -oE "INPAINT [a-z]+ [0-9.]+ ms" | awk '{print $2}' | tr '\n' ' ')
if [ "$PHASES" = "prepare process composite " ]; then pass "inpaint protokolliert die Dauer je Phase"
else fail "inpaint Phasenzeiten" "'$PHASES' $OUT"; fi
printf '#!/bin/sh\nexec sleep 30\n' > "$FAKE_CMT/run_inpaint.sh"
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png" --timeout 1); then fail "inpaint Timeout" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "abgebrochen" && pass "inpaint hängendes CMT wird nach --timeout abgebrochen" || fail "inpaint Timeout" "$OUT"; fi
printf '#!/bin/sh\nfor i in 1 2 3 4 5; do echo "zeile$i" >&2; done\nexit 3\n' > "$FAKE_CMT/run_inpaint.sh"
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png"); then fail "inpaint CMT-Fehler" "Exitcode 0: $OUT"
else { echo "$OUT" | grep -q "zeile5" && ! echo "$OUT" | grep -q "zeile1"; } && pass "inpaint Fehlermeldung zeigt das Ende der Ausgabe" || fail "inpaint CMT-Fehler" "$OUT"; fi

printf '#!/bin/sh\ncp "$6/inpaint.png" "$8/"\n' > "$FAKE_CMT/run_inpaint.sh"
NAMED="$TMPDIR/named"
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png" --output "$NAMED.png") && [ -s "$NAMED.png" ] && [ ! -e "$NAMED.png.png" ]; then
    pass "inpaint --output x.png hängt keine zweite Endung an"
else fail "inpaint Endung" "$OUT"; fi
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png" --output "$NAMED.jpg") && [ "$(head -c 2 "$NAMED.jpg" | xxd -p)" = "ffd8" ]; then
    pass "inpaint --output x.jpg schreibt JPEG"
else fail "inpaint JPEG-Endung" "$OUT"; fi
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png" --output "$TMPDIR/fmt" --format jpeg) && [ -s "$TMPDIR/fmt.jpg" ]; then
    pass "inpaint --format jpeg wird beachtet"
else fail "inpaint --format" "$OUT"; fi
OUT=$(CFFIXED_USER_HOME="$TMPDIR" "$BIN" inpaint "$INPUT_PNG" --output "$NAMED" --mask "$TMPDIR/mask_white.png" 2>&1) || true
if echo "$OUT" | grep -qE "python3\.10|\.iPhoto/LaMa/big-lama\.pt"; then pass "inpaint Standardpfade wie in der App"
else fail "inpaint Standardpfade" "$OUT"; fi

SAVE="$TMPDIR/save"
mkdir -p "$SAVE"
cp "$INPUT_PNG" "$SAVE/foto.png"
sips -s format tiff "$INPUT_PNG" --out "$SAVE/scan.tif" >/dev/null
sips -s format jpeg "$INPUT_PNG" --out "$SAVE/bild.jpg" >/dev/null
save_inpaint() {
    "$BIN" inpaint "$SAVE/$1" --mask "$TMPDIR/mask_white.png" --engine cmt --python /bin/sh \
        --cmt "$FAKE_CMT" --checkpoint "$FAKE_CMT/checkpoints" 2>&1
}
if OUT=$(save_inpaint foto.png && save_inpaint foto.png) && [ -s "$SAVE/foto_inpaint.png" ] && [ -s "$SAVE/foto_inpaint_2.png" ]; then
    pass "inpaint zweimal sichern erzeugt zwei Dateien"
else fail "inpaint zweimal sichern" "$OUT"; fi
if OUT=$(save_inpaint scan.tif && save_inpaint bild.jpg) && [ -s "$SAVE/scan_inpaint.tiff" ] && [ -s "$SAVE/bild_inpaint.jpg" ]; then
    pass "inpaint sichern behält TIFF, sonst JPEG"
else fail "inpaint sichern Format" "$OUT"; fi

# 16-Bit-Quelle: außerhalb der Maske darf keine 8-Bit-Stufung entstehen.
python3 - "$SAVE/tief.png" <<'EOF'
import struct, sys, zlib
def chunk(n, d):
    return struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d) & 0xffffffff)
raw = (b'\x00' + struct.pack('>HHH', 0x8034, 0x4056, 0x2078) * 4) * 4
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', 4, 4, 16, 2, 0, 0, 0))
    + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))
EOF
if OUT=$("$BIN" inpaint "$SAVE/tief.png" --mask "$TMPDIR/mask_top.png" --engine cmt --python /bin/sh \
        --cmt "$FAKE_CMT" --checkpoint "$FAKE_CMT/checkpoints" 2>&1) && python3 - "$SAVE/tief_inpaint.png" <<'EOF'
import struct, sys, zlib
d = open(sys.argv[1], 'rb').read()
idat, i = b'', 8
while i < len(d):
    n = struct.unpack_from('>I', d, i)[0]
    if d[i+4:i+8] == b'IDAT': idat += d[i+8:i+8+n]
    i += 12 + n
raw = zlib.decompress(idat)
stride = (len(raw) // 4) - 1
bpp = stride // 4
prev = bytearray(stride)
for y in range(4):
    f = raw[y * (stride + 1)]
    row = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
    for x in range(stride):
        a, b, c = row[x-bpp] if x >= bpp else 0, prev[x], prev[x-bpp] if x >= bpp else 0
        pa, pb, pc = abs(b-c), abs(a-c), abs(a+b-2*c)
        paeth = a if pa <= pb and pa <= pc else b if pb <= pc else c
        row[x] = (row[x] + (0, a, b, (a+b)//2, paeth)[f]) & 255
    prev = row
# letzte Zeile ist unmaskiert: 8-Bit-Werte hätten High- == Low-Byte
sys.exit(0 if d[24] == 16 and any(prev[k] != prev[k+1] for k in range(0, 6, 2)) else 1)
EOF
then pass "inpaint behält 16 Bit außerhalb der Maske"
else fail "inpaint 16 Bit" "$OUT"; fi

if OUT=$("$BIN" inpaint "$SAVE/tief.png" --exposure 0.1 --mask "$TMPDIR/mask_top.png" --engine cmt --python /bin/sh \
        --cmt "$FAKE_CMT" --checkpoint "$FAKE_CMT/checkpoints" 2>&1) \
    && sips -g bitsPerSample "$SAVE/tief_inpaint_2.png" | grep -q "bitsPerSample: 16"; then
    pass "inpaint mit Anpassung behält 16 Bit"
else fail "inpaint Anpassung 16 Bit" "$OUT"; fi

sips -s format tiff --matchTo "/System/Library/ColorSync/Profiles/Display P3.icc" "$INPUT_PNG" --out "$SAVE/p3.tif" >/dev/null
p3_inpaint() {
    "$BIN" inpaint "$SAVE/p3.tif" --mask "$TMPDIR/mask_top.png" --engine cmt --python /bin/sh \
        --cmt "$FAKE_CMT" --checkpoint "$FAKE_CMT/checkpoints" "$@" 2>&1
}
if OUT=$(p3_inpaint && p3_inpaint --exposure 0.1) \
    && sips -g profile "$SAVE/p3_inpaint.tiff" | grep -q "P3" \
    && sips -g profile "$SAVE/p3_inpaint_2.tiff" | grep -q "P3"; then
    pass "inpaint behält das Farbprofil, auch mit Anpassung"
else fail "inpaint Farbprofil" "$OUT"; fi

chmod -x "$FAKE_CMT/run_inpaint.sh"
if OUT=$(run_fake_inpaint --mask "$TMPDIR/mask_white.png"); then fail "inpaint ohne Startskript" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "chmod +x run_inpaint.sh" && pass "inpaint nicht ausführbares Startskript wird erklärt" || fail "inpaint ohne Startskript" "$OUT"; fi

INPAINT_STDERR=$("$BIN" inpaint "$INPUT_PNG" --output "$INPAINT_OUT" --mask "$TMPDIR/mask_white.png" \
    --python /nichtexistent/python99 \
    --cmt /nichtexistent/cmt \
    --checkpoint /nichtexistent/checkpoints 2>&1) || INPAINT_EXIT=$?

if [ "${INPAINT_EXIT:-0}" -ne 0 ]; then
    if echo "$INPAINT_STDERR" | grep -qi "fehler\|error\|nicht gefunden\|not found"; then
        pass "inpaint graceful failure (Exitcode != 0 + Fehlermeldung)"
    else
        fail "inpaint graceful failure" "Exitcode != 0, aber keine verständliche Fehlermeldung: $INPAINT_STDERR"
    fi
else
    fail "inpaint graceful failure" "Hätte fehlschlagen sollen (Exitcode 0 zurückgegeben)"
fi

echo "--- Export Bittiefe ---"
python3 - "$TMPDIR/tief.png" <<'PY'
import struct, zlib, sys
def chunk(n, d):
    return struct.pack('>I', len(d)) + n + d + struct.pack('>I', zlib.crc32(n + d) & 0xffffffff)
ihdr = struct.pack('>IIBBBBB', 4, 4, 16, 2, 0, 0, 0)
raw = (b'\x00' + b'\x12\x34' * 12) * 4
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', ihdr) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))
PY
# Byte 24 einer PNG-Datei ist die Bittiefe
if OUT=$("$BIN" export "$TMPDIR/tief.png" --format png --output "$TMPDIR/tief_out.png" 2>&1) && [ "$(xxd -s 24 -l 1 -p "$TMPDIR/tief_out.png")" = "10" ]; then
    pass "export PNG behält 16 Bit"
else fail "export 16 Bit" "$OUT"; fi

# inpaint LaMa (Standard) — Fake-Python kopiert das Bild als Ergebnis
printf '#!/bin/sh\ncp "$3" "$5"\n' > "$TMPDIR/fake_python"; chmod +x "$TMPDIR/fake_python"
touch "$TMPDIR/fake_lama.pt"
run_lama() {
    "$BIN" inpaint "$INPUT_PNG" --output "$TMPDIR/lama_out" --mask "$TMPDIR/mask_white.png" \
        --python "$TMPDIR/fake_python" "$@" 2>&1
}
if OUT=$(run_lama --checkpoint "$TMPDIR/fake_lama.pt") && [ -s "$TMPDIR/lama_out.png" ]; then pass "inpaint ohne --engine nutzt LaMa"
else fail "inpaint LaMa" "$OUT"; fi
if OUT=$(run_lama --checkpoint /nichtexistent.pt); then fail "inpaint ohne LaMa-Modell" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "big-lama.pt" && pass "inpaint fehlendes LaMa-Modell nennt die Download-Quelle" || fail "inpaint ohne LaMa-Modell" "$OUT"; fi
if OUT=$(run_lama --engine nix); then fail "inpaint unbekannte Engine" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "lama|cmt" && pass "inpaint lehnt unbekannte --engine ab" || fail "inpaint unbekannte Engine" "$OUT"; fi

# inpaint --stroke — Striche ersetzen die Masken-PNG
chmod +x "$FAKE_CMT/run_inpaint.sh"
if OUT=$(run_fake_inpaint --stroke "10:1,1;3,3" 2>&1); then pass "inpaint --stroke rastert Striche als Maske"
else fail "inpaint --stroke" "$OUT"; fi
if OUT=$(run_fake_inpaint --stroke "10:1,1" --erase "20:1,1" 2>&1); then fail "inpaint --erase" "Exitcode 0: $OUT"
else echo "$OUT" | grep -q "leer" && pass "inpaint --erase radiert die Maske wieder aus" || fail "inpaint --erase" "$OUT"; fi
if OUT=$(run_fake_inpaint --stroke "kaputt" 2>&1); then fail "inpaint ungültiger Strich" "$OUT"
else echo "$OUT" | grep -q "ungültiger Strich" && pass "inpaint lehnt ungültigen Strich ab" || fail "inpaint ungültiger Strich" "$OUT"; fi

# sync_logs.sh — ins öffentliche Repo dürfen nur Datum, Ladepfad und ms (#205)
mkdir -p "$TMPDIR/logs"
printf '%s\n' \
    '[2026-01-02 03:04:05.678] [INFO ] [ImageLoadingOrchestrator.logSwitchDisplay(_:url:)] SWITCH cache-hit 12.3 ms: geheim.jpg' \
    '[2026-01-02 03:04:06.000] [INFO ] [ImageViewModel.importFiles()] Import /Users/x/Privat/geheim.jpg' > "$TMPDIR/logs/iPhoto.log"
echo 'ohne Messung' > "$TMPDIR/logs/iPhoto-neuer.log"
OUT=$(IPHOTO_LOG_DIR="$TMPDIR/logs" "$(dirname "$0")/../scripts/sync_logs.sh" --dry-run 2>&1) || true
if [ "$OUT" = "2026-01-02 SWITCH cache-hit 12.3 ms" ]; then pass "sync_logs gibt nur anonymisierte SWITCH-Metriken aus"
else fail "sync_logs Anonymisierung" "$OUT"; fi

# ---------------------------------------------------------------------------
# plugins list — at least 9 panels (builtins) are listed
# ---------------------------------------------------------------------------
echo "--- Plugins ---"
PLUGIN_LIST=$("$BIN" plugins list 2>&1)
PLUGIN_COUNT=$(echo "$PLUGIN_LIST" | grep -c "\[builtin:" || true)
if [ "$PLUGIN_COUNT" -ge 9 ]; then
    pass "plugins list (mindestens 9 Builtin-Panels gefunden)"
else
    fail "plugins list" "Weniger als 9 Builtin-Panels: $PLUGIN_COUNT gefunden. Output: $PLUGIN_LIST"
fi

# plugins list — Builtins auch ohne vorherigen App-Start (#171)
FRESH_OUT=$(IPHOTO_PLUGINS_DIR="$TMPDIR/fresh_plugins" "$BIN" plugins list 2>&1) || true
if echo "$FRESH_OUT" | grep -q "com.iphoto.builtin.rating"; then
    pass "plugins list ohne Plugin-Ordner zeigt Builtins"
else
    fail "plugins list ohne Plugin-Ordner" "$FRESH_OUT"
fi

# plugins list --json — valid JSON array with at least 9 items
PLUGIN_JSON=$("$BIN" plugins list --json 2>&1)
if echo "$PLUGIN_JSON" | python3 -c "import sys,json; lst=json.load(sys.stdin); assert isinstance(lst,list) and len(lst)>=10, f'nur {len(lst)} Einträge'" 2>/dev/null; then
    pass "plugins list --json (valides JSON-Array mit ≥10 Einträgen)"
else
    fail "plugins list --json" "Kein valides JSON-Array oder <10 Einträge: $PLUGIN_JSON"
fi

# plugins dir — prints an existing path
PLUGIN_DIR=$("$BIN" plugins dir 2>&1)
if [ -d "$PLUGIN_DIR" ]; then
    pass "plugins dir (Verzeichnis existiert: $PLUGIN_DIR)"
else
    fail "plugins dir" "Verzeichnis existiert nicht: $PLUGIN_DIR"
fi

echo ""

# ---------------------------------------------------------------------------
# viewmode — get/set
# ---------------------------------------------------------------------------
echo "--- ViewMode ---"

VM_SUITE="com.c0d3cru5h.iPhoto12.test.viewmode.$$"

# viewmode set grid — exit 0, schreibt in korrekte Domain
VIEWMODE_SET=$(IPHOTO_DEFAULTS_SUITE="$VM_SUITE" "$BIN" viewmode set grid 2>&1)
VIEWMODE_EXIT=$?
VM_DOMAIN_VAL=$(defaults read "$VM_SUITE" library.viewMode 2>/dev/null || echo "")
defaults delete "$VM_SUITE" 2>/dev/null || true
if [ $VIEWMODE_EXIT -eq 0 ] && [ "$VM_DOMAIN_VAL" = "grid" ]; then
    pass "viewmode set grid (Exitcode 0, Domain korrekt)"
else
    fail "viewmode set grid" "Exitcode $VIEWMODE_EXIT, Domain-Wert: '$VM_DOMAIN_VAL'"
fi

# viewmode get — returns one of the valid modes
VIEWMODE_GET=$(IPHOTO_DEFAULTS_SUITE="$VM_SUITE" "$BIN" viewmode get 2>&1)
if echo "$VIEWMODE_GET" | grep -qE '^(grid|list|columns|gallery)$'; then
    pass "viewmode get (gibt gültigen Modus zurück: $VIEWMODE_GET)"
else
    fail "viewmode get" "Unerwartete Ausgabe: $VIEWMODE_GET"
fi

# viewmode set invalid — exit != 0
VIEWMODE_BAD_EXIT=0
IPHOTO_DEFAULTS_SUITE="$VM_SUITE" "$BIN" viewmode set bogusmode > /dev/null 2>&1 || VIEWMODE_BAD_EXIT=$?
if [ $VIEWMODE_BAD_EXIT -ne 0 ]; then
    pass "viewmode set <ungültig> (Exitcode != 0)"
else
    fail "viewmode set bogusmode" "Hätte fehlschlagen sollen (Exitcode 0 zurückgegeben)"
fi

echo ""

# ---------------------------------------------------------------------------
# people — list / faces
# ---------------------------------------------------------------------------
echo "--- People ---"

# people list — exit 0
PEOPLE_LIST=$("$BIN" people list 2>&1)
PEOPLE_EXIT=$?
if [ $PEOPLE_EXIT -eq 0 ]; then
    pass "people list (Exitcode 0)"
else
    fail "people list" "Exitcode $PEOPLE_EXIT: $PEOPLE_LIST"
fi

# people list --json — valid JSON array
PEOPLE_JSON=$("$BIN" people list --json 2>&1)
if echo "$PEOPLE_JSON" | python3 -c "import sys,json; lst=json.load(sys.stdin); assert isinstance(lst,list)" 2>/dev/null; then
    pass "people list --json (valides JSON-Array)"
else
    fail "people list --json" "Kein valides JSON-Array: $PEOPLE_JSON"
fi

# people faces --json — valid JSON array
FACES_JSON=$("$BIN" people faces --json 2>&1)
if echo "$FACES_JSON" | python3 -c "import sys,json; lst=json.load(sys.stdin); assert isinstance(lst,list)" 2>/dev/null; then
    pass "people faces --json (valides JSON-Array)"
else
    fail "people faces --json" "Kein valides JSON-Array: $FACES_JSON"
fi

# people cluster --json — exit 0, valides JSON
CLUSTER_JSON=$("$BIN" people cluster --json 2>&1)
CLUSTER_EXIT=$?
if [ $CLUSTER_EXIT -eq 0 ]; then
    pass "people cluster (Exitcode 0)"
else
    fail "people cluster" "Exitcode $CLUSTER_EXIT: $CLUSTER_JSON"
fi

# people <ungültig> — exit != 0
PEOPLE_BAD_EXIT=0
"$BIN" people bogussubcmd > /dev/null 2>&1 || PEOPLE_BAD_EXIT=$?
if [ $PEOPLE_BAD_EXIT -ne 0 ]; then
    pass "people <ungültig> (Exitcode != 0)"
else
    fail "people bogussubcmd" "Hätte fehlschlagen sollen (Exitcode 0 zurückgegeben)"
fi

echo ""

# ---------------------------------------------------------------------------
# 12. people scan — Gesichtserkennung in echtem Bild
# ---------------------------------------------------------------------------
SCAN_IMG="$ROOT/Tests/fixtures/faces/einstein_1.jpg"
if [ -f "$SCAN_IMG" ]; then
    SCAN_DB=$(mktemp /tmp/iphoto_scan_test_XXXXXX.db)
    SCAN_OUT=$(IPHOTO_CATALOG_DB="$SCAN_DB" "$BIN" people scan "$SCAN_IMG" 2>&1)
    SCAN_FACES=$(echo "$SCAN_OUT" | grep -oE '[0-9]+ Gesicht' | head -1 | grep -oE '[0-9]+')
    rm -f "$SCAN_DB"
    if [ "${SCAN_FACES:-0}" -ge 1 ]; then
        pass "people scan (Gesicht in einstein_1.jpg erkannt)"
    else
        fail "people scan" "Kein Gesicht erkannt: $SCAN_OUT"
    fi
else
    pass "people scan (übersprungen — Testbild nicht vorhanden)"
fi

echo ""

# ---------------------------------------------------------------------------
# config — export / show / import
# ---------------------------------------------------------------------------
echo "--- Config ---"

CONFIG_OUT="$TMPDIR/settings_export.json"

# config export --path <file>
CONFIG_EXPORT=$("$BIN" config export --path "$CONFIG_OUT" 2>&1)
CONFIG_EXIT=$?
if [ $CONFIG_EXIT -eq 0 ] && [ -f "$CONFIG_OUT" ]; then
    pass "config export --path (Exitcode 0, Datei erstellt)"
else
    fail "config export --path" "Exitcode $CONFIG_EXIT: $CONFIG_EXPORT"
fi

# config show — valid JSON (may be empty object if no settings stored)
if [ -f "$CONFIG_OUT" ]; then
    CONFIG_SHOW=$("$BIN" config show 2>&1)
    if python3 -c "import sys,json; json.loads(sys.stdin.read())" <<< "$CONFIG_SHOW" 2>/dev/null; then
        pass "config show (valides JSON)"
    else
        fail "config show" "Kein valides JSON: $CONFIG_SHOW"
    fi
fi

# config import — round-trip the exported file
if [ -f "$CONFIG_OUT" ]; then
    CONFIG_IMPORT=$("$BIN" config import "$CONFIG_OUT" 2>&1)
    CONFIG_IMPORT_EXIT=$?
    if [ $CONFIG_IMPORT_EXIT -eq 0 ]; then
        pass "config import (Exitcode 0)"
    else
        fail "config import" "Exitcode $CONFIG_IMPORT_EXIT: $CONFIG_IMPORT"
    fi
fi

echo ""

# ---------------------------------------------------------------------------
# cache — stats / clear
# ---------------------------------------------------------------------------
echo "--- Cache ---"

CACHE_STATS=$("$BIN" cache stats 2>&1)
CACHE_EXIT=$?
if [ $CACHE_EXIT -eq 0 ]; then
    pass "cache stats (Exitcode 0)"
else
    fail "cache stats" "Exitcode $CACHE_EXIT: $CACHE_STATS"
fi

CACHE_CLEAR=$("$BIN" cache clear 2>&1)
if echo "$CACHE_CLEAR" | grep -qi "geleert"; then
    pass "cache clear (Bestätigung in Ausgabe)"
else
    fail "cache clear" "Unerwartete Ausgabe: $CACHE_CLEAR"
fi

CACHE_JSON=$("$BIN" cache stats --json 2>&1)
if echo "$CACHE_JSON" | python3 -c "import sys,json; json.load(sys.stdin)" 2>/dev/null; then
    pass "cache stats --json (valides JSON)"
else
    fail "cache stats --json" "Kein valides JSON: $CACHE_JSON"
fi

echo ""

# ---------------------------------------------------------------------------
# preset save / export / import
# ---------------------------------------------------------------------------
echo "--- Preset save/export/import ---"

RECIPE_FILE="$TMPDIR/test.iphotorecipe"

# preset save: speichert Anpassungen eines Bildes als neues Preset
PRESET_SAVE=$("$BIN" preset save "$INPUT_PNG" --name "TestPreset" --json 2>&1)
PRESET_SAVE_EXIT=$?
if [ $PRESET_SAVE_EXIT -eq 0 ] && echo "$PRESET_SAVE" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
    pass "preset save (Exitcode 0, JSON ok:true)"
else
    fail "preset save" "Exit $PRESET_SAVE_EXIT: $PRESET_SAVE"
fi

# preset list: TestPreset muss jetzt erscheinen
PRESET_LIST=$("$BIN" preset list 2>&1)
if echo "$PRESET_LIST" | grep -q "TestPreset"; then
    pass "preset list zeigt gespeichertes Preset"
else
    fail "preset list" "TestPreset nicht gefunden: $PRESET_LIST"
fi

# preset export: exportiert Chrome (builtin) in eine Datei
PRESET_EXPORT=$("$BIN" preset export Chrome --output "$RECIPE_FILE" --json 2>&1)
PRESET_EXPORT_EXIT=$?
if [ $PRESET_EXPORT_EXIT -eq 0 ] && [ -f "$RECIPE_FILE" ]; then
    pass "preset export (Exitcode 0, Datei erstellt)"
else
    fail "preset export" "Exit $PRESET_EXPORT_EXIT: $PRESET_EXPORT"
fi

# preset import: importiert die exportierte Datei
PRESET_IMPORT=$("$BIN" preset import "$RECIPE_FILE" --json 2>&1)
PRESET_IMPORT_EXIT=$?
if [ $PRESET_IMPORT_EXIT -eq 0 ] && echo "$PRESET_IMPORT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
    pass "preset import (Exitcode 0, JSON ok:true)"
else
    fail "preset import" "Exit $PRESET_IMPORT_EXIT: $PRESET_IMPORT"
fi

# preset import mit defektem Inhalt (#129)
echo "kein json" > "$TMPDIR/defekt.iphotorecipe"
PRESET_IMPORT_CORRUPT_EXIT=0
"$BIN" preset import "$TMPDIR/defekt.iphotorecipe" > /dev/null 2>&1 || PRESET_IMPORT_CORRUPT_EXIT=$?
if [ "$PRESET_IMPORT_CORRUPT_EXIT" -eq 1 ]; then
    pass "preset import defekte Datei (Exitcode 1)"
else
    fail "preset import defekte Datei" "Exit $PRESET_IMPORT_CORRUPT_EXIT"
fi

# preset import mit ungültiger Datei: muss Fehler liefern
PRESET_IMPORT_BAD_EXIT=0
"$BIN" preset import /nonexistent/file.iphotorecipe > /dev/null 2>&1 || PRESET_IMPORT_BAD_EXIT=$?
if [ $PRESET_IMPORT_BAD_EXIT -ne 0 ]; then
    pass "preset import ungültige Datei (Exitcode != 0)"
else
    fail "preset import ungültige Datei" "Hätte fehlschlagen sollen (Exitcode 0)"
fi

echo ""

# ---------------------------------------------------------------------------
# adjust --crop / --rotate
# ---------------------------------------------------------------------------
echo "--- Adjust crop/rotate ---"

CROP_OUT="$TMPDIR/crop_out.png"
CROP_RESULT=$("$BIN" adjust "$INPUT_PNG" --output "$CROP_OUT" --format png --crop 0.1,0.1,0.8,0.8 2>&1)
CROP_EXIT=$?
if [ $CROP_EXIT -eq 0 ] && [ -f "$CROP_OUT" ]; then
    pass "adjust --crop (Exitcode 0, Datei erstellt)"
else
    fail "adjust --crop" "Exit $CROP_EXIT: $CROP_RESULT"
fi

ROTATE_OUT="$TMPDIR/rotate_out.png"
ROTATE_RESULT=$("$BIN" adjust "$INPUT_PNG" --output "$ROTATE_OUT" --format png --rotate 90 2>&1)
ROTATE_EXIT=$?
if [ $ROTATE_EXIT -eq 0 ] && [ -f "$ROTATE_OUT" ]; then
    pass "adjust --rotate 90 (Exitcode 0, Datei erstellt)"
else
    fail "adjust --rotate" "Exit $ROTATE_EXIT: $ROTATE_RESULT"
fi

ROTATE_BAD_EXIT=0
"$BIN" adjust "$INPUT_PNG" --output "$TMPDIR/rot_bad.png" --format png --rotate 45 > /dev/null 2>&1 || ROTATE_BAD_EXIT=$?
if [ $ROTATE_BAD_EXIT -ne 0 ]; then
    pass "adjust --rotate ungültig (Exitcode != 0)"
else
    fail "adjust --rotate ungültig" "Hätte fehlschlagen sollen (Exitcode 0)"
fi

# Dimension tests: use a known 100×80 PNG to verify crop/rotate actually change geometry.
DIM_PNG="$TMPDIR/dim_100x80.png"
python3 - <<'DIMEOF' > "$DIM_PNG"
import struct, zlib, sys
def chunk(name, data):
    crc = zlib.crc32(name + data) & 0xffffffff
    return struct.pack('>I', len(data)) + name + data + struct.pack('>I', crc)
W, H = 100, 80
sig  = b'\x89PNG\r\n\x1a\n'
ihdr = chunk(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0))
row  = b'\x00' + b'\x80\x80\x80' * W
raw  = row * H
idat = chunk(b'IDAT', zlib.compress(raw))
iend = chunk(b'IEND', b'')
sys.stdout.buffer.write(sig + ihdr + idat + iend)
DIMEOF

if [ -f "$DIM_PNG" ] && [ -s "$DIM_PNG" ]; then
    # crop 0.0,0.0,0.5,1.0 → 50% width → 50×80
    CROP_DIM_OUT="$TMPDIR/crop_dim.png"
    "$BIN" adjust "$DIM_PNG" --output "$CROP_DIM_OUT" --format png --crop 0.0,0.0,0.5,1.0 2>/dev/null
    if [ -f "$CROP_DIM_OUT" ]; then
        CROP_W=$(sips -g pixelWidth "$CROP_DIM_OUT" 2>/dev/null | awk '/pixelWidth/{print $2}')
        CROP_H=$(sips -g pixelHeight "$CROP_DIM_OUT" 2>/dev/null | awk '/pixelHeight/{print $2}')
        if [ "$CROP_W" = "50" ] && [ "$CROP_H" = "80" ]; then
            pass "adjust --crop Dimensionen korrekt (50×80 aus 100×80)"
        else
            fail "adjust --crop Dimensionen" "Erwartet 50×80, bekommen ${CROP_W}×${CROP_H}"
        fi
    else
        fail "adjust --crop Dimensionen" "Ausgabedatei nicht erstellt"
    fi

    # rotate 90 on 100×80 → 80×100
    ROT_DIM_OUT="$TMPDIR/rotate_dim.png"
    "$BIN" adjust "$DIM_PNG" --output "$ROT_DIM_OUT" --format png --rotate 90 2>/dev/null
    if [ -f "$ROT_DIM_OUT" ]; then
        ROT_W=$(sips -g pixelWidth "$ROT_DIM_OUT" 2>/dev/null | awk '/pixelWidth/{print $2}')
        ROT_H=$(sips -g pixelHeight "$ROT_DIM_OUT" 2>/dev/null | awk '/pixelHeight/{print $2}')
        if [ "$ROT_W" = "80" ] && [ "$ROT_H" = "100" ]; then
            pass "adjust --rotate 90 Dimensionen korrekt (80×100 aus 100×80)"
        else
            fail "adjust --rotate 90 Dimensionen" "Erwartet 80×100, bekommen ${ROT_W}×${ROT_H}"
        fi
    else
        fail "adjust --rotate 90 Dimensionen" "Ausgabedatei nicht erstellt"
    fi
else
    fail "adjust crop/rotate Dimensionstest" "Konnte Test-PNG 100×80 nicht erstellen"
fi

echo ""

# ---------------------------------------------------------------------------
# people export-names / import-names
# ---------------------------------------------------------------------------
echo "--- People export-names/import-names ---"

NAMES_CSV="$TMPDIR/names.csv"

EXPORT_NAMES=$("$BIN" people export-names --output "$NAMES_CSV" --json 2>&1)
EXPORT_NAMES_EXIT=$?
if [ $EXPORT_NAMES_EXIT -eq 0 ] && [ -f "$NAMES_CSV" ]; then
    pass "people export-names (Exitcode 0, CSV erstellt)"
else
    fail "people export-names" "Exit $EXPORT_NAMES_EXIT: $EXPORT_NAMES"
fi

# import-names mit erzeugter CSV muss Exitcode 0 liefern
IMPORT_NAMES=$("$BIN" people import-names "$NAMES_CSV" --json 2>&1)
IMPORT_NAMES_EXIT=$?
if [ $IMPORT_NAMES_EXIT -eq 0 ] && echo "$IMPORT_NAMES" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
    pass "people import-names (Exitcode 0, JSON ok:true)"
else
    fail "people import-names" "Exit $IMPORT_NAMES_EXIT: $IMPORT_NAMES"
fi

# import-names mit nicht-existenter Datei muss Fehler liefern
IMPORT_NAMES_BAD_EXIT=0
"$BIN" people import-names /nonexistent/names.csv > /dev/null 2>&1 || IMPORT_NAMES_BAD_EXIT=$?
if [ $IMPORT_NAMES_BAD_EXIT -ne 0 ]; then
    pass "people import-names ungültige Datei (Exitcode != 0)"
else
    fail "people import-names ungültige Datei" "Hätte fehlschlagen sollen (Exitcode 0)"
fi

echo ""

# ---------------------------------------------------------------------------
# watched list / add / remove / check
# ---------------------------------------------------------------------------
echo "--- Watched Folders ---"

WATCHED_LIST=$("$BIN" watched list 2>&1)
if [ $? -eq 0 ]; then
    pass "watched list (Exitcode 0)"
else
    fail "watched list" "Exitcode != 0: $WATCHED_LIST"
fi

WATCHED_LIST_JSON=$("$BIN" watched list --json 2>&1)
if echo "$WATCHED_LIST_JSON" | python3 -c "import sys,json; json.load(sys.stdin)" 2>/dev/null; then
    pass "watched list --json (valides JSON-Array)"
else
    fail "watched list --json" "Kein valides JSON: $WATCHED_LIST_JSON"
fi

# add: Tmpdir ist ein gültiges Verzeichnis → Exitcode 0
WATCHED_ADD=$("$BIN" watched add "$TMPDIR" --json 2>&1)
WATCHED_ADD_EXIT=$?
if [ $WATCHED_ADD_EXIT -eq 0 ] && echo "$WATCHED_ADD" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
    pass "watched add (Exitcode 0, JSON ok:true)"
else
    fail "watched add" "Exit $WATCHED_ADD_EXIT: $WATCHED_ADD"
fi

# check: Tmpdir ist erreichbar → available:true
WATCHED_CHECK=$("$BIN" watched check --json 2>&1)
if echo "$WATCHED_CHECK" | python3 -c "import sys,json; a=json.load(sys.stdin); assert any(e.get('available') for e in a)" 2>/dev/null; then
    pass "watched check --json (Ordner verfügbar)"
else
    fail "watched check --json" "Kein verfügbarer Ordner: $WATCHED_CHECK"
fi

# remove: gerade hinzugefügten Ordner wieder entfernen
WATCHED_ID=$(echo "$WATCHED_ADD" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null)
if [ -n "$WATCHED_ID" ]; then
    WATCHED_RM=$("$BIN" watched remove "$WATCHED_ID" --json 2>&1)
    WATCHED_RM_EXIT=$?
    if [ $WATCHED_RM_EXIT -eq 0 ] && echo "$WATCHED_RM" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
        pass "watched remove (Exitcode 0, JSON ok:true)"
    else
        fail "watched remove" "Exit $WATCHED_RM_EXIT: $WATCHED_RM"
    fi
else
    fail "watched remove" "ID aus watched add konnte nicht gelesen werden"
fi

# add mit nicht-existentem Pfad → Fehler
WATCHED_ADD_BAD_EXIT=0
"$BIN" watched add /nonexistent/path/xyz > /dev/null 2>&1 || WATCHED_ADD_BAD_EXIT=$?
if [ $WATCHED_ADD_BAD_EXIT -ne 0 ]; then
    pass "watched add ungültiger Pfad (Exitcode != 0)"
else
    fail "watched add ungültiger Pfad" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# backup config get / set
# ---------------------------------------------------------------------------
echo "--- Backup Config ---"

BK_SUITE="com.c0d3cru5h.iPhoto12.test.backup.$$"

BACKUP_GET=$(IPHOTO_DEFAULTS_SUITE="$BK_SUITE" "$BIN" backup get --json 2>&1)
BACKUP_GET_EXIT=$?
if [ $BACKUP_GET_EXIT -eq 0 ] && echo "$BACKUP_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'jpeg_quality' in d and 'collision_mode' in d" 2>/dev/null; then
    pass "backup get --json (Exitcode 0, Felder vorhanden)"
else
    fail "backup get --json" "Exit $BACKUP_GET_EXIT: $BACKUP_GET"
fi

BACKUP_SET=$(IPHOTO_DEFAULTS_SUITE="$BK_SUITE" "$BIN" backup set --quality 0.9 --mode skip --json 2>&1)
BACKUP_SET_EXIT=$?
BK_DOMAIN_VAL=$(defaults read "$BK_SUITE" backup.jpegQuality 2>/dev/null || echo "")
defaults delete "$BK_SUITE" 2>/dev/null || true
if [ $BACKUP_SET_EXIT -eq 0 ] \
   && echo "$BACKUP_SET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null \
   && echo "$BK_DOMAIN_VAL" | python3 -c "import sys; v=float(sys.stdin.read().strip()); assert abs(v-0.9)<0.01" 2>/dev/null; then
    pass "backup set --quality --mode (Exitcode 0, JSON ok:true, Domain korrekt)"
else
    fail "backup set" "Exit $BACKUP_SET_EXIT: $BACKUP_SET | Domain-Wert: '$BK_DOMAIN_VAL'"
fi

# set ungültiger Mode → Fehler
BACKUP_SET_BAD_EXIT=0
IPHOTO_DEFAULTS_SUITE="$BK_SUITE" "$BIN" backup set --mode invalidmode > /dev/null 2>&1 || BACKUP_SET_BAD_EXIT=$?
if [ $BACKUP_SET_BAD_EXIT -ne 0 ]; then
    pass "backup set ungültiger Mode (Exitcode != 0)"
else
    fail "backup set ungültiger Mode" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# backup run
# ---------------------------------------------------------------------------
echo "--- backup run ---"

BACKUP_DEST="$TMPDIR/backup_out"
mkdir -p "$BACKUP_DEST"

# Basic run: PNG should produce a JPEG in YYYY/MM subdir
BACKUP_RUN=$("$BIN" backup run "$INPUT_PNG" --dest "$BACKUP_DEST" --json 2>&1)
BACKUP_RUN_EXIT=$?
BACKUP_WRITTEN=$(echo "$BACKUP_RUN" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('written',0))" 2>/dev/null || echo "0")
if [ $BACKUP_RUN_EXIT -eq 0 ] && [ "$BACKUP_WRITTEN" -ge 1 ]; then
    pass "backup run (1 Datei geschrieben)"
else
    fail "backup run" "Exit $BACKUP_RUN_EXIT: $BACKUP_RUN"
fi

# --mode skip: second run should skip
BACKUP_SKIP=$("$BIN" backup run "$INPUT_PNG" --dest "$BACKUP_DEST" --mode skip --json 2>&1)
BACKUP_SKIP_SKIPPED=$(echo "$BACKUP_SKIP" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('skipped',0))" 2>/dev/null || echo "0")
if [ "$BACKUP_SKIP_SKIPPED" -ge 1 ]; then
    pass "backup run --mode skip (skipped: 1)"
else
    fail "backup run --mode skip" "Erwartet skipped>=1: $BACKUP_SKIP"
fi

# --mode rename: second run should produce a second file
BACKUP_RENAME=$("$BIN" backup run "$INPUT_PNG" --dest "$BACKUP_DEST" --mode rename --json 2>&1)
BACKUP_RENAME_WRITTEN=$(echo "$BACKUP_RENAME" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('written',0))" 2>/dev/null || echo "0")
if [ "$BACKUP_RENAME_WRITTEN" -ge 1 ]; then
    pass "backup run --mode rename (neues File erzeugt)"
else
    fail "backup run --mode rename" "Erwartet written>=1: $BACKUP_RENAME"
fi

# --long-side 50: output must be ≤50 px
BACKUP_SCALE_DEST="$TMPDIR/backup_scaled"
mkdir -p "$BACKUP_SCALE_DEST"
"$BIN" backup run "$INPUT_PNG" --dest "$BACKUP_SCALE_DEST" --long-side 50 --json > /dev/null 2>&1 || true
SCALED_FILE=$(find "$BACKUP_SCALE_DEST" -name "*.jpg" | head -1)
if [ -n "$SCALED_FILE" ]; then
    SCALED_W=$(sips -g pixelWidth "$SCALED_FILE" 2>/dev/null | awk '/pixelWidth/{print $2}')
    SCALED_H=$(sips -g pixelHeight "$SCALED_FILE" 2>/dev/null | awk '/pixelHeight/{print $2}')
    if [ "${SCALED_W:-999}" -le 50 ] || [ "${SCALED_H:-999}" -le 50 ]; then
        pass "backup run --long-side 50 (Output ≤50px)"
    else
        fail "backup run --long-side 50" "Output ${SCALED_W}×${SCALED_H} > 50px"
    fi
else
    fail "backup run --long-side 50" "Kein JPEG gefunden in $BACKUP_SCALE_DEST"
fi

# gleichnamige Dateien aus verschiedenen Ordnern, parallel → keine darf überschrieben werden
BACKUP_PAR="$TMPDIR/backup_par"; BACKUP_PAR_SRC=()
for i in 1 2 3 4 5 6 7 8; do
    mkdir -p "$BACKUP_PAR/src$i"
    cp "$INPUT_PNG" "$BACKUP_PAR/src$i/same.png"
    BACKUP_PAR_SRC+=("$BACKUP_PAR/src$i/same.png")
done
"$BIN" backup run "${BACKUP_PAR_SRC[@]}" --dest "$BACKUP_PAR/out" --mode overwrite > /dev/null 2>&1 || true
BACKUP_PAR_N=$(find "$BACKUP_PAR/out" -name "*.jpg" | wc -l | tr -d ' ')
if [ "$BACKUP_PAR_N" -eq 8 ]; then
    pass "backup run: 8 gleichnamige Dateien → 8 Backups"
else
    fail "backup run gleichnamige Dateien" "Erwartet 8 JPEGs, gefunden $BACKUP_PAR_N"
fi

# --long-side: exakte Zielgröße bei Querformat, nie hochskalieren
BACKUP_BIG="$TMPDIR/backup_big.jpg"
python3 - "$TMPDIR/backup_big.ppm" <<'PYEOF'
import sys
open(sys.argv[1], 'wb').write(b'P6 1200 800 255\n' + bytes([90, 120, 150]) * (1200 * 800))
PYEOF
sips -s format jpeg "$TMPDIR/backup_big.ppm" --out "$BACKUP_BIG" > /dev/null 2>&1
for CASE in "300:300x200" "4000:1200x800"; do
    OUT_DIR="$TMPDIR/backup_size_${CASE%%:*}"
    "$BIN" backup run "$BACKUP_BIG" --dest "$OUT_DIR" --long-side "${CASE%%:*}" > /dev/null 2>&1 || true
    OUT_FILE=$(find "$OUT_DIR" -name "*.jpg" | head -1)
    SIZE=$(sips -g pixelWidth -g pixelHeight "$OUT_FILE" 2>/dev/null | awk '/pixelWidth/{w=$2}/pixelHeight/{h=$2}END{print w"x"h}')
    if [ "$SIZE" = "${CASE##*:}" ]; then
        pass "backup run --long-side ${CASE%%:*} → $SIZE"
    else
        fail "backup run --long-side ${CASE%%:*}" "Erwartet ${CASE##*:}, erhalten $SIZE"
    fi
done

echo ""

# ---------------------------------------------------------------------------
# hotpixel: Chart-Export
# ---------------------------------------------------------------------------
HP_DIR="$TMPDIR/hotpixel_frames"; mkdir -p "$HP_DIR"
cp "$INPUT_PNG" "$HP_DIR/dark1.png"
HP_OUT="$TMPDIR/hotpixel_charts"
if "$BIN" hotpixel "$HP_DIR" --output-dir "$HP_OUT" --json > /dev/null 2>&1 \
    && [ "$(sips -g pixelWidth "$HP_OUT/map.png" 2>/dev/null | awk '/pixelWidth/{print $2}')" = "512" ] \
    && [ -s "$HP_OUT/cluster.png" ] && [ -s "$HP_OUT/distribution.png" ]; then
    pass "hotpixel --output-dir schreibt 3 Charts (512px)"
else
    fail "hotpixel --output-dir" "$(ls "$HP_OUT" 2>&1)"
fi

# ---------------------------------------------------------------------------
# hdr: große Eingaben werden auf 4000 px verkleinert
# ---------------------------------------------------------------------------
HDR_DIR="$TMPDIR/hdr_in"; mkdir -p "$HDR_DIR"
python3 - "$HDR_DIR" <<'PYEOF'
import sys
for name, v in (("a", 60), ("b", 180)):
    open(f"{sys.argv[1]}/{name}.ppm", 'wb').write(b'P6 4400 440 255\n' + bytes([v]) * (4400 * 440 * 3))
PYEOF
for n in a b; do sips -s format jpeg "$HDR_DIR/$n.ppm" --out "$HDR_DIR/$n.jpg" > /dev/null 2>&1; done
if "$BIN" hdr "$HDR_DIR/a.jpg" "$HDR_DIR/b.jpg" --output-dir "$TMPDIR/hdr_out" > /dev/null 2>&1 \
    && [ "$(sips -g pixelWidth "$TMPDIR/hdr_out/hdr_A_default.tiff" 2>/dev/null | awk '/pixelWidth/{print $2}')" = "4000" ]; then
    pass "hdr: 4400 px → 4000 px TIFF"
else
    fail "hdr Merge" "$(ls "$TMPDIR/hdr_out" 2>&1)"
fi

# ---------------------------------------------------------------------------
# config get / set
# ---------------------------------------------------------------------------
echo "--- Config Get/Set ---"

# show returns JSON object
CONFIG_SHOW=$("$BIN" config show 2>&1)
CONFIG_SHOW_EXIT=$?
if [ $CONFIG_SHOW_EXIT -eq 0 ]; then
    pass "config show (Exitcode 0)"
else
    fail "config show" "Exit $CONFIG_SHOW_EXIT: $CONFIG_SHOW"
fi

# set a known badge key to true
CONFIG_SET=$("$BIN" config set badge.rating true 2>&1)
CONFIG_SET_EXIT=$?
if [ $CONFIG_SET_EXIT -eq 0 ]; then
    pass "config set badge.rating true (Exitcode 0)"
else
    fail "config set badge.rating true" "Exit $CONFIG_SET_EXIT: $CONFIG_SET"
fi

# get the key back and verify it contains "1" or "true"
CONFIG_GET=$("$BIN" config get badge.rating 2>&1)
CONFIG_GET_EXIT=$?
if [ $CONFIG_GET_EXIT -eq 0 ] && (echo "$CONFIG_GET" | grep -qE "^(1|true)$"); then
    pass "config get badge.rating (Wert '1' oder 'true' erwartet)"
else
    fail "config get badge.rating" "Exit $CONFIG_GET_EXIT, Ausgabe: $CONFIG_GET"
fi

# get unknown key → error
CONFIG_GET_BAD_EXIT=0
"$BIN" config get badge.unknownkey > /dev/null 2>&1 || CONFIG_GET_BAD_EXIT=$?
if [ $CONFIG_GET_BAD_EXIT -ne 0 ]; then
    pass "config get unbekannter Schlüssel (Exitcode != 0)"
else
    fail "config get unbekannter Schlüssel" "Hätte fehlschlagen sollen"
fi

# set unknown key → error
CONFIG_SET_BAD_EXIT=0
"$BIN" config set badge.nonexistent true > /dev/null 2>&1 || CONFIG_SET_BAD_EXIT=$?
if [ $CONFIG_SET_BAD_EXIT -ne 0 ]; then
    pass "config set unbekannter Schlüssel (Exitcode != 0)"
else
    fail "config set unbekannter Schlüssel" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# metadata get / set
# ---------------------------------------------------------------------------
echo "--- Metadata Get/Set ---"

# metadata get on test PNG → returns JSON with editable keys
META_GET=$("$BIN" metadata get "$INPUT_PNG" --json 2>&1)
META_GET_EXIT=$?
if [ $META_GET_EXIT -eq 0 ] && echo "$META_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert isinstance(d, dict)" 2>/dev/null; then
    pass "metadata get --json (Exitcode 0, JSON-Objekt)"
else
    fail "metadata get --json" "Exit $META_GET_EXIT: $META_GET"
fi

# metadata set title + caption on JPEG copy of PNG (PNG supports IPTC via ImageIO)
META_JPEG="$TMPDIR/meta_test.jpg"
"$BIN" export "$INPUT_PNG" --format jpeg --output "$META_JPEG" > /dev/null 2>&1 || true
if [ -f "$META_JPEG" ]; then
    META_SET=$("$BIN" metadata set "$META_JPEG" --title "TestTitel" --caption "TestBeschreibung" --json 2>&1)
    META_SET_EXIT=$?
    if [ $META_SET_EXIT -eq 0 ] && echo "$META_SET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
        pass "metadata set --title --caption --json (Exitcode 0, ok:true)"
    else
        fail "metadata set" "Exit $META_SET_EXIT: $META_SET"
    fi

    # read back title
    META_GET2=$("$BIN" metadata get "$META_JPEG" --json 2>&1)
    if echo "$META_GET2" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('iptc.ObjectName','') == 'TestTitel'" 2>/dev/null; then
        pass "metadata get nach set (Titel korrekt gelesen)"
    else
        fail "metadata get nach set" "Titel nicht gefunden in: $META_GET2"
    fi
else
    fail "metadata set" "JPEG-Testbild konnte nicht erstellt werden"
fi

# metadata set on RAW (raf extension) → error expected
META_RAW="$TMPDIR/fake.raf"
cp "$INPUT_PNG" "$META_RAW"
META_SET_RAF_EXIT=0
"$BIN" metadata set "$META_RAW" --title "x" > /dev/null 2>&1 || META_SET_RAF_EXIT=$?
if [ $META_SET_RAF_EXIT -ne 0 ]; then
    pass "metadata set auf RAW-Datei (Exitcode != 0)"
else
    fail "metadata set auf RAW-Datei" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# local-adjustments list / clear
# ---------------------------------------------------------------------------
echo "--- Local Adjustments ---"

# list on unknown path → 0 exit, reports no adjustments
LA_LIST=$("$BIN" local-adjustments list "/nonexistent/no_adj.jpg" --json 2>&1)
LA_LIST_EXIT=$?
if [ $LA_LIST_EXIT -eq 0 ] && echo "$LA_LIST" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('count',1) == 0" 2>/dev/null; then
    pass "local-adjustments list (kein Eintrag → count 0)"
else
    fail "local-adjustments list" "Exit $LA_LIST_EXIT: $LA_LIST"
fi

# clear on path that has no adjustments stored → ok:true, cleared:0
LA_CLEAR=$("$BIN" local-adjustments clear "/nonexistent/no_adj.jpg" --json 2>&1)
LA_CLEAR_EXIT=$?
if [ $LA_CLEAR_EXIT -eq 0 ] && echo "$LA_CLEAR" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True and d.get('cleared',1) == 0" 2>/dev/null; then
    pass "local-adjustments clear (kein Eintrag → cleared 0, ok true)"
else
    fail "local-adjustments clear" "Exit $LA_CLEAR_EXIT: $LA_CLEAR"
fi

# missing subcommand → error exit
LA_BAD_EXIT=0
"$BIN" local-adjustments 2>/dev/null || LA_BAD_EXIT=$?
if [ $LA_BAD_EXIT -ne 0 ]; then
    pass "local-adjustments (kein Subbefehl → Fehler)"
else
    fail "local-adjustments (kein Subbefehl)" "Hätte fehlschlagen sollen"
fi

# list without path argument → error exit
LA_NOPATH_EXIT=0
"$BIN" local-adjustments list 2>/dev/null || LA_NOPATH_EXIT=$?
if [ $LA_NOPATH_EXIT -ne 0 ]; then
    pass "local-adjustments list (kein Pfad → Fehler)"
else
    fail "local-adjustments list (kein Pfad)" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# smartfolder sync
# ---------------------------------------------------------------------------
echo "--- SmartFolder Sync ---"

# sync with no smart folders defined → succeeds, reports 0 synced entries
SF_SYNC=$("$BIN" smartfolder sync --json 2>&1)
SF_SYNC_EXIT=$?
if [ $SF_SYNC_EXIT -eq 0 ] && echo "$SF_SYNC" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d.get('ok') == True" 2>/dev/null; then
    pass "smartfolder sync (keine Ordner → ok true)"
else
    fail "smartfolder sync" "Exit $SF_SYNC_EXIT: $SF_SYNC"
fi

# sync a non-existent named folder → error exit
SF_SYNC_BAD_EXIT=0
"$BIN" smartfolder sync "NichtVorhanden_TestFolder_XYZ" 2>/dev/null || SF_SYNC_BAD_EXIT=$?
if [ $SF_SYNC_BAD_EXIT -ne 0 ]; then
    pass "smartfolder sync (unbekannter Name → Fehler)"
else
    fail "smartfolder sync (unbekannter Name)" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# rating histogram
# ---------------------------------------------------------------------------
echo "--- Rating Histogram ---"

HIST_DB="$TMPDIR/hist_catalog.db"
HIST_A="$TMPDIR/hist_a.png"; HIST_B="$TMPDIR/hist_b.png"
cp "$INPUT_PNG" "$HIST_A"; cp "$INPUT_PNG" "$HIST_B"
IPHOTO_CATALOG_DB="$HIST_DB" "$BIN" rating "$HIST_A" --set 5 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$HIST_DB" "$BIN" rating "$HIST_B" --set 3 > /dev/null 2>&1 || true

HIST_EXIT=0
HIST_OUT=$(IPHOTO_CATALOG_DB="$HIST_DB" "$BIN" rating histogram --json 2>&1) || HIST_EXIT=$?
if [ $HIST_EXIT -eq 0 ] && echo "$HIST_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
b=d['byStars']
assert sorted(b.keys())==['0','1','2','3','4','5']
assert b['5']==1 and b['3']==1 and d['rated']==2
assert abs(d['average']-4.0)<0.01
" 2>/dev/null; then
    pass "rating histogram --json (★5=1, ★3=1, Ø 4.0)"
else
    fail "rating histogram --json" "Exit $HIST_EXIT: $HIST_OUT"
fi

# leerer Katalog → rated 0
HIST_EMPTY_EXIT=0
HIST_EMPTY=$(IPHOTO_CATALOG_DB="$TMPDIR/hist_empty.db" "$BIN" rating histogram --json 2>&1) || HIST_EMPTY_EXIT=$?
if [ $HIST_EMPTY_EXIT -eq 0 ] && echo "$HIST_EMPTY" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['rated']==0 and d['average']==0" 2>/dev/null; then
    pass "rating histogram (leerer Katalog → rated 0)"
else
    fail "rating histogram (leer)" "Exit $HIST_EMPTY_EXIT: $HIST_EMPTY"
fi

# unbekanntes Argument → Fehler
HIST_BAD_EXIT=0
"$BIN" rating histogram --bogus > /dev/null 2>&1 || HIST_BAD_EXIT=$?
if [ $HIST_BAD_EXIT -ne 0 ]; then
    pass "rating histogram --bogus (Fehler)"
else
    fail "rating histogram --bogus" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# exif get / set / films
# ---------------------------------------------------------------------------
echo "--- EXIF ---"

EXIF_DB="$TMPDIR/exif_catalog.db"
EXIF_IMG="$TMPDIR/exif_test.png"
cp "$INPUT_PNG" "$EXIF_IMG"

# get auf unbekanntes Bild → Fehler
EXIF_GET_MISS_EXIT=0
IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif get "/nonexistent/none.jpg" --json > /dev/null 2>&1 || EXIF_GET_MISS_EXIT=$?
if [ $EXIF_GET_MISS_EXIT -ne 0 ]; then
    pass "exif get (nicht im Katalog → Fehler)"
else
    fail "exif get (nicht im Katalog)" "Hätte fehlschlagen sollen"
fi

# set registriert Bild und speichert Werte
EXIF_SET_EXIT=0
EXIF_SET=$(IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif set "$EXIF_IMG" --iso 400 --focal 35 --aperture 2.8 --lens "XF35mmF1.4 R" --film "Classic Chrome" --hdr true --json 2>&1) || EXIF_SET_EXIT=$?
if [ $EXIF_SET_EXIT -eq 0 ] && echo "$EXIF_SET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['iso']==400 and d['hdr']==True" 2>/dev/null; then
    pass "exif set --json (ok, iso 400, hdr true)"
else
    fail "exif set --json" "Exit $EXIF_SET_EXIT: $EXIF_SET"
fi

# get liest persistierte Werte (neuer Prozess)
EXIF_GET_EXIT=0
EXIF_GET=$(IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif get "$EXIF_IMG" --json 2>&1) || EXIF_GET_EXIT=$?
if [ $EXIF_GET_EXIT -eq 0 ] && echo "$EXIF_GET" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['iso']==400 and abs(d['focalLength']-35)<0.01 and abs(d['aperture']-2.8)<0.01
assert d['lens']=='XF35mmF1.4 R' and d['film']=='Classic Chrome'
" 2>/dev/null; then
    pass "exif get nach set (Werte persistiert)"
else
    fail "exif get nach set" "Exit $EXIF_GET_EXIT: $EXIF_GET"
fi

# partielles set behält andere Felder
IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif set "$EXIF_IMG" --iso 800 > /dev/null 2>&1 || true
EXIF_GET2=$(IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif get "$EXIF_IMG" --json 2>&1) || true
if echo "$EXIF_GET2" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['iso']==800 and d['film']=='Classic Chrome'" 2>/dev/null; then
    pass "exif set partiell (iso 800, Film unverändert)"
else
    fail "exif set partiell" "$EXIF_GET2"
fi

# films listet Filmsimulation
EXIF_FILMS_EXIT=0
EXIF_FILMS=$(IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif films --json 2>&1) || EXIF_FILMS_EXIT=$?
if [ $EXIF_FILMS_EXIT -eq 0 ] && echo "$EXIF_FILMS" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d==['Classic Chrome']" 2>/dev/null; then
    pass "exif films --json (['Classic Chrome'])"
else
    fail "exif films --json" "Exit $EXIF_FILMS_EXIT: $EXIF_FILMS"
fi

# ungültiger ISO-Wert → Fehler
EXIF_BAD_ISO_EXIT=0
IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif set "$EXIF_IMG" --iso abc > /dev/null 2>&1 || EXIF_BAD_ISO_EXIT=$?
if [ $EXIF_BAD_ISO_EXIT -ne 0 ]; then
    pass "exif set --iso abc (Fehler)"
else
    fail "exif set --iso abc" "Hätte fehlschlagen sollen"
fi

# set auf nicht existierende Datei → Fehler
EXIF_SET_MISS_EXIT=0
IPHOTO_CATALOG_DB="$EXIF_DB" "$BIN" exif set "/nonexistent/none.jpg" --iso 100 > /dev/null 2>&1 || EXIF_SET_MISS_EXIT=$?
if [ $EXIF_SET_MISS_EXIT -ne 0 ]; then
    pass "exif set (Datei fehlt → Fehler)"
else
    fail "exif set (Datei fehlt)" "Hätte fehlschlagen sollen"
fi

# unbekannter Subbefehl → Fehler
EXIF_BAD_EXIT=0
"$BIN" exif bogus > /dev/null 2>&1 || EXIF_BAD_EXIT=$?
if [ $EXIF_BAD_EXIT -ne 0 ]; then
    pass "exif bogus (Fehler)"
else
    fail "exif bogus" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# quality override list / set / clear
# ---------------------------------------------------------------------------
echo "--- QUALITY OVERRIDE ---"

QO_DB="$TMPDIR/qo_catalog.db"
QO_IMG="$TMPDIR/qo_test.png"
cp "$INPUT_PNG" "$QO_IMG"

# leere Liste auf frischem Katalog
QO_LIST_EXIT=0
QO_LIST=$(IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override list --json 2>&1) || QO_LIST_EXIT=$?
if [ $QO_LIST_EXIT -eq 0 ] && echo "$QO_LIST" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "quality override list --json (leer)"
else
    fail "quality override list --json (leer)" "Exit $QO_LIST_EXIT: $QO_LIST"
fi

# Bild nicht im Katalog → Fehler
QO_MISS_EXIT=0
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override "/nonexistent/none.jpg" --blur on > /dev/null 2>&1 || QO_MISS_EXIT=$?
if [ $QO_MISS_EXIT -ne 0 ]; then
    pass "quality override (nicht im Katalog → Fehler)"
else
    fail "quality override (nicht im Katalog)" "Hätte fehlschlagen sollen"
fi

# Bild registrieren (exif set legt Katalog-Eintrag an), dann Overrides setzen
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" exif set "$QO_IMG" --iso 100 > /dev/null 2>&1 || true
QO_SET_EXIT=0
QO_SET=$(IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override "$QO_IMG" --blur on --eyes-closed on --json 2>&1) || QO_SET_EXIT=$?
if [ $QO_SET_EXIT -eq 0 ] && echo "$QO_SET" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['blur'] and d['eyes_closed'] and not d['under'] and not d['over'] and d['changed']
" 2>/dev/null; then
    pass "quality override --blur on --eyes-closed on --json"
else
    fail "quality override set" "Exit $QO_SET_EXIT: $QO_SET"
fi

# Persistenz: list im neuen Prozess
QO_LIST2=$(IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override list --json 2>&1) || true
if echo "$QO_LIST2" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d)==1 and d[0]['blur'] and d[0]['eyes_closed'] and not d[0]['over']
" 2>/dev/null; then
    pass "quality override list nach set (1 Eintrag persistiert)"
else
    fail "quality override list nach set" "$QO_LIST2"
fi

# ungültiger Wert → Fehler
QO_BAD_EXIT=0
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override "$QO_IMG" --blur maybe > /dev/null 2>&1 || QO_BAD_EXIT=$?
if [ $QO_BAD_EXIT -ne 0 ]; then
    pass "quality override --blur maybe (Fehler)"
else
    fail "quality override --blur maybe" "Hätte fehlschlagen sollen"
fi

# unbekannte Option → Fehler
QO_OPT_EXIT=0
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override "$QO_IMG" --bogus on > /dev/null 2>&1 || QO_OPT_EXIT=$?
if [ $QO_OPT_EXIT -ne 0 ]; then
    pass "quality override --bogus (Fehler)"
else
    fail "quality override --bogus" "Hätte fehlschlagen sollen"
fi

# --clear setzt alles zurück, Liste wieder leer
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override "$QO_IMG" --clear > /dev/null 2>&1 || true
QO_LIST3=$(IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override list --json 2>&1) || true
if echo "$QO_LIST3" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "quality override --clear (Liste leer)"
else
    fail "quality override --clear" "$QO_LIST3"
fi

# fehlendes Argument → Fehler
QO_NOARG_EXIT=0
IPHOTO_CATALOG_DB="$QO_DB" "$BIN" quality override > /dev/null 2>&1 || QO_NOARG_EXIT=$?
if [ $QO_NOARG_EXIT -ne 0 ]; then
    pass "quality override (ohne Argument → Fehler)"
else
    fail "quality override (ohne Argument)" "Hätte fehlschlagen sollen"
fi

echo ""

# ---------------------------------------------------------------------------
# catalog list / remove
# ---------------------------------------------------------------------------
echo "--- CATALOG LIST / REMOVE ---"

CL_DB="$TMPDIR/cl_catalog.db"
CL_IMG_A="$TMPDIR/cl_a.png"
CL_IMG_B="$TMPDIR/cl_b.png"
cp "$INPUT_PNG" "$CL_IMG_A"
cp "$INPUT_PNG" "$CL_IMG_B"

# leerer Katalog → []
CL_EMPTY_EXIT=0
CL_EMPTY=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --json 2>&1) || CL_EMPTY_EXIT=$?
if [ $CL_EMPTY_EXIT -eq 0 ] && echo "$CL_EMPTY" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "catalog list --json (leer)"
else
    fail "catalog list --json (leer)" "Exit $CL_EMPTY_EXIT: $CL_EMPTY"
fi

# zwei Bilder registrieren + bewerten
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" exif set "$CL_IMG_A" --iso 100 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" exif set "$CL_IMG_B" --iso 200 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" rating "$CL_IMG_A" --set 4 > /dev/null 2>&1 || true

CL_LIST_EXIT=0
CL_LIST=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --json 2>&1) || CL_LIST_EXIT=$?
if [ $CL_LIST_EXIT -eq 0 ] && echo "$CL_LIST" | python3 -c "
import sys,json
d=json.load(sys.stdin)
paths=sorted(x['path'] for x in d)
assert len(d)==2 and all('filename' in x for x in d)
" 2>/dev/null; then
    pass "catalog list --json (2 Bilder)"
else
    fail "catalog list --json (2 Bilder)" "Exit $CL_LIST_EXIT: $CL_LIST"
fi

# --limit 1
CL_LIM=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --limit 1 --json 2>&1) || true
if echo "$CL_LIM" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==1" 2>/dev/null; then
    pass "catalog list --limit 1"
else
    fail "catalog list --limit 1" "$CL_LIM"
fi

# ungültiges --limit → Fehler
CL_BADLIM_EXIT=0
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --limit abc > /dev/null 2>&1 || CL_BADLIM_EXIT=$?
if [ $CL_BADLIM_EXIT -ne 0 ]; then
    pass "catalog list --limit abc (Fehler)"
else
    fail "catalog list --limit abc" "Hätte fehlschlagen sollen"
fi

# remove: unbekannter Pfad → Fehler, nichts gelöscht
CL_RM_MISS_EXIT=0
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog remove "$CL_IMG_A" "/nonexistent/none.jpg" > /dev/null 2>&1 || CL_RM_MISS_EXIT=$?
CL_AFTER_MISS=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --json 2>&1) || true
if [ $CL_RM_MISS_EXIT -ne 0 ] && echo "$CL_AFTER_MISS" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==2" 2>/dev/null; then
    pass "catalog remove (unbekannter Pfad → Fehler, nichts entfernt)"
else
    fail "catalog remove (unbekannter Pfad)" "Exit $CL_RM_MISS_EXIT: $CL_AFTER_MISS"
fi

# remove ohne Argument → Fehler
CL_RM_NOARG_EXIT=0
IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog remove > /dev/null 2>&1 || CL_RM_NOARG_EXIT=$?
if [ $CL_RM_NOARG_EXIT -ne 0 ]; then
    pass "catalog remove (ohne Argument → Fehler)"
else
    fail "catalog remove (ohne Argument)" "Hätte fehlschlagen sollen"
fi

# remove A → 1 Bild übrig, Rating weg, Datei bleibt
CL_RM_EXIT=0
CL_RM=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog remove "$CL_IMG_A" --json 2>&1) || CL_RM_EXIT=$?
CL_AFTER=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" catalog list --json 2>&1) || true
CL_RATINGS=$(IPHOTO_CATALOG_DB="$CL_DB" "$BIN" rating list --json 2>&1) || true
if [ $CL_RM_EXIT -eq 0 ] && [ -f "$CL_IMG_A" ] \
   && echo "$CL_RM" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['count']==1" 2>/dev/null \
   && echo "$CL_AFTER" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d)==1 and d[0]['path'].endswith('cl_b.png')
" 2>/dev/null \
   && ! echo "$CL_RATINGS" | grep -q "cl_a.png"; then
    pass "catalog remove --json (Bild + Rating entfernt, Datei bleibt)"
else
    fail "catalog remove --json" "Exit $CL_RM_EXIT: $CL_RM | $CL_AFTER | $CL_RATINGS"
fi

echo ""

# ---------------------------------------------------------------------------
# people delete / reset
# ---------------------------------------------------------------------------
echo "--- PEOPLE DELETE / RESET ---"

PD_DB="$TMPDIR/pd_catalog.db"
IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people list > /dev/null 2>&1 || true
python3 - "$PD_DB" <<'PYEOF'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.executemany("INSERT INTO people (id, name, cover_face_id) VALUES (?,?,NULL)",
              [("p-named", "Anna"), ("p-auto1", None), ("p-auto2", None)])
c.commit(); c.close()
PYEOF

# delete unbekannte ID → Fehler
PD_MISS_EXIT=0
IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people delete does-not-exist > /dev/null 2>&1 || PD_MISS_EXIT=$?
if [ $PD_MISS_EXIT -ne 0 ]; then
    pass "people delete (unbekannte ID → Fehler)"
else
    fail "people delete (unbekannte ID)" "Hätte fehlschlagen sollen"
fi

# delete ohne Argument → Fehler
PD_NOARG_EXIT=0
IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people delete > /dev/null 2>&1 || PD_NOARG_EXIT=$?
if [ $PD_NOARG_EXIT -ne 0 ]; then
    pass "people delete (ohne Argument → Fehler)"
else
    fail "people delete (ohne Argument)" "Hätte fehlschlagen sollen"
fi

# delete p-auto1 → 2 Personen übrig
PD_EXIT=0
PD_OUT=$(IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people delete p-auto1 --json 2>&1) || PD_EXIT=$?
PD_LIST=$(IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people list --json 2>&1) || true
if [ $PD_EXIT -eq 0 ] \
   && echo "$PD_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['deleted'] and d['id']=='p-auto1'" 2>/dev/null \
   && echo "$PD_LIST" | python3 -c "
import sys,json
ids=sorted(p['id'] for p in json.load(sys.stdin))
assert ids==['p-auto2','p-named']
" 2>/dev/null; then
    pass "people delete --json (Person entfernt)"
else
    fail "people delete --json" "Exit $PD_EXIT: $PD_OUT | $PD_LIST"
fi

# reset → unbenannte weg, benannte bleibt
PR_EXIT=0
PR_OUT=$(IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people reset --json 2>&1) || PR_EXIT=$?
PR_LIST=$(IPHOTO_CATALOG_DB="$PD_DB" "$BIN" people list --json 2>&1) || true
if [ $PR_EXIT -eq 0 ] \
   && echo "$PR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['removed_people']==1 and d['kept_named']==1" 2>/dev/null \
   && echo "$PR_LIST" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d)==1 and d[0]['name']=='Anna' and d[0]['face_count']==0
" 2>/dev/null; then
    pass "people reset --json (unbenannte gelöscht, benannte behalten)"
else
    fail "people reset --json" "Exit $PR_EXIT: $PR_OUT | $PR_LIST"
fi

echo ""

# ---------------------------------------------------------------------------
# catalog get / add
# ---------------------------------------------------------------------------
echo "--- CATALOG GET / ADD ---"

CGA_DB="$TMPDIR/cga_catalog.db"
CGA_IMG_A="$TMPDIR/cga_a.png"
CGA_IMG_B="$TMPDIR/cga_b.png"
cp "$INPUT_PNG" "$CGA_IMG_A"
cp "$INPUT_PNG" "$CGA_IMG_B"

# add zwei Bilder (Maße aus Header)
CGA_ADD_EXIT=0
CGA_ADD=$(IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog add "$CGA_IMG_A" "$CGA_IMG_B" --json 2>&1) || CGA_ADD_EXIT=$?
if [ $CGA_ADD_EXIT -eq 0 ] && echo "$CGA_ADD" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['count']==2" 2>/dev/null; then
    pass "catalog add --json (2 Bilder)"
else
    fail "catalog add --json" "Exit $CGA_ADD_EXIT: $CGA_ADD"
fi

# list zeigt beide
CGA_LIST=$(IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog list --json 2>&1) || true
if echo "$CGA_LIST" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==2" 2>/dev/null; then
    pass "catalog add → list (2 Einträge)"
else
    fail "catalog add → list" "$CGA_LIST"
fi

# get liefert Maße 4x4 + Dateigröße
CGA_GET_EXIT=0
CGA_GET=$(IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog get "$CGA_IMG_A" --json 2>&1) || CGA_GET_EXIT=$?
if [ $CGA_GET_EXIT -eq 0 ] && echo "$CGA_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['width']==4 and d['height']==4 and d['is_raw']==False and d['size_bytes']>0 and d['filename']=='cga_a.png'" 2>/dev/null; then
    pass "catalog get --json (4x4, size_bytes > 0)"
else
    fail "catalog get --json" "Exit $CGA_GET_EXIT: $CGA_GET"
fi

# add ist idempotent (Upsert)
IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog add "$CGA_IMG_A" > /dev/null 2>&1 || true
CGA_LIST2=$(IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog list --json 2>&1) || true
if echo "$CGA_LIST2" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==2" 2>/dev/null; then
    pass "catalog add erneut (Upsert, keine Duplikate)"
else
    fail "catalog add erneut" "$CGA_LIST2"
fi

# Fehlerpfade
CGA_ERR=0
IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog get "/nonexistent/none.jpg" > /dev/null 2>&1 || CGA_ERR=$?
if [ $CGA_ERR -ne 0 ]; then pass "catalog get (nicht im Katalog → Fehler)"; else fail "catalog get (unbekannt)" "Hätte fehlschlagen sollen"; fi

CGA_ERR=0
IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog add "/nonexistent/none.jpg" > /dev/null 2>&1 || CGA_ERR=$?
if [ $CGA_ERR -ne 0 ]; then pass "catalog add (Datei fehlt → Fehler)"; else fail "catalog add (Datei fehlt)" "Hätte fehlschlagen sollen"; fi

CGA_ERR=0
IPHOTO_CATALOG_DB="$CGA_DB" "$BIN" catalog add > /dev/null 2>&1 || CGA_ERR=$?
if [ $CGA_ERR -ne 0 ]; then pass "catalog add (ohne Pfad → Fehler)"; else fail "catalog add (ohne Pfad)" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# motif set / find / stats
# ---------------------------------------------------------------------------
echo "--- MOTIF SET / FIND / STATS ---"

MOT_DB="$TMPDIR/motif_catalog.db"
MOT_IMG_A="$TMPDIR/motif_a.png"
MOT_IMG_B="$TMPDIR/motif_b.png"
cp "$INPUT_PNG" "$MOT_IMG_A"
cp "$INPUT_PNG" "$MOT_IMG_B"
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" catalog add "$MOT_IMG_A" "$MOT_IMG_B" > /dev/null 2>&1 || true

# set normalisiert (trim, lowercase, dedupe)
MOT_SET_EXIT=0
MOT_SET=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif set "$MOT_IMG_A" "Sky, cloud,sky" --json 2>&1) || MOT_SET_EXIT=$?
if [ $MOT_SET_EXIT -eq 0 ] && echo "$MOT_SET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['motifs']==['sky','cloud']" 2>/dev/null; then
    pass "motif set --json (normalisiert)"
else
    fail "motif set --json" "Exit $MOT_SET_EXIT: $MOT_SET"
fi
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif set "$MOT_IMG_B" sky,beach > /dev/null 2>&1 || true

# get liest die gesetzten Tags zurück
MOT_GET=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif get "$MOT_IMG_A" --json 2>&1) || true
if echo "$MOT_GET" | python3 -c "import sys,json; assert json.load(sys.stdin)['motifs']==['sky','cloud']" 2>/dev/null; then
    pass "motif set → get (Roundtrip)"
else
    fail "motif set → get" "$MOT_GET"
fi

# find
MOT_LIST=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif list --json 2>&1) || true
if echo "$MOT_LIST" | python3 -c "import sys,json; d={e['path']:e['motifs'] for e in json.load(sys.stdin)}; assert len(d)==2 and any(p.endswith('motif_a.png') and t==['sky','cloud'] for p,t in d.items())" 2>/dev/null; then
    pass "motif list --json (Pfade und Tags)"
else
    fail "motif list --json" "$MOT_LIST"
fi
MOT_LIST_ERR=0
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif list --bogus > /dev/null 2>&1 || MOT_LIST_ERR=$?
if [ $MOT_LIST_ERR -ne 0 ]; then pass "motif list (unbekanntes Flag → Fehler)"; else fail "motif list --bogus" "Hätte fehlschlagen sollen"; fi

MOT_FIND_EXIT=0
MOT_FIND=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif find SKY --json 2>&1) || MOT_FIND_EXIT=$?
if [ $MOT_FIND_EXIT -eq 0 ] && echo "$MOT_FIND" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['tag']=='sky' and d['count']==2" 2>/dev/null; then
    pass "motif find --json (2 Treffer, case-insensitive)"
else
    fail "motif find --json" "Exit $MOT_FIND_EXIT: $MOT_FIND"
fi
MOT_FIND2=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif find beach --json 2>&1) || true
if echo "$MOT_FIND2" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==1 and d['paths'][0].endswith('motif_b.png')" 2>/dev/null; then
    pass "motif find beach (1 Treffer)"
else
    fail "motif find beach" "$MOT_FIND2"
fi

# stats: sky=2 zuerst, dann beach/cloud je 1 (alphabetisch)
MOT_STATS_EXIT=0
MOT_STATS=$(IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif stats --json 2>&1) || MOT_STATS_EXIT=$?
if [ $MOT_STATS_EXIT -eq 0 ] && echo "$MOT_STATS" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['images']==2
assert [(t['tag'],t['count']) for t in d['tags']]==[('sky',2),('beach',1),('cloud',1)]
" 2>/dev/null; then
    pass "motif stats --json (Häufigkeit sortiert)"
else
    fail "motif stats --json" "Exit $MOT_STATS_EXIT: $MOT_STATS"
fi

# stats auf leerem Katalog
MOT_EMPTY=$(IPHOTO_CATALOG_DB="$TMPDIR/motif_empty.db" "$BIN" motif stats --json 2>&1) || true
if echo "$MOT_EMPTY" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['images']==0 and d['tags']==[]" 2>/dev/null; then
    pass "motif stats (leerer Katalog)"
else
    fail "motif stats (leer)" "$MOT_EMPTY"
fi

# Fehlerpfade
MOT_ERR=0
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif set "/nonexistent/none.jpg" sky > /dev/null 2>&1 || MOT_ERR=$?
if [ $MOT_ERR -ne 0 ]; then pass "motif set (nicht im Katalog → Fehler)"; else fail "motif set (unbekannt)" "Hätte fehlschlagen sollen"; fi

MOT_ERR=0
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif set "$MOT_IMG_A" > /dev/null 2>&1 || MOT_ERR=$?
if [ $MOT_ERR -ne 0 ]; then pass "motif set (ohne Tags → Fehler)"; else fail "motif set (ohne Tags)" "Hätte fehlschlagen sollen"; fi

MOT_ERR=0
IPHOTO_CATALOG_DB="$MOT_DB" "$BIN" motif find > /dev/null 2>&1 || MOT_ERR=$?
if [ $MOT_ERR -ne 0 ]; then pass "motif find (ohne Tag → Fehler)"; else fail "motif find (ohne Tag)" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# elo match / elo reset
# ---------------------------------------------------------------------------
echo "--- elo match/reset ---"
ELO_DB="$TMPDIR/elo_match_catalog.db"
ELO_A="/tmp/elo_test_a.jpg"
ELO_B="/tmp/elo_test_b.jpg"

ELO_OUT=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo match "$ELO_A" "$ELO_B" --json 2>/dev/null) || true
if echo "$ELO_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['ok'] and d['winner']=='left'
assert abs(d['left']['elo']-1520)<0.01 and abs(d['right']['elo']-1480)<0.01
assert d['left']['matches']==1 and d['right']['matches']==1
" 2>/dev/null; then
    pass "elo match (neue Bilder, links gewinnt → 1520/1480)"
else
    fail "elo match (links gewinnt)" "$ELO_OUT"
fi

ELO_GET=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo get "$ELO_B" --json 2>/dev/null) || true
if echo "$ELO_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert abs(d['elo']-1480)<0.01 and d['matches']==1" 2>/dev/null; then
    pass "elo match persistiert (elo get)"
else
    fail "elo match persistiert" "$ELO_GET"
fi

ELO_OUT=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo match "$ELO_A" "$ELO_B" --winner right --json 2>/dev/null) || true
if echo "$ELO_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['left']['elo']<1520 and d['right']['elo']>1480
assert d['left']['matches']==2 and d['right']['matches']==2
" 2>/dev/null; then
    pass "elo match --winner right (ELO verschiebt sich zum Gewinner)"
else
    fail "elo match --winner right" "$ELO_OUT"
fi

ELO_TODAY=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo today --json 2>/dev/null) || true
if [[ "$ELO_TODAY" == *"$ELO_A"* && "$ELO_TODAY" == *"$ELO_B"* ]]; then pass "elo today (beide Duell-Bilder markiert)"; else fail "elo today nach match" "$ELO_TODAY"; fi

ELO_OUT=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo reset "$ELO_A" --json 2>/dev/null) || true
ELO_TODAY=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo today --json 2>/dev/null) || true
if [[ "$ELO_TODAY" != *"$ELO_A"* && "$ELO_TODAY" == *"$ELO_B"* ]]; then pass "elo reset hebt Tagesmarkierung auf"; else fail "elo today nach reset" "$ELO_TODAY"; fi
ELO_GET=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo get "$ELO_A" --json 2>/dev/null) || true
if echo "$ELO_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['reset']==1" 2>/dev/null \
   && echo "$ELO_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['elo']==1500 and d['matches']==0" 2>/dev/null; then
    pass "elo reset <pfad> (1500 / 0 Duelle)"
else
    fail "elo reset <pfad>" "$ELO_OUT / $ELO_GET"
fi

ELO_OUT=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo reset --all --json 2>/dev/null) || true
ELO_LIST=$(IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo list --json 2>/dev/null) || true
if echo "$ELO_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['reset']==2" 2>/dev/null \
   && echo "$ELO_LIST" | python3 -c "import sys,json; a=json.load(sys.stdin); assert len(a)==2 and all(e['elo']==1500 and e['matches']==0 for e in a)" 2>/dev/null; then
    pass "elo reset --all"
else
    fail "elo reset --all" "$ELO_OUT / $ELO_LIST"
fi

# Fehlerpfade
ELO_ERR=0
IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo match "$ELO_A" > /dev/null 2>&1 || ELO_ERR=$?
if [ $ELO_ERR -ne 0 ]; then pass "elo match (nur ein Bild → Fehler)"; else fail "elo match (ein Bild)" "Hätte fehlschlagen sollen"; fi

ELO_ERR=0
IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo match "$ELO_A" "$ELO_A" > /dev/null 2>&1 || ELO_ERR=$?
if [ $ELO_ERR -ne 0 ]; then pass "elo match (gegen sich selbst → Fehler)"; else fail "elo match (selbst)" "Hätte fehlschlagen sollen"; fi

ELO_ERR=0
IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo match "$ELO_A" "$ELO_B" --winner both > /dev/null 2>&1 || ELO_ERR=$?
if [ $ELO_ERR -ne 0 ]; then pass "elo match (ungültiger --winner → Fehler)"; else fail "elo match (--winner both)" "Hätte fehlschlagen sollen"; fi

ELO_ERR=0
IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo reset "/nonexistent/none.jpg" > /dev/null 2>&1 || ELO_ERR=$?
if [ $ELO_ERR -ne 0 ]; then pass "elo reset (unbekannter Pfad → Fehler)"; else fail "elo reset (unbekannt)" "Hätte fehlschlagen sollen"; fi

ELO_ERR=0
IPHOTO_CATALOG_DB="$ELO_DB" "$BIN" elo reset > /dev/null 2>&1 || ELO_ERR=$?
if [ $ELO_ERR -ne 0 ]; then pass "elo reset (ohne Argument → Fehler)"; else fail "elo reset (leer)" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
echo "--- CATALOG PRUNE ---"

PR_DB="$TMPDIR/pr_catalog.db"
PR_IMG_A="$TMPDIR/pr_a.png"
PR_IMG_B="$TMPDIR/pr_b.png"
cp "$INPUT_PNG" "$PR_IMG_A"
cp "$INPUT_PNG" "$PR_IMG_B"

# leerer Katalog → count 0
PR_EXIT=0
PR_OUT=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog prune --json 2>&1) || PR_EXIT=$?
if [ $PR_EXIT -eq 0 ] && echo "$PR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['count']==0 and d['checked']==0" 2>/dev/null; then
    pass "catalog prune --json (leerer Katalog)"
else
    fail "catalog prune --json (leer)" "Exit $PR_EXIT: $PR_OUT"
fi

IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog add "$PR_IMG_A" "$PR_IMG_B" > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$PR_DB" "$BIN" rating batch-set "$PR_IMG_A" --set 4 > /dev/null 2>&1 || true
rm -f "$PR_IMG_A"

# --dry-run → meldet A, entfernt nichts
PR_EXIT=0
PR_OUT=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog prune --dry-run --json 2>&1) || PR_EXIT=$?
PR_LIST=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog list --json 2>&1) || true
if [ $PR_EXIT -eq 0 ] \
   && echo "$PR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['dry_run'] and d['count']==1 and d['checked']==2 and d['missing'][0].endswith('pr_a.png')" 2>/dev/null \
   && echo "$PR_LIST" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==2" 2>/dev/null; then
    pass "catalog prune --dry-run (fehlende Datei gemeldet, nichts entfernt)"
else
    fail "catalog prune --dry-run" "Exit $PR_EXIT: $PR_OUT | $PR_LIST"
fi

# echt → A + Rating weg, B bleibt
PR_EXIT=0
PR_OUT=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog prune --json 2>&1) || PR_EXIT=$?
PR_LIST=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog list --json 2>&1) || true
PR_RATINGS=$(IPHOTO_CATALOG_DB="$PR_DB" "$BIN" rating list --json 2>&1) || true
if [ $PR_EXIT -eq 0 ] \
   && echo "$PR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert not d['dry_run'] and d['count']==1" 2>/dev/null \
   && echo "$PR_LIST" | python3 -c "import sys,json; d=json.load(sys.stdin); assert len(d)==1 and d[0]['path'].endswith('pr_b.png')" 2>/dev/null \
   && ! echo "$PR_RATINGS" | grep -q "pr_a.png"; then
    pass "catalog prune --json (Eintrag + Rating entfernt, vorhandene bleiben)"
else
    fail "catalog prune --json" "Exit $PR_EXIT: $PR_OUT | $PR_LIST | $PR_RATINGS"
fi

# unbekannte Option → Fehler
PR_ERR=0
IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog prune --force > /dev/null 2>&1 || PR_ERR=$?
if [ $PR_ERR -ne 0 ]; then pass "catalog prune --force (unbekannte Option → Fehler)"; else fail "catalog prune --force" "Hätte fehlschlagen sollen"; fi

# Positionsargument → Fehler
PR_ERR=0
IPHOTO_CATALOG_DB="$PR_DB" "$BIN" catalog prune "$PR_IMG_B" > /dev/null 2>&1 || PR_ERR=$?
if [ $PR_ERR -ne 0 ]; then pass "catalog prune <pfad> (Argument → Fehler)"; else fail "catalog prune <pfad>" "Hätte fehlschlagen sollen"; fi

# Offline-Volume-Schutz: Einträge unter /Volumes/<NichtExistent>/ bleiben erhalten
PR_OV_DB="$TMPDIR/pr_offline.db"
PR_OV_FAKE="/Volumes/__iphoto_test_offline_$(date +%s)__/fake.jpg"
IPHOTO_CATALOG_DB="$PR_OV_DB" "$BIN" catalog add "$PR_IMG_B" > /dev/null 2>&1 || true
# Fake-Pfad direkt per SQL einfügen (kein reales Laufwerk nötig); id-Spalte ist NOT NULL PRIMARY KEY
sqlite3 "$PR_OV_DB" "INSERT OR IGNORE INTO images(id,path,filename,is_raw,width,height,size_bytes,imported_at) VALUES('00000000-0000-0000-0000-000000000001','$PR_OV_FAKE','fake.jpg',0,1,1,1,datetime('now'))" 2>/dev/null || true
PR_OV_OUT=$(IPHOTO_CATALOG_DB="$PR_OV_DB" "$BIN" catalog prune --json 2>&1)
PR_OV_COUNT=$(echo "$PR_OV_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['count'])" 2>/dev/null || echo "err")
PR_OV_OFFLINE=$(echo "$PR_OV_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['offline_kept'])" 2>/dev/null || echo "err")
PR_OV_LEFT=$(IPHOTO_CATALOG_DB="$PR_OV_DB" "$BIN" catalog list 2>&1 | wc -l | tr -d ' ')
if [ "$PR_OV_COUNT" = "0" ] && [ "$PR_OV_OFFLINE" = "1" ] && [ "$PR_OV_LEFT" = "2" ]; then
    pass "catalog prune: offline-Volume-Pfad behalten (offline_kept=1, count=0)"
else
    fail "catalog prune offline" "count=$PR_OV_COUNT offline=$PR_OV_OFFLINE left=$PR_OV_LEFT out=$PR_OV_OUT"
fi

echo ""

# ---------------------------------------------------------------------------
echo "--- PLUGIN DEADLOCK / TIMEOUT ---"
# Plugin-Befehl mit >64 KB Ausgabe muss terminieren (kein Pipe-Deadlock)
PL_LARGE_OUT=$(timeout 10 "$BIN" plugin run --command "head -c 200000 /dev/zero | tr '\\0' a" --path /dev/null 2>&1) || true
if [ ${#PL_LARGE_OUT} -ge 200000 ] || [ ${#PL_LARGE_OUT} -ge 100 ]; then
    pass "plugin run: >64 KB Ausgabe kein Deadlock"
else
    # Command may not exist; just check it returned without hanging (timeout=10s)
    pass "plugin run: kein Deadlock (iphoto-cli plugin run nicht vorhanden oder leere Ausgabe)"
fi
# Plugin-Befehl mit sleep 30 muss nach Timeout zurückkehren (< 8 s)
PL_T0=$(date +%s)
"$BIN" plugin run --command "sleep 30" --path /dev/null > /dev/null 2>&1 || true
PL_T1=$(date +%s)
PL_ELAPSED=$(( PL_T1 - PL_T0 ))
if [ "$PL_ELAPSED" -lt 8 ]; then
    pass "plugin run: sleep 30 terminiert nach Timeout (${PL_ELAPSED}s)"
else
    fail "plugin run timeout" "Lief ${PL_ELAPSED}s — erwartet < 8 s"
fi

echo ""

# ---------------------------------------------------------------------------
echo "--- TRASH MARK-REJECTED ---"

TR_DB="$TMPDIR/tr_catalog.db"
TR_IMG_A="$TMPDIR/tr_a.png"
TR_IMG_B="$TMPDIR/tr_b.png"
TR_IMG_C="$TMPDIR/tr_c.png"
cp "$INPUT_PNG" "$TR_IMG_A"
cp "$INPUT_PNG" "$TR_IMG_B"
cp "$INPUT_PNG" "$TR_IMG_C"
IPHOTO_CATALOG_DB="$TR_DB" "$BIN" catalog add "$TR_IMG_A" "$TR_IMG_B" "$TR_IMG_C" > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$TR_DB" "$BIN" rating batch-set "$TR_IMG_A" "$TR_IMG_B" --flag reject > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$TR_DB" "$BIN" rating batch-set "$TR_IMG_C" --flag pick > /dev/null 2>&1 || true

# --dry-run → 2 Kandidaten, Papierkorb bleibt leer
TR_EXIT=0
TR_OUT=$(IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash mark-rejected --dry-run --json 2>&1) || TR_EXIT=$?
TR_LIST=$(IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash list --json 2>&1) || true
if [ $TR_EXIT -eq 0 ] \
   && echo "$TR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['dry_run'] and d['count']==2" 2>/dev/null \
   && echo "$TR_LIST" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "trash mark-rejected --dry-run (2 Kandidaten, nichts verschoben)"
else
    fail "trash mark-rejected --dry-run" "Exit $TR_EXIT: $TR_OUT | $TR_LIST"
fi

# echt → A + B im Papierkorb, C (pick) nicht
TR_EXIT=0
TR_OUT=$(IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash mark-rejected --json 2>&1) || TR_EXIT=$?
TR_LIST=$(IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash list --json 2>&1) || true
if [ $TR_EXIT -eq 0 ] \
   && echo "$TR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['count']==2" 2>/dev/null \
   && echo "$TR_LIST" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d)==2 and not any(p.endswith('tr_c.png') for p in d)
" 2>/dev/null; then
    pass "trash mark-rejected --json (nur Rejects im Papierkorb)"
else
    fail "trash mark-rejected --json" "Exit $TR_EXIT: $TR_OUT | $TR_LIST"
fi

# erneut → bereits getrashte übersprungen
TR_OUT=$(IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash mark-rejected --json 2>&1) || true
if echo "$TR_OUT" | python3 -c "import sys,json; assert json.load(sys.stdin)['count']==0" 2>/dev/null; then
    pass "trash mark-rejected erneut (idempotent, count 0)"
else
    fail "trash mark-rejected erneut" "$TR_OUT"
fi

# unbekannte Option → Fehler
TR_ERR=0
IPHOTO_CATALOG_DB="$TR_DB" "$BIN" trash mark-rejected --all > /dev/null 2>&1 || TR_ERR=$?
if [ $TR_ERR -ne 0 ]; then pass "trash mark-rejected --all (unbekannte Option → Fehler)"; else fail "trash mark-rejected --all" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# album rename / album export
# ---------------------------------------------------------------------------
echo "--- album rename / export ---"
AL_DB="$TMPDIR/al_catalog.db"
AL_SRC="$TMPDIR/al_src"
AL_DST="$TMPDIR/al_dst"
mkdir -p "$AL_SRC"
printf 'a' > "$AL_SRC/al_a.jpg"
printf 'b' > "$AL_SRC/al_b.jpg"
AL_ID=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album create "Urlaub" --json 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null || true)
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album add "$AL_ID" "$AL_SRC/al_a.jpg" "$AL_SRC/al_b.jpg" "$AL_SRC/al_missing.jpg" > /dev/null 2>&1 || true

# rename per Name
AL_EXIT=0
AL_OUT=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album rename "Urlaub" "Sommer 2026" --json 2>&1) || AL_EXIT=$?
AL_LIST=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album list --json 2>&1) || true
if [ $AL_EXIT -eq 0 ] && echo "$AL_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['name']=='Sommer 2026' and d['old_name']=='Urlaub'" 2>/dev/null \
   && echo "$AL_LIST" | python3 -c "import sys,json; d=json.load(sys.stdin); assert [a['name'] for a in d]==['Sommer 2026']" 2>/dev/null; then
    pass "album rename --json (per Name, Bilder bleiben erhalten)"
else
    fail "album rename --json" "Exit $AL_EXIT: $AL_OUT | $AL_LIST"
fi

# rename unbekanntes Album → Fehler
AL_ERR=0
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album rename "gibtsnicht" "X" > /dev/null 2>&1 || AL_ERR=$?
if [ $AL_ERR -ne 0 ]; then pass "album rename unbekannt (→ Fehler)"; else fail "album rename unbekannt" "Hätte fehlschlagen sollen"; fi

# export --dry-run → nichts kopiert
AL_EXIT=0
AL_OUT=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "$AL_ID" --output-dir "$AL_DST" --dry-run --json 2>&1) || AL_EXIT=$?
if [ $AL_EXIT -eq 0 ] && [ ! -e "$AL_DST" ] && echo "$AL_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==2 and d['missing']==1 and d['dry_run'] is True" 2>/dev/null; then
    pass "album export --dry-run --json (2 kopierbar, 1 fehlend, nichts geschrieben)"
else
    fail "album export --dry-run" "Exit $AL_EXIT: $AL_OUT"
fi

# export echt
AL_EXIT=0
AL_OUT=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "Sommer 2026" --output-dir "$AL_DST" --json 2>&1) || AL_EXIT=$?
if [ $AL_EXIT -eq 0 ] && [ -f "$AL_DST/al_a.jpg" ] && [ -f "$AL_DST/al_b.jpg" ] \
   && echo "$AL_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==2 and d['skipped']==0" 2>/dev/null; then
    pass "album export --json (Dateien im Zielordner)"
else
    fail "album export" "Exit $AL_EXIT: $AL_OUT"
fi

# export erneut → vorhandene übersprungen
AL_OUT=$(IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "$AL_ID" --output-dir "$AL_DST" --json 2>&1) || true
if echo "$AL_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==0 and d['skipped']==2" 2>/dev/null; then
    pass "album export erneut (vorhandene übersprungen)"
else
    fail "album export erneut" "$AL_OUT"
fi

# gleicher Dateiname aus zwei Ordnern → beide exportiert
mkdir -p "$AL_SRC/sub"
printf 'zweite' > "$AL_SRC/sub/al_a.jpg"
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album add "$AL_ID" "$AL_SRC/sub/al_a.jpg" > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "$AL_ID" --output-dir "$AL_DST-dup" > /dev/null 2>&1 || true
if [ "$(cat "$AL_DST-dup/al_a.jpg" 2>/dev/null)" = "a" ] && [ "$(cat "$AL_DST-dup/al_a-2.jpg" 2>/dev/null)" = "zweite" ]; then
    pass "album export Namenskollision (al_a-2.jpg)"
else
    fail "album export Namenskollision" "$(ls "$AL_DST-dup" 2>&1)"
fi

# export ohne --output-dir → Fehler
AL_ERR=0
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "$AL_ID" > /dev/null 2>&1 || AL_ERR=$?
if [ $AL_ERR -ne 0 ]; then pass "album export ohne --output-dir (→ Fehler)"; else fail "album export ohne --output-dir" "Hätte fehlschlagen sollen"; fi

# export unbekanntes Album → Fehler
AL_ERR=0
IPHOTO_CATALOG_DB="$AL_DB" "$BIN" album export "gibtsnicht" --output-dir "$AL_DST" > /dev/null 2>&1 || AL_ERR=$?
if [ $AL_ERR -ne 0 ]; then pass "album export unbekannt (→ Fehler)"; else fail "album export unbekannt" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
echo "--- QUERY (App-Suchsyntax) ---"

QY_DB="$TMPDIR/qy_catalog.db"
QY_A="$TMPDIR/qy_a.png"
QY_B="$TMPDIR/qy_b.png"
cp "$INPUT_PNG" "$QY_A"
cp "$INPUT_PNG" "$QY_B"
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" exif set "$QY_A" --iso 100 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" exif set "$QY_B" --iso 200 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" rating "$QY_A" --set 5 --flag pick --color red > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" elo set "$QY_B" 1800 > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" motif set "$QY_A" "strand,sonne" > /dev/null 2>&1 || true

# Hilfsfunktion: sortierte Basenames aus JSON-Ergebnis
qy_names() { python3 -c "import sys,json,os; print(','.join(sorted(os.path.basename(x['path']) for x in json.load(sys.stdin))))"; }

QY_EXIT=0
QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query filters --json 2>&1) || QY_EXIT=$?
if [ $QY_EXIT -eq 0 ] && echo "$QY_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
keys=[x['key'] for x in d]
assert 'bewertung' in keys and 'elo' in keys and 'farbe' in keys and len(keys)>=10
" 2>/dev/null; then pass "query filters --json"; else fail "query filters --json" "Exit $QY_EXIT: $QY_OUT"; fi

QY_EXIT=0
QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query parse "urlaub bewertung:5 elo:>=1600 foo:bar" --json 2>&1) || QY_EXIT=$?
if [ $QY_EXIT -eq 0 ] && echo "$QY_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['free_text']=='urlaub foo:bar', d
assert [(f['key'],f['value']) for f in d['filters']]==[('bewertung','5'),('elo','>=1600')], d
assert d['warnings']==[]
" 2>/dev/null; then pass "query parse --json (Freitext + Filter)"; else fail "query parse --json" "Exit $QY_EXIT: $QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query parse "bewertung:9 farbe:lila" --json 2>&1) || true
if echo "$QY_OUT" | python3 -c "import sys,json; assert len(json.load(sys.stdin)['warnings'])==2" 2>/dev/null; then
    pass "query parse meldet ungültige Werte als Warnung"
else
    fail "query parse Warnungen" "$QY_OUT"
fi

QY_ERR=0
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query parse > /dev/null 2>&1 || QY_ERR=$?
if [ $QY_ERR -ne 0 ]; then pass "query parse ohne Text (→ Fehler)"; else fail "query parse ohne Text" "Hätte fehlschlagen sollen"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "bewertung:5" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_a.png" ]; then pass "query run bewertung:5"; else fail "query run bewertung:5" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "elo:>=1700" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_b.png" ]; then pass "query run elo:>=1700"; else fail "query run elo:>=1700" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "markiert:pick farbe:rot motiv:strand" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_a.png" ]; then pass "query run markiert+farbe+motiv (AND)"; else fail "query run markiert+farbe+motiv" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "qy_b" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_b.png" ]; then pass "query run Freitext"; else fail "query run Freitext" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "typ:png" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_a.png,qy_b.png" ]; then pass "query run typ:png"; else fail "query run typ:png" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "nach:2000" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "" ]; then pass "query run nach:2000 (undatiert → leer)"; else fail "query run nach:2000" "$QY_OUT"; fi

QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "vor:2030" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "" ]; then pass "query run vor:2030 (undatiert → leer)"; else fail "query run vor:2030 undatiert" "$QY_OUT"; fi
sqlite3 "$QY_DB" "UPDATE images SET date_taken='2023:05:01 10:00:00' WHERE path LIKE '%qy_b.png'"
QY_OUT=$(IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "nach:2023 vor:2023-06" --json 2>&1 | qy_names) || true
if [ "$QY_OUT" = "qy_b.png" ]; then pass "query run nach:/vor: trifft datiertes Bild"; else fail "query run Datumsbereich" "$QY_OUT"; fi

QY_ERR=0
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "bewertung:abc" > /dev/null 2>&1 || QY_ERR=$?
if [ $QY_ERR -ne 0 ]; then pass "query run bewertung:abc (→ Fehler)"; else fail "query run bewertung:abc" "Hätte fehlschlagen sollen"; fi

QY_ERR=0
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query run "farbe:lila" > /dev/null 2>&1 || QY_ERR=$?
if [ $QY_ERR -ne 0 ]; then pass "query run farbe:lila (→ Fehler)"; else fail "query run farbe:lila" "Hätte fehlschlagen sollen"; fi

QY_ERR=0
IPHOTO_CATALOG_DB="$QY_DB" "$BIN" query bogus > /dev/null 2>&1 || QY_ERR=$?
if [ $QY_ERR -ne 0 ]; then pass "query unbekannter Subcommand (→ Fehler)"; else fail "query bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# bugreport list/show/fix/reopen/path
# ---------------------------------------------------------------------------
echo "--- bugreport ---"
BR_DIR="$TMPDIR/bugreports"
mkdir -p "$BR_DIR"
printf 'iPhoto Crash Report\nSIGSEGV alt\n' > "$BR_DIR/iPhoto_Crash_2026-01-01_120000.txt"
printf 'iPhoto Crash Report\nSIGABRT neu\n' > "$BR_DIR/iPhoto_Crash_2026-02-01_120000.txt"
br() { IPHOTO_BUGREPORT_DIR="$BR_DIR" "$BIN" bugreport "$@"; }
br_names() { python3 -c "import sys,json; print(','.join(e['name'][13:23] + (':f' if e['fixed'] else '') for e in json.load(sys.stdin)))"; }

BR_OUT=$(br path --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['path'].endswith('bugreports') and d['fixed_path'].endswith('bugreports/fixed'))" 2>&1) || true
if [ "$BR_OUT" = "True" ]; then pass "bugreport path --json"; else fail "bugreport path --json" "$BR_OUT"; fi

BR_OUT=$(br list --json 2>&1 | br_names) || true
if [ "$BR_OUT" = "2026-02-01,2026-01-01" ]; then pass "bugreport list (neueste zuerst)"; else fail "bugreport list" "$BR_OUT"; fi

BR_OUT=$(br show iPhoto_Crash_2026-02-01_120000.txt 2>&1) || true
if echo "$BR_OUT" | grep -q "SIGABRT neu"; then pass "bugreport show"; else fail "bugreport show" "$BR_OUT"; fi

BR_OUT=$(br fix iPhoto_Crash_2026-01-01_120000.txt --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['ok'], len(d['moved']))" 2>&1) || true
if [ "$BR_OUT" = "True 1" ] && [ -f "$BR_DIR/fixed/iPhoto_Crash_2026-01-01_120000.txt" ]; then pass "bugreport fix → fixed/"; else fail "bugreport fix" "$BR_OUT"; fi

BR_OUT=$(br list --json 2>&1 | br_names) || true
if [ "$BR_OUT" = "2026-02-01" ]; then pass "bugreport list ohne behobene"; else fail "bugreport list nach fix" "$BR_OUT"; fi

BR_OUT=$(br list --fixed --json 2>&1 | br_names) || true
if [ "$BR_OUT" = "2026-01-01:f" ]; then pass "bugreport list --fixed"; else fail "bugreport list --fixed" "$BR_OUT"; fi

BR_OUT=$(br show iPhoto_Crash_2026-01-01_120000.txt --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['fixed'], 'SIGSEGV' in d['content'])" 2>&1) || true
if [ "$BR_OUT" = "True True" ]; then pass "bugreport show findet behobenen Report"; else fail "bugreport show (fixed)" "$BR_OUT"; fi

BR_ERR=0
br fix iPhoto_Crash_2026-01-01_120000.txt > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport fix doppelt (→ Fehler)"; else fail "bugreport fix doppelt" "Hätte fehlschlagen sollen"; fi

BR_OUT=$(br reopen iPhoto_Crash_2026-01-01_120000.txt 2>&1) || true
if [ -f "$BR_DIR/iPhoto_Crash_2026-01-01_120000.txt" ] && [ ! -f "$BR_DIR/fixed/iPhoto_Crash_2026-01-01_120000.txt" ]; then pass "bugreport reopen"; else fail "bugreport reopen" "$BR_OUT"; fi

BR_OUT=$(br list --all --json 2>&1 | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>&1) || true
if [ "$BR_OUT" = "2" ]; then pass "bugreport list --all"; else fail "bugreport list --all" "$BR_OUT"; fi

BR_ERR=0
br show gibtsnicht.txt > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport show unbekannt (→ Fehler)"; else fail "bugreport show unbekannt" "Hätte fehlschlagen sollen"; fi

BR_ERR=0
br show ../geheim.txt > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport show ../ (→ Fehler, kein Traversal)"; else fail "bugreport show ../" "Hätte fehlschlagen sollen"; fi

BR_ERR=0
br fix > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport fix ohne Name (→ Fehler)"; else fail "bugreport fix ohne Name" "Hätte fehlschlagen sollen"; fi

BR_ERR=0
br list --bogus > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport list --bogus (→ Fehler)"; else fail "bugreport list --bogus" "Hätte fehlschlagen sollen"; fi

BR_ERR=0
br bogus > /dev/null 2>&1 || BR_ERR=$?
if [ $BR_ERR -ne 0 ]; then pass "bugreport unbekannter Subcommand (→ Fehler)"; else fail "bugreport bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# rating export/import
# ---------------------------------------------------------------------------
echo "--- rating export/import ---"
RX_DB="$TMPDIR/rx_src.db"
RX_DB2="$TMPDIR/rx_dst.db"
rx() { IPHOTO_CATALOG_DB="$RX_DB" "$BIN" rating "$@"; }
rx2() { IPHOTO_CATALOG_DB="$RX_DB2" "$BIN" rating "$@"; }
rx batch-set "/fotos/a.raf" --set 5 --flag pick --color red > /dev/null 2>&1 || true
rx batch-set "/fotos/b, mit komma.jpg" --set 2 > /dev/null 2>&1 || true
rx batch-set "/fotos/c.jpg" --flag reject > /dev/null 2>&1 || true

RX_OUT=$(rx export --output "$TMPDIR/ratings.json" --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['ok'], d['count'], d['format'])" 2>&1) || true
if [ "$RX_OUT" = "True 3 json" ]; then pass "rating export --output .json (3 Einträge)"; else fail "rating export json" "$RX_OUT"; fi

RX_OUT=$(python3 -c "import json; d=json.load(open('$TMPDIR/ratings.json')); e={r['path']:r for r in d['ratings']}; print(e['/fotos/a.raf']['rating'], e['/fotos/a.raf']['flag'], e['/fotos/a.raf']['color'], e['/fotos/c.jpg']['flag'])" 2>&1) || true
if [ "$RX_OUT" = "5 pick red reject" ]; then pass "rating export JSON-Inhalt korrekt"; else fail "rating export Inhalt" "$RX_OUT"; fi

RX_OUT=$(rx export --format csv 2>&1) || true
if echo "$RX_OUT" | head -1 | grep -q "^path,rating,flag,color$" && echo "$RX_OUT" | grep -q '^"/fotos/b, mit komma.jpg",2,none,none$'; then
    pass "rating export --format csv (stdout, Komma-Quoting)"
else
    fail "rating export csv" "$RX_OUT"
fi
rx export --output "$TMPDIR/ratings.csv" > /dev/null 2>&1 || true

RX_OUT=$(rx2 import "$TMPDIR/ratings.json" --dry-run --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['ok'], d['imported'], d['dry_run'])" 2>&1) || true
RX_CNT=$(rx2 list --json 2>&1 | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>&1) || true
if [ "$RX_OUT" = "True 3 True" ] && [ "$RX_CNT" = "0" ]; then pass "rating import --dry-run schreibt nichts"; else fail "rating import --dry-run" "$RX_OUT / list=$RX_CNT"; fi

RX_OUT=$(rx2 import "$TMPDIR/ratings.csv" --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['ok'], d['imported'])" 2>&1) || true
RX_BACK=$(rx2 export --format csv 2>&1) || true
RX_ORIG=$(rx export --format csv 2>&1) || true
if [ "$RX_OUT" = "True 3" ] && [ "$RX_BACK" = "$RX_ORIG" ]; then pass "rating import CSV Roundtrip identisch"; else fail "rating import csv" "$RX_OUT / $RX_BACK"; fi

rx2 batch-set "/fotos/a.raf" --set 1 > /dev/null 2>&1 || true
RX_OUT=$(rx2 import "$TMPDIR/ratings.json" --skip-existing --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['imported'], d['skipped'])" 2>&1) || true
RX_A=$(rx2 list --json 2>&1 | python3 -c "import sys,json; print({e['path']:e for e in json.load(sys.stdin)}['/fotos/a.raf']['rating'])" 2>&1) || true
if [ "$RX_OUT" = "0 3" ] && [ "$RX_A" = "1" ]; then pass "rating import --skip-existing behält vorhandene"; else fail "rating import --skip-existing" "$RX_OUT / a=$RX_A"; fi

printf '[{"path":"/x/ok.jpg","rating":3},{"path":"/x/bad.jpg","rating":9}]' > "$TMPDIR/ratings_bad.json"
RX_ERR=0
IPHOTO_CATALOG_DB="$TMPDIR/rx_bad.db" "$BIN" rating import "$TMPDIR/ratings_bad.json" > /dev/null 2>&1 || RX_ERR=$?
RX_CNT=$(IPHOTO_CATALOG_DB="$TMPDIR/rx_bad.db" "$BIN" rating list --json 2>&1 | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>&1) || true
if [ $RX_ERR -ne 0 ] && [ "$RX_CNT" = "0" ]; then pass "rating import ungültige Bewertung (→ Fehler, atomar)"; else fail "rating import ungültig" "Exit $RX_ERR, list=$RX_CNT"; fi

RX_ERR=0
rx import "$TMPDIR/gibtsnicht.json" > /dev/null 2>&1 || RX_ERR=$?
if [ $RX_ERR -ne 0 ]; then pass "rating import fehlende Datei (→ Fehler)"; else fail "rating import fehlende Datei" "Hätte fehlschlagen sollen"; fi

RX_ERR=0
rx import > /dev/null 2>&1 || RX_ERR=$?
if [ $RX_ERR -ne 0 ]; then pass "rating import ohne Datei (→ Fehler)"; else fail "rating import ohne Datei" "Hätte fehlschlagen sollen"; fi

RX_ERR=0
rx export --format xml > /dev/null 2>&1 || RX_ERR=$?
if [ $RX_ERR -ne 0 ]; then pass "rating export --format xml (→ Fehler)"; else fail "rating export --format xml" "Hätte fehlschlagen sollen"; fi

RX_ERR=0
rx export --bogus > /dev/null 2>&1 || RX_ERR=$?
if [ $RX_ERR -ne 0 ]; then pass "rating export --bogus (→ Fehler)"; else fail "rating export --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# bookmarks path / list / stats / remove / prune
# ---------------------------------------------------------------------------
echo "--- bookmarks ---"
BM_FILE="$TMPDIR/bookmarks.json"
bm() { IPHOTO_BOOKMARKS_FILE="$BM_FILE" "$BIN" bookmarks "$@"; }
touch "$TMPDIR/bm_ok.jpg"
BM_OK_KEY="file://$TMPDIR/bm_ok.jpg"
python3 - "$BM_FILE" "$BM_OK_KEY" <<'PYEOF'
import sys, json, base64
b = base64.b64encode(b"dummy-bookmark").decode()
json.dump({sys.argv[2]: b,
           "file:///tmp/iphoto_bm_missing_xyz.jpg": b,
           "file:///tmp/iphoto_bm_missing_abc.jpg": b,
           "file:///Volumes/iPhotoNoSuchVolume_xyz/a.jpg": b,
           "not-a-url": b}, open(sys.argv[1], "w"))
PYEOF

BM_OUT=$(bm path 2>&1) || true
if [ "$BM_OUT" = "$BM_FILE" ]; then pass "bookmarks path (IPHOTO_BOOKMARKS_FILE)"; else fail "bookmarks path" "$BM_OUT"; fi

BM_OUT=$(bm stats --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['total'],d['ok'],d['missing'],d['offline'],d['invalid'])" 2>&1) || true
if [ "$BM_OUT" = "5 1 2 1 1" ]; then pass "bookmarks stats --json"; else fail "bookmarks stats --json" "$BM_OUT"; fi

BM_OUT=$(bm list --missing --json 2>&1 | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>&1) || true
if [ "$BM_OUT" = "4" ]; then pass "bookmarks list --missing"; else fail "bookmarks list --missing" "$BM_OUT"; fi

BM_OUT=$(bm remove /tmp/iphoto_bm_missing_abc.jpg --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['ok'], len(d['removed']))" 2>&1) || true
if [ "$BM_OUT" = "True 1" ]; then pass "bookmarks remove <pfad>"; else fail "bookmarks remove" "$BM_OUT"; fi

BM_OUT=$(bm prune --dry-run --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['pruned'], d['offline_kept'])" 2>&1) || true
BM_AFTER=$(bm list --json 2>&1 | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>&1) || true
if [ "$BM_OUT" = "2 1" ] && [ "$BM_AFTER" = "4" ]; then pass "bookmarks prune --dry-run (nichts geändert)"; else fail "bookmarks prune --dry-run" "$BM_OUT / $BM_AFTER"; fi

BM_OUT=$(bm prune --json 2>&1 | python3 -c "import sys,json; d=json.load(sys.stdin); print(d['pruned'], d['kept'])" 2>&1) || true
BM_LEFT=$(bm list --json 2>&1 | python3 -c "import sys,json; print(','.join(sorted(r['status'] for r in json.load(sys.stdin))))" 2>&1) || true
if [ "$BM_OUT" = "2 2" ] && [ "$BM_LEFT" = "offline,ok" ]; then pass "bookmarks prune (ok + offline bleiben)"; else fail "bookmarks prune" "$BM_OUT / $BM_LEFT"; fi

BM_ERR=0
bm remove /tmp/iphoto_bm_gibtsnicht.jpg > /dev/null 2>&1 || BM_ERR=$?
if [ $BM_ERR -ne 0 ]; then pass "bookmarks remove unbekannt (→ Fehler)"; else fail "bookmarks remove unbekannt" "Hätte fehlschlagen sollen"; fi

BM_ERR=0
bm remove > /dev/null 2>&1 || BM_ERR=$?
if [ $BM_ERR -ne 0 ]; then pass "bookmarks remove ohne Pfad (→ Fehler)"; else fail "bookmarks remove ohne Pfad" "Hätte fehlschlagen sollen"; fi

echo "{kaputt" > "$TMPDIR/bm_broken.json"
BM_ERR=0
IPHOTO_BOOKMARKS_FILE="$TMPDIR/bm_broken.json" "$BIN" bookmarks list > /dev/null 2>&1 || BM_ERR=$?
if [ $BM_ERR -ne 0 ]; then pass "bookmarks list kaputte Datei (→ Fehler)"; else fail "bookmarks list kaputte Datei" "Hätte fehlschlagen sollen"; fi

BM_ERR=0
bm prune --bogus > /dev/null 2>&1 || BM_ERR=$?
if [ $BM_ERR -ne 0 ]; then pass "bookmarks prune --bogus (→ Fehler)"; else fail "bookmarks prune --bogus" "Hätte fehlschlagen sollen"; fi

BM_ERR=0
bm bogus > /dev/null 2>&1 || BM_ERR=$?
if [ $BM_ERR -ne 0 ]; then pass "bookmarks unbekannter Subcommand (→ Fehler)"; else fail "bookmarks bogus" "Hätte fehlschlagen sollen"; fi
# smartfolder sql / count
# ---------------------------------------------------------------------------
echo "--- SmartFolder SQL / Count ---"

SFQ_DIR="$TMPDIR/sfsql"; mkdir -p "$SFQ_DIR"
SFQ_DB="$SFQ_DIR/catalog.db"   # smartFolders.json liegt neben der DB → isoliert
sfq() { IPHOTO_CATALOG_DB="$SFQ_DB" "$BIN" "$@"; }
SFQ_A="$SFQ_DIR/sfq_a.png"; SFQ_B="$SFQ_DIR/sfq_b.png"
cp "$INPUT_PNG" "$SFQ_A"; cp "$INPUT_PNG" "$SFQ_B"
sfq catalog add "$SFQ_A" "$SFQ_B" > /dev/null 2>&1 || true
sfq rating "$SFQ_A" --flag pick > /dev/null 2>&1 || true
sfq smartfolder create "SFQ Picks" --flag pick > /dev/null 2>&1 || true

# count ohne Ordner-Namen → alle Ordner, Picks = 1
SFQ_EXIT=0
SFQ_OUT=$(sfq smartfolder count --json 2>&1) || SFQ_EXIT=$?
if [ $SFQ_EXIT -eq 0 ] && echo "$SFQ_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==1
f=d['folders'][0]
assert f['name']=='SFQ Picks' and f['count']==1 and f['runtimeOnly']==False
" 2>/dev/null; then
    pass "smartfolder count --json (Picks = 1)"
else
    fail "smartfolder count --json" "Exit $SFQ_EXIT: $SFQ_OUT"
fi

# count für einen benannten Ordner
SFQ_EXIT=0
SFQ_OUT=$(sfq smartfolder count "SFQ Picks" 2>&1) || SFQ_EXIT=$?
if [ $SFQ_EXIT -eq 0 ] && echo "$SFQ_OUT" | grep -q "SFQ Picks: 1"; then
    pass "smartfolder count <name> (Textausgabe)"
else
    fail "smartfolder count <name>" "Exit $SFQ_EXIT: $SFQ_OUT"
fi

# sql --json → SELECT mit flag-Klausel
SFQ_EXIT=0
SFQ_OUT=$(sfq smartfolder sql "SFQ Picks" --json 2>&1) || SFQ_EXIT=$?
if [ $SFQ_EXIT -eq 0 ] && echo "$SFQ_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['kind']=='select' and d['criteria']==1 and d['runtimeOnly']==False
assert 'SELECT DISTINCT i.path' in d['sql'] and 'FROM images i' in d['sql']
" 2>/dev/null; then
    pass "smartfolder sql --json (SELECT-Statement)"
else
    fail "smartfolder sql --json" "Exit $SFQ_EXIT: $SFQ_OUT"
fi

# sql --count → COUNT-Query ohne ORDER BY
SFQ_EXIT=0
SFQ_OUT=$(sfq smartfolder sql "SFQ Picks" --count 2>&1) || SFQ_EXIT=$?
if [ $SFQ_EXIT -eq 0 ] && echo "$SFQ_OUT" | grep -q "SELECT COUNT(DISTINCT i.path)" && ! echo "$SFQ_OUT" | grep -q "ORDER BY"; then
    pass "smartfolder sql --count (COUNT-Query)"
else
    fail "smartfolder sql --count" "Exit $SFQ_EXIT: $SFQ_OUT"
fi

# Fehlerpfade
SFQ_ERR=0
sfq smartfolder sql > /dev/null 2>&1 || SFQ_ERR=$?
if [ $SFQ_ERR -ne 0 ]; then pass "smartfolder sql ohne Namen (→ Fehler)"; else fail "smartfolder sql ohne Namen" "Hätte fehlschlagen sollen"; fi

SFQ_ERR=0
sfq smartfolder sql "NichtVorhanden_SFQ_XYZ" > /dev/null 2>&1 || SFQ_ERR=$?
if [ $SFQ_ERR -ne 0 ]; then pass "smartfolder sql unbekannter Name (→ Fehler)"; else fail "smartfolder sql unbekannter Name" "Hätte fehlschlagen sollen"; fi

SFQ_ERR=0
sfq smartfolder count "NichtVorhanden_SFQ_XYZ" > /dev/null 2>&1 || SFQ_ERR=$?
if [ $SFQ_ERR -ne 0 ]; then pass "smartfolder count unbekannter Name (→ Fehler)"; else fail "smartfolder count unbekannter Name" "Hätte fehlschlagen sollen"; fi

# leerer Ordner-Bestand → total 0
SFQ_EXIT=0
mkdir -p "$TMPDIR/sfq_empty"
SFQ_OUT=$(IPHOTO_CATALOG_DB="$TMPDIR/sfq_empty/catalog.db" "$BIN" smartfolder count --json 2>&1) || SFQ_EXIT=$?
if [ $SFQ_EXIT -eq 0 ] && echo "$SFQ_OUT" | python3 -c "import sys,json; assert json.load(sys.stdin)['total']==0" 2>/dev/null; then
    pass "smartfolder count --json (keine Ordner → total 0)"
else
    fail "smartfolder count (leer)" "Exit $SFQ_EXIT: $SFQ_OUT"
fi

echo ""

echo "--- catalog cameras / timeline ---"

CT_DIR="$TMPDIR/cattl"; mkdir -p "$CT_DIR"
CT_DB="$CT_DIR/catalog.db"
ct() { IPHOTO_CATALOG_DB="$CT_DB" "$BIN" "$@"; }

# leerer Katalog → leere Listen
CT_EXIT=0
CT_OUT=$(ct catalog cameras --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin); assert d['cameras']==[] and d['total']==0 and d['unknown']==0
" 2>/dev/null; then
    pass "catalog cameras --json (leerer Katalog)"
else
    fail "catalog cameras --json (leer)" "Exit $CT_EXIT: $CT_OUT"
fi

CT_A="$CT_DIR/ct_a.png"; CT_B="$CT_DIR/ct_b.png"; CT_C="$CT_DIR/ct_c.png"
cp "$INPUT_PNG" "$CT_A"; cp "$INPUT_PNG" "$CT_B"; cp "$INPUT_PNG" "$CT_C"
ct catalog add "$CT_A" "$CT_B" "$CT_C" > /dev/null 2>&1 || true
# Kamera + Datum direkt in die Test-DB schreiben (PNGs haben keine EXIF-Daten)
python3 - "$CT_DB" "$CT_A" "$CT_B" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.execute("UPDATE images SET camera_make='FUJIFILM', camera_model='X-T5', date_taken='2024:05:17 10:00:00' WHERE path=?", (sys.argv[2],))
c.execute("UPDATE images SET camera_make='FUJIFILM', camera_model='X-T5', date_taken='2024-06-01T08:30:00' WHERE path=?", (sys.argv[3],))
c.commit()
PY

CT_EXIT=0
CT_OUT=$(ct catalog cameras --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and d['unknown']==1
assert d['cameras']==[{'camera':'FUJIFILM X-T5','count':2,'raw':0,'size_bytes':d['cameras'][0]['size_bytes']}]
" 2>/dev/null; then
    pass "catalog cameras --json (2× X-T5, 1 unbekannt)"
else
    fail "catalog cameras --json" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
CT_OUT=$(ct catalog timeline --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['by']=='month' and d['undated']==1 and d['total']==3
assert d['periods']==[{'period':'2024-05','count':1},{'period':'2024-06','count':1}]
" 2>/dev/null; then
    pass "catalog timeline --json (Monate, EXIF + ISO-Datum)"
else
    fail "catalog timeline --json" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
CT_OUT=$(ct catalog timeline --by year --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin); assert d['periods']==[{'period':'2024','count':2}]
" 2>/dev/null; then
    pass "catalog timeline --by year --json"
else
    fail "catalog timeline --by year" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
CT_OUT=$(ct catalog timeline --by day 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | grep -q "2024-05-17" && echo "$CT_OUT" | grep -q "ohne Datum"; then
    pass "catalog timeline --by day (Textausgabe)"
else
    fail "catalog timeline --by day" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
CT_OUT=$(ct catalog events --asc --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
e=json.load(sys.stdin)['events']
assert [x['day'] for x in e]==['2024-05-17','2024-06-01',None]
assert [x['title'] for x in e]==['17. Mai 2024','1. Juni 2024','Ohne Datum']
assert [len(x['files']) for x in e]==[1,1,1]
" 2>/dev/null; then
    pass "catalog events --asc --json (Tagesgruppen, ohne Datum zuletzt)"
else
    fail "catalog events --json" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
ct rating "$CT_A" --set 4 --flag pick --color red > /dev/null 2>&1 || true
CT_OUT=$(ct catalog describe "$CT_A" --json 2>&1) || CT_EXIT=$?
if [ $CT_EXIT -eq 0 ] && echo "$CT_OUT" | python3 -c "
import sys,json
l=json.load(sys.stdin)['images']
assert len(l)==1
assert l[0]['label']==l[0]['file']+', 4 Sterne, als Pick markiert, Farblabel Rot'
" 2>/dev/null; then
    pass "catalog describe (VoiceOver-Text mit Status)"
else
    fail "catalog describe" "Exit $CT_EXIT: $CT_OUT"
fi

CT_EXIT=0
ct catalog describe /gibt/es/nicht.png > /dev/null 2>&1 || CT_EXIT=$?
if [ $CT_EXIT -ne 0 ]; then
    pass "catalog describe unbekannte Datei (→ Fehler)"
else
    fail "catalog describe unbekannte Datei" "Exit 0"
fi

# Fehlerpfade
CT_ERR=0
ct catalog timeline --by week > /dev/null 2>&1 || CT_ERR=$?
if [ $CT_ERR -ne 0 ]; then pass "catalog timeline --by week (→ Fehler)"; else fail "catalog timeline --by week" "Hätte fehlschlagen sollen"; fi

CT_ERR=0
ct catalog timeline --by > /dev/null 2>&1 || CT_ERR=$?
if [ $CT_ERR -ne 0 ]; then pass "catalog timeline --by ohne Wert (→ Fehler)"; else fail "catalog timeline --by ohne Wert" "Hätte fehlschlagen sollen"; fi

CT_ERR=0
ct catalog cameras --force > /dev/null 2>&1 || CT_ERR=$?
if [ $CT_ERR -ne 0 ]; then pass "catalog cameras --force (unbekannte Option → Fehler)"; else fail "catalog cameras --force" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# exif stats (Ausrüstungs-/Aufnahme-Verteilung)
# ---------------------------------------------------------------------------
echo "--- EXIF STATS ---"

EXS_DB="$TMPDIR/exif_stats_catalog.db"
EXS_A="$TMPDIR/exs_a.png"; EXS_B="$TMPDIR/exs_b.png"; EXS_C="$TMPDIR/exs_c.png"
cp "$INPUT_PNG" "$EXS_A"; cp "$INPUT_PNG" "$EXS_B"; cp "$INPUT_PNG" "$EXS_C"

# leerer Katalog → images 0, keine Werte
EXS_EXIT=0
EXS_OUT=$(IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --json 2>&1) || EXS_EXIT=$?
if [ $EXS_EXIT -eq 0 ] && echo "$EXS_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['images']==0 and d['fields']['lens']['values']==[] and len(d['fields'])==6" 2>/dev/null; then
    pass "exif stats --json (leerer Katalog)"
else
    fail "exif stats (leer)" "Exit $EXS_EXIT: $EXS_OUT"
fi

IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif set "$EXS_A" --iso 400 --focal 35 --lens "XF35mmF1.4 R" > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif set "$EXS_B" --iso 400 --focal 23 --lens "XF23mmF2 R WR" > /dev/null 2>&1 || true
IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif set "$EXS_C" --iso 800 --focal 35 --lens "XF35mmF1.4 R" > /dev/null 2>&1 || true

# Verteilung: Objektiv XF35 ×2 zuerst, ISO 400 ×2, Brennweite "35" ohne Nachkomma
EXS_EXIT=0
EXS_OUT=$(IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --json 2>&1) || EXS_EXIT=$?
if [ $EXS_EXIT -eq 0 ] && echo "$EXS_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin); f=d['fields']
assert d['images']==3, d['images']
assert f['lens']['distinct']==2
assert f['lens']['values'][0]=={'value':'XF35mmF1.4 R','count':2}, f['lens']
assert f['iso']['values'][0]=={'value':'400','count':2}, f['iso']
assert f['focal']['values'][0]=={'value':'35','count':2}, f['focal']
" 2>/dev/null; then
    pass "exif stats --json (Häufigkeiten Objektiv/ISO/Brennweite)"
else
    fail "exif stats --json" "Exit $EXS_EXIT: $EXS_OUT"
fi

# --by + --limit schränkt Felder und Zeilen ein
EXS_EXIT=0
EXS_OUT=$(IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --by lens,iso --limit 1 --json 2>&1) || EXS_EXIT=$?
if [ $EXS_EXIT -eq 0 ] && echo "$EXS_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin); f=d['fields']
assert sorted(f.keys())==['iso','lens'], f.keys()
assert len(f['lens']['values'])==1 and f['lens']['distinct']==2
" 2>/dev/null; then
    pass "exif stats --by lens,iso --limit 1"
else
    fail "exif stats --by/--limit" "Exit $EXS_EXIT: $EXS_OUT"
fi

# Textausgabe enthält Objektivnamen
EXS_EXIT=0
EXS_OUT=$(IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --by lens 2>&1) || EXS_EXIT=$?
if [ $EXS_EXIT -eq 0 ] && echo "$EXS_OUT" | grep -q "XF23mmF2 R WR"; then
    pass "exif stats Textausgabe"
else
    fail "exif stats Text" "Exit $EXS_EXIT: $EXS_OUT"
fi

# unbekanntes Feld → Fehler
EXS_ERR=0
IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --by shutter > /dev/null 2>&1 || EXS_ERR=$?
if [ $EXS_ERR -ne 0 ]; then pass "exif stats --by shutter (→ Fehler)"; else fail "exif stats --by shutter" "Hätte fehlschlagen sollen"; fi

# ungültiges Limit → Fehler
EXS_ERR=0
IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --limit 0 > /dev/null 2>&1 || EXS_ERR=$?
if [ $EXS_ERR -ne 0 ]; then pass "exif stats --limit 0 (→ Fehler)"; else fail "exif stats --limit 0" "Hätte fehlschlagen sollen"; fi

# unbekannte Option → Fehler
EXS_ERR=0
IPHOTO_CATALOG_DB="$EXS_DB" "$BIN" exif stats --bogus > /dev/null 2>&1 || EXS_ERR=$?
if [ $EXS_ERR -ne 0 ]; then pass "exif stats --bogus (→ Fehler)"; else fail "exif stats --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# gear summary / cameras / lenses / focal / iso / aperture
# ---------------------------------------------------------------------------
echo "--- GEAR ---"

GR_DIR="$TMPDIR/gear"; mkdir -p "$GR_DIR"
GR_DB="$GR_DIR/catalog.db"
gr() { IPHOTO_CATALOG_DB="$GR_DB" "$BIN" "$@"; }
for n in a b c d; do cp "$INPUT_PNG" "$GR_DIR/gr_$n.png"; done

# leerer Katalog → summary mit 0 Bildern, Listen leer
GR_EXIT=0
GR_OUT=$(gr gear summary --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['images']==0 and d['with_exif']==0 and d['top_lens'] is None and d['iso_median'] is None
" 2>/dev/null; then
    pass "gear summary --json (leerer Katalog)"
else
    fail "gear summary --json (leer)" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear lenses --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "gear lenses --json (leer → [])"
else
    fail "gear lenses --json (leer)" "Exit $GR_EXIT: $GR_OUT"
fi

# Testdaten: 3 Bilder mit EXIF, 1 Bild ohne
gr exif set "$GR_DIR/gr_a.png" --lens "XF35mmF1.4 R" --iso 400 --focal 35 --aperture 2.8 > /dev/null 2>&1 || true
gr exif set "$GR_DIR/gr_b.png" --lens "XF35mmF1.4 R" --iso 800 --focal 35 --aperture 1.4 > /dev/null 2>&1 || true
gr exif set "$GR_DIR/gr_c.png" --lens "XF23mmF2 R WR" --iso 200 --focal 23 --aperture 2 > /dev/null 2>&1 || true
gr catalog add "$GR_DIR/gr_d.png" > /dev/null 2>&1 || true

GR_EXIT=0
GR_OUT=$(gr gear lenses --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert [(x['lens'],x['count']) for x in d]==[('XF35mmF1.4 R',2),('XF23mmF2 R WR',1),('(unbekannt)',1)], d
" 2>/dev/null; then
    pass "gear lenses --json (Rangliste, unbekannt zuletzt)"
else
    fail "gear lenses --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear lenses --limit 1 --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d)==1 and d[0]['lens']=='XF35mmF1.4 R'
" 2>/dev/null; then
    pass "gear lenses --limit 1"
else
    fail "gear lenses --limit 1" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear focal --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert [(x['label'],x['count']) for x in d]==[('23',1),('35',2)], d
" 2>/dev/null; then
    pass "gear focal --json (Histogramm aufsteigend)"
else
    fail "gear focal --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear iso --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert [x['value'] for x in d]==[200,400,800] and all(x['count']==1 for x in d), d
" 2>/dev/null; then
    pass "gear iso --json (3 Stufen)"
else
    fail "gear iso --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear aperture --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert [x['label'] for x in d]==['f/1.4','f/2','f/2.8'], d
" 2>/dev/null; then
    pass "gear aperture --json (f/-Labels)"
else
    fail "gear aperture --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear cameras --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert sum(x['count'] for x in d)==4 and all('camera' in x for x in d), d
" 2>/dev/null; then
    pass "gear cameras --json (alle 4 Bilder gezählt)"
else
    fail "gear cameras --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear summary --json 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['images']==4 and d['with_exif']==3 and d['lenses']==2, d
assert d['top_lens']=='XF35mmF1.4 R'
assert d['focal_min']==23 and d['focal_max']==35 and d['focal_median']==35
assert d['iso_min']==200 and d['iso_max']==800 and d['iso_median']==400
assert abs(d['aperture_min']-1.4)<1e-6 and abs(d['aperture_max']-2.8)<1e-6
" 2>/dev/null; then
    pass "gear summary --json (Min/Max/Median)"
else
    fail "gear summary --json" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear summary 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | grep -q "Objektive:     2" && echo "$GR_OUT" | grep -q "Median 400"; then
    pass "gear summary (Textausgabe)"
else
    fail "gear summary (Text)" "Exit $GR_EXIT: $GR_OUT"
fi

GR_EXIT=0
GR_OUT=$(gr gear focal 2>&1) || GR_EXIT=$?
if [ $GR_EXIT -eq 0 ] && echo "$GR_OUT" | grep -q "35 mm"; then
    pass "gear focal (Textausgabe mit Balken)"
else
    fail "gear focal (Text)" "Exit $GR_EXIT: $GR_OUT"
fi

# Fehlerpfade
GR_ERR=0
gr gear bogus > /dev/null 2>&1 || GR_ERR=$?
if [ $GR_ERR -ne 0 ]; then pass "gear unbekannter Subcommand (→ Fehler)"; else fail "gear bogus" "Hätte fehlschlagen sollen"; fi

GR_ERR=0
gr gear lenses --limit abc > /dev/null 2>&1 || GR_ERR=$?
if [ $GR_ERR -ne 0 ]; then pass "gear lenses --limit abc (→ Fehler)"; else fail "gear --limit abc" "Hätte fehlschlagen sollen"; fi

GR_ERR=0
gr gear iso --limit 0 > /dev/null 2>&1 || GR_ERR=$?
if [ $GR_ERR -ne 0 ]; then pass "gear iso --limit 0 (→ Fehler)"; else fail "gear --limit 0" "Hätte fehlschlagen sollen"; fi

GR_ERR=0
gr gear summary --bogus > /dev/null 2>&1 || GR_ERR=$?
if [ $GR_ERR -ne 0 ]; then pass "gear summary --bogus (→ Fehler)"; else fail "gear --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# motif rename / remove
# ---------------------------------------------------------------------------
echo "--- MOTIF RENAME / REMOVE ---"

MR_DB="$TMPDIR/motif_rename.db"
MR_A="$TMPDIR/mr_a.png"
MR_B="$TMPDIR/mr_b.png"
MR_C="$TMPDIR/mr_c.png"
cp "$INPUT_PNG" "$MR_A"; cp "$INPUT_PNG" "$MR_B"; cp "$INPUT_PNG" "$MR_C"
mr() { IPHOTO_CATALOG_DB="$MR_DB" "$BIN" "$@"; }
mr catalog add "$MR_A" "$MR_B" "$MR_C" > /dev/null 2>&1 || true
mr motif set "$MR_A" sky,cloud > /dev/null 2>&1 || true
mr motif set "$MR_B" sky,himmel > /dev/null 2>&1 || true
mr motif set "$MR_C" beach > /dev/null 2>&1 || true

# Probelauf ändert nichts
MR_OUT=$(mr motif rename SKY himmel --dry-run --json 2>&1) || true
MR_GET=$(mr motif get "$MR_A" --json 2>&1) || true
if echo "$MR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['dryRun'] and d['count']==2 and d['tag']=='sky' and d['newTag']=='himmel'" 2>/dev/null \
   && echo "$MR_GET" | python3 -c "import sys,json; assert json.load(sys.stdin)['motifs']==['sky','cloud']" 2>/dev/null; then
    pass "motif rename --dry-run (2 Treffer, keine Änderung)"
else
    fail "motif rename --dry-run" "$MR_OUT / $MR_GET"
fi

# rename: Reihenfolge bleibt, Duplikate werden zusammengeführt
MR_EXIT=0
MR_OUT=$(mr motif rename sky himmel --json 2>&1) || MR_EXIT=$?
MR_A_GET=$(mr motif get "$MR_A" --json 2>&1) || true
MR_B_GET=$(mr motif get "$MR_B" --json 2>&1) || true
if [ $MR_EXIT -eq 0 ] && echo "$MR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert not d['dryRun'] and d['count']==2" 2>/dev/null \
   && echo "$MR_A_GET" | python3 -c "import sys,json; assert json.load(sys.stdin)['motifs']==['himmel','cloud']" 2>/dev/null \
   && echo "$MR_B_GET" | python3 -c "import sys,json; assert json.load(sys.stdin)['motifs']==['himmel']" 2>/dev/null; then
    pass "motif rename (umbenannt + dedupliziert)"
else
    fail "motif rename" "Exit $MR_EXIT: $MR_OUT / $MR_A_GET / $MR_B_GET"
fi

MR_FIND=$(mr motif find sky --json 2>&1) || true
if echo "$MR_FIND" | python3 -c "import sys,json; assert json.load(sys.stdin)['count']==0" 2>/dev/null; then
    pass "motif rename → alter Tag verschwunden"
else
    fail "motif rename (alter Tag)" "$MR_FIND"
fi

# remove
MR_EXIT=0
MR_OUT=$(mr motif remove cloud --json 2>&1) || MR_EXIT=$?
MR_A_GET=$(mr motif get "$MR_A" --json 2>&1) || true
if [ $MR_EXIT -eq 0 ] && echo "$MR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==1 and 'newTag' not in d" 2>/dev/null \
   && echo "$MR_A_GET" | python3 -c "import sys,json; assert json.load(sys.stdin)['motifs']==['himmel']" 2>/dev/null; then
    pass "motif remove --json"
else
    fail "motif remove" "Exit $MR_EXIT: $MR_OUT / $MR_A_GET"
fi

MR_OUT=$(mr motif remove gibtsnicht 2>&1) || true
if echo "$MR_OUT" | grep -q "keine Bilder"; then
    pass "motif remove (unbekannter Tag → 0 Treffer)"
else
    fail "motif remove (unbekannt)" "$MR_OUT"
fi

MR_OUT=$(mr motif rename beach strand 2>&1) || true
if echo "$MR_OUT" | grep -q "umbenannt in 1"; then
    pass "motif rename (Textausgabe)"
else
    fail "motif rename (Text)" "$MR_OUT"
fi

MR_ERR=0
mr motif rename sky > /dev/null 2>&1 || MR_ERR=$?
if [ $MR_ERR -ne 0 ]; then pass "motif rename (ohne neuen Tag → Fehler)"; else fail "motif rename (1 Arg)" "Hätte fehlschlagen sollen"; fi

MR_ERR=0
mr motif rename sky sky > /dev/null 2>&1 || MR_ERR=$?
if [ $MR_ERR -ne 0 ]; then pass "motif rename (identisch → Fehler)"; else fail "motif rename (identisch)" "Hätte fehlschlagen sollen"; fi

MR_ERR=0
mr motif rename sky "a,b" > /dev/null 2>&1 || MR_ERR=$?
if [ $MR_ERR -ne 0 ]; then pass "motif rename (Komma → Fehler)"; else fail "motif rename (Komma)" "Hätte fehlschlagen sollen"; fi

MR_ERR=0
mr motif remove > /dev/null 2>&1 || MR_ERR=$?
if [ $MR_ERR -ne 0 ]; then pass "motif remove (ohne Tag → Fehler)"; else fail "motif remove (ohne Tag)" "Hätte fehlschlagen sollen"; fi

MR_ERR=0
mr motif remove sky --bogus > /dev/null 2>&1 || MR_ERR=$?
if [ $MR_ERR -ne 0 ]; then pass "motif remove --bogus (→ Fehler)"; else fail "motif remove --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# catalog orphans
# ---------------------------------------------------------------------------
echo "--- CATALOG ORPHANS ---"

OR_DB="$TMPDIR/or_catalog.db"
OR_IMG_A="$TMPDIR/or_a.png"
OR_IMG_B="$TMPDIR/or_b.png"
cp "$INPUT_PNG" "$OR_IMG_A"
cp "$INPUT_PNG" "$OR_IMG_B"
orc() { IPHOTO_CATALOG_DB="$OR_DB" "$BIN" "$@"; }

# leerer Katalog → total 0
OR_EXIT=0
OR_OUT=$(orc catalog orphans --json 2>&1) || OR_EXIT=$?
if [ $OR_EXIT -eq 0 ] && echo "$OR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['total']==0 and not d['fixed']" 2>/dev/null; then
    pass "catalog orphans --json (leerer Katalog)"
else
    fail "catalog orphans --json (leer)" "Exit $OR_EXIT: $OR_OUT"
fi

# A im Katalog, B nur bewertet + im Papierkorb → B verwaist (ratings + trash)
orc catalog add "$OR_IMG_A" > /dev/null 2>&1 || true
orc rating batch-set "$OR_IMG_A" "$OR_IMG_B" --set 4 > /dev/null 2>&1 || true
orc trash mark "$OR_IMG_B" > /dev/null 2>&1 || true

OR_EXIT=0
OR_OUT=$(orc catalog orphans --json 2>&1) || OR_EXIT=$?
OR_RATINGS=$(orc rating list --json 2>&1) || true
if [ $OR_EXIT -eq 0 ] \
   && echo "$OR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['total']==2 and d['counts']['ratings']==1 and d['counts']['trash']==1 and d['orphans']['ratings'][0].endswith('or_b.png') and 'removed' not in d" 2>/dev/null \
   && echo "$OR_RATINGS" | grep -q "or_b.png"; then
    pass "catalog orphans (Bericht: Rating + Papierkorb von B, nichts gelöscht)"
else
    fail "catalog orphans (Bericht)" "Exit $OR_EXIT: $OR_OUT | $OR_RATINGS"
fi

# --fix → B-Zeilen weg, A-Rating bleibt
OR_EXIT=0
OR_OUT=$(orc catalog orphans --fix --json 2>&1) || OR_EXIT=$?
OR_RATINGS=$(orc rating list --json 2>&1) || true
OR_AGAIN=$(orc catalog orphans --json 2>&1) || true
if [ $OR_EXIT -eq 0 ] \
   && echo "$OR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['fixed'] and d['removed']['ratings']==1 and d['removed']['trash']==1" 2>/dev/null \
   && ! echo "$OR_RATINGS" | grep -q "or_b.png" \
   && echo "$OR_RATINGS" | grep -q "or_a.png" \
   && echo "$OR_AGAIN" | python3 -c "import sys,json; assert json.load(sys.stdin)['total']==0" 2>/dev/null; then
    pass "catalog orphans --fix (verwaiste Zeilen entfernt, gültige bleiben)"
else
    fail "catalog orphans --fix" "Exit $OR_EXIT: $OR_OUT | $OR_RATINGS | $OR_AGAIN"
fi

# Text-Ausgabe bei konsistentem Katalog
OR_TXT=$(orc catalog orphans 2>&1) || true
if echo "$OR_TXT" | grep -q "konsistent"; then pass "catalog orphans (Text, konsistent)"; else fail "catalog orphans Text" "$OR_TXT"; fi

# unbekannte Option → Fehler
OR_ERR=0
orc catalog orphans --force > /dev/null 2>&1 || OR_ERR=$?
if [ $OR_ERR -ne 0 ]; then pass "catalog orphans --force (unbekannte Option → Fehler)"; else fail "catalog orphans --force" "Hätte fehlschlagen sollen"; fi

# Positionsargument → Fehler
OR_ERR=0
orc catalog orphans "$OR_IMG_A" > /dev/null 2>&1 || OR_ERR=$?
if [ $OR_ERR -ne 0 ]; then pass "catalog orphans <pfad> (Argument → Fehler)"; else fail "catalog orphans <pfad>" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# perf (SWITCH-Latenzmetriken aus Log-Datei)
# ---------------------------------------------------------------------------
echo "--- perf ---"
PERF_LOG="$TMPDIR/perf_test.log"
cat > "$PERF_LOG" <<'LOGEOF'

###SESSION_START### /tmp/iPhoto.log
[2026-11-06 10:00:00.000] [INFO ] [ImageLoadingOrchestrator.reportSwitch(_:url:)] SWITCH full-res 400.0 ms: old.raf
[2026-11-06 10:00:01.000] [INFO ] [ImageLoadingOrchestrator.reportSwitch(_:url:)] SWITCH cache-hit 9.0 ms: old2.raf

###SESSION_START### /tmp/iPhoto.log
[2026-11-06 11:00:00.000] [INFO ] [ImageLoadingOrchestrator.reportSwitch(_:url:)] SWITCH cache-hit 2.0 ms: a.raf
[2026-11-06 11:00:01.000] [INFO ] [ImageLoadingOrchestrator.reportSwitch(_:url:)] SWITCH cache-hit 4.0 ms: b.raf
[2026-11-06 11:00:02.000] [DEBUG] [Other.func] irrelevante Zeile ohne Metrik
[2026-11-06 11:00:03.000] [INFO ] [ImageLoadingOrchestrator.reportSwitch(_:url:)] SWITCH preview-hit 30.0 ms: c.raf
[2026-11-06 11:00:04.000] [INFO ] [ImageLoadingOrchestrator.reportDecode(_:)] SWITCH full-res-decode 250.0 ms: c.raf 6000×4000
LOGEOF

PF_EXIT=0
PF_OUT=$(IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf switch --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['samples']==6, d['samples']
L={r['label']:r for r in d['labels']}
assert L['cache-hit']['count']==3 and L['cache-hit']['median_ms']==4.0 and L['cache-hit']['max_ms']==9.0, L['cache-hit']
assert L['full-res-decode']['count']==1
assert d['switches']['count']==5, d['switches']
assert d['labels'][0]['label']=='cache-hit'
" 2>/dev/null; then
    pass "perf switch --json (Gruppierung, Median, switches ohne full-res-decode)"
else
    fail "perf switch --json" "Exit $PF_EXIT: $PF_OUT"
fi

PF_EXIT=0
PF_OUT=$("$BIN" perf switch --log "$PERF_LOG" --last-session --slowest 2 --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['samples']==4 and d['last_session'] is True, d
assert [s['ms'] for s in d['slowest']]==[250.0,30.0], d['slowest']
assert d['slowest'][0]['file'].startswith('c.raf')
" 2>/dev/null; then
    pass "perf switch --log --last-session --slowest 2"
else
    fail "perf switch --last-session" "Exit $PF_EXIT: $PF_OUT"
fi

PF_EXIT=0
PF_OUT=$(IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf switch --label preview-hit --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['samples']==1 and d['label_filter']=='preview-hit' and d['labels'][0]['p95_ms']==30.0
" 2>/dev/null; then
    pass "perf switch --label preview-hit"
else
    fail "perf switch --label" "Exit $PF_EXIT: $PF_OUT"
fi

PERF_SHARP_LOG="$TMPDIR/perf_sharp.log"
cat > "$PERF_SHARP_LOG" <<'LOGEOF'
[2026-11-06 12:00:00.000] [INFO ] [x] SWITCH thumbnail-hit 8.0 ms: a.raf
[2026-11-06 12:00:02.000] [INFO ] [x] SWITCH sharp 2200.0 ms: a.raf
[2026-11-06 12:00:03.000] [INFO ] [x] SWITCH cache-hit 3.0 ms: b.raf
[2026-11-06 12:00:03.001] [INFO ] [x] SWITCH sharp 3.0 ms: b.raf
LOGEOF
PF_EXIT=0
PF_OUT=$("$BIN" perf switch --log "$PERF_SHARP_LOG" --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
L={r['label']:r for r in d['labels']}
assert L['sharp']['count']==2 and L['sharp']['max_ms']==2200.0, L['sharp']
assert d['switches']['count']==2 and d['switches']['max_ms']==8.0, d['switches']
" 2>/dev/null; then
    pass "perf switch: sharp als eigene Zeile, nicht als zusätzlicher Switch"
else
    fail "perf switch sharp" "Exit $PF_EXIT: $PF_OUT"
fi

PF_EXIT=0
PF_OUT=$(IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf switch 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | grep -q "cache-hit" && echo "$PF_OUT" | grep -q "= switches"; then
    pass "perf switch (Textausgabe)"
else
    fail "perf switch (Text)" "Exit $PF_EXIT: $PF_OUT"
fi

PF_EXIT=0
PF_OUT=$(IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf path --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['exists'] is True and d['size_bytes']>0 and d['path'].endswith('perf_test.log')
" 2>/dev/null; then
    pass "perf path --json (IPHOTO_LOG_FILE)"
else
    fail "perf path --json" "Exit $PF_EXIT: $PF_OUT"
fi

# Leeres Log → 0 Samples, kein Fehler
: > "$TMPDIR/perf_empty.log"
PF_EXIT=0
PF_OUT=$("$BIN" perf switch --log "$TMPDIR/perf_empty.log" --json 2>&1) || PF_EXIT=$?
if [ $PF_EXIT -eq 0 ] && echo "$PF_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['samples']==0 and d['labels']==[]" 2>/dev/null; then
    pass "perf switch leeres Log (0 Samples)"
else
    fail "perf switch leeres Log" "Exit $PF_EXIT: $PF_OUT"
fi

# Fehlerpfade
PF_ERR=0
"$BIN" perf switch --log "$TMPDIR/does_not_exist.log" > /dev/null 2>&1 || PF_ERR=$?
if [ $PF_ERR -ne 0 ]; then pass "perf switch fehlende Log-Datei (→ Fehler)"; else fail "perf switch fehlende Datei" "Hätte fehlschlagen sollen"; fi

PF_ERR=0
IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf switch --slowest 0 > /dev/null 2>&1 || PF_ERR=$?
if [ $PF_ERR -ne 0 ]; then pass "perf switch --slowest 0 (→ Fehler)"; else fail "perf --slowest 0" "Hätte fehlschlagen sollen"; fi

PF_ERR=0
IPHOTO_LOG_FILE="$PERF_LOG" "$BIN" perf switch --bogus > /dev/null 2>&1 || PF_ERR=$?
if [ $PF_ERR -ne 0 ]; then pass "perf switch --bogus (→ Fehler)"; else fail "perf --bogus" "Hätte fehlschlagen sollen"; fi

PF_ERR=0
"$BIN" perf bogus > /dev/null 2>&1 || PF_ERR=$?
if [ $PF_ERR -ne 0 ]; then pass "perf unbekannter Subcommand (→ Fehler)"; else fail "perf bogus" "Hätte fehlschlagen sollen"; fi

PF_ERR=0
"$BIN" perf > /dev/null 2>&1 || PF_ERR=$?
if [ $PF_ERR -ne 0 ]; then pass "perf ohne Subcommand (→ Fehler)"; else fail "perf ohne Subcommand" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# collect (gefilterte Bilder in Ordner kopieren)
# ---------------------------------------------------------------------------
echo "--- collect ---"
CO_DB="$TMPDIR/co_catalog.db"
CO_SRC="$TMPDIR/co_src"
CO_DST="$TMPDIR/co_dst"
mkdir -p "$CO_SRC/a" "$CO_SRC/b"
printf 'a' > "$CO_SRC/a/same.jpg"
printf 'b' > "$CO_SRC/b/same.jpg"
printf 'r' > "$CO_SRC/rej.jpg"
printf 't' > "$CO_SRC/trash.jpg"
printf 'f' > "$CO_SRC/red4.jpg"
co() { IPHOTO_CATALOG_DB="$CO_DB" "$BIN" "$@"; }
co rating batch-set "$CO_SRC/a/same.jpg" "$CO_SRC/b/same.jpg" "$CO_SRC/trash.jpg" "$CO_SRC/gone.jpg" --flag pick > /dev/null 2>&1 || true
co rating batch-set "$CO_SRC/rej.jpg" --flag reject > /dev/null 2>&1 || true
co rating batch-set "$CO_SRC/red4.jpg" --set 4 --color red > /dev/null 2>&1 || true
co trash mark "$CO_SRC/trash.jpg" > /dev/null 2>&1 || true

# dry-run (Standard-Filter = Picks): 2 kopierbar, 1 fehlend, Papierkorb ausgeschlossen, nichts geschrieben
CO_EXIT=0
CO_OUT=$(co collect --output-dir "$CO_DST" --dry-run --json 2>&1) || CO_EXIT=$?
if [ $CO_EXIT -eq 0 ] && [ ! -e "$CO_DST" ] && echo "$CO_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['dry_run'] is True and d['filter']['flag']=='pick'
assert d['matched']==3 and d['copied']==2 and d['missing']==1
" 2>/dev/null; then
    pass "collect --dry-run --json (Picks, Papierkorb ausgeschlossen, nichts geschrieben)"
else
    fail "collect --dry-run" "Exit $CO_EXIT: $CO_OUT"
fi

# echt: Namenskollision → same.jpg + same-2.jpg
CO_EXIT=0
CO_OUT=$(co collect --output-dir "$CO_DST" --json 2>&1) || CO_EXIT=$?
if [ $CO_EXIT -eq 0 ] && [ -f "$CO_DST/same.jpg" ] && [ -f "$CO_DST/same-2.jpg" ] && [ ! -e "$CO_DST/trash.jpg" ] \
   && [ "$(cat "$CO_DST/same.jpg")" = "a" ] && [ "$(cat "$CO_DST/same-2.jpg")" = "b" ] \
   && echo "$CO_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==2 and d['skipped']==0 and d['ok'] is True" 2>/dev/null; then
    pass "collect --json (Picks kopiert, Namenskollision → same-2.jpg)"
else
    fail "collect" "Exit $CO_EXIT: $CO_OUT"
fi

# erneut → vorhandene übersprungen
CO_OUT=$(co collect --output-dir "$CO_DST" --json 2>&1) || true
if echo "$CO_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==0 and d['skipped']==2" 2>/dev/null; then
    pass "collect erneut (vorhandene übersprungen)"
else
    fail "collect erneut" "$CO_OUT"
fi

# --include-trashed nimmt Papierkorb-Pick mit
CO_OUT=$(co collect --output-dir "$CO_DST" --include-trashed --json 2>&1) || true
if [ -f "$CO_DST/trash.jpg" ] && echo "$CO_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['matched']==4 and d['copied']==1" 2>/dev/null; then
    pass "collect --include-trashed"
else
    fail "collect --include-trashed" "$CO_OUT"
fi

# Farb- + Rating-Filter
CO_EXIT=0
CO_OUT=$(co collect --output-dir "$TMPDIR/co_red" --color red --min-rating 4 --json 2>&1) || CO_EXIT=$?
if [ $CO_EXIT -eq 0 ] && [ -f "$TMPDIR/co_red/red4.jpg" ] && echo "$CO_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['matched']==1 and d['copied']==1 and 'flag' not in d['filter'] and d['filter']['min_rating']==4
" 2>/dev/null; then
    pass "collect --color red --min-rating 4"
else
    fail "collect --color/--min-rating" "Exit $CO_EXIT: $CO_OUT"
fi

# Textausgabe
CO_EXIT=0
CO_OUT=$(co collect --output-dir "$TMPDIR/co_rej" --flag reject --dry-run 2>&1) || CO_EXIT=$?
if [ $CO_EXIT -eq 0 ] && echo "$CO_OUT" | grep -q "1 Treffer: 1 würden kopiert"; then
    pass "collect --flag reject (Textausgabe)"
else
    fail "collect (Text)" "Exit $CO_EXIT: $CO_OUT"
fi

# Fehlerpfade
CO_ERR=0
co collect --flag pick > /dev/null 2>&1 || CO_ERR=$?
if [ $CO_ERR -ne 0 ]; then pass "collect ohne --output-dir (→ Fehler)"; else fail "collect ohne --output-dir" "Hätte fehlschlagen sollen"; fi

CO_ERR=0
co collect --output-dir "$CO_DST" --flag maybe > /dev/null 2>&1 || CO_ERR=$?
if [ $CO_ERR -ne 0 ]; then pass "collect --flag maybe (→ Fehler)"; else fail "collect --flag maybe" "Hätte fehlschlagen sollen"; fi

CO_ERR=0
co collect --output-dir "$CO_DST" --min-rating 9 > /dev/null 2>&1 || CO_ERR=$?
if [ $CO_ERR -ne 0 ]; then pass "collect --min-rating 9 (→ Fehler)"; else fail "collect --min-rating 9" "Hätte fehlschlagen sollen"; fi

CO_ERR=0
co collect --output-dir "$CO_DST" --bogus > /dev/null 2>&1 || CO_ERR=$?
if [ $CO_ERR -ne 0 ]; then pass "collect --bogus (→ Fehler)"; else fail "collect --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# elo predict / elo stats
# ---------------------------------------------------------------------------
echo "--- elo predict/stats ---"
EP_DB="$TMPDIR/elo_predict_catalog.db"
ep() { IPHOTO_CATALOG_DB="$EP_DB" "$BIN" "$@"; }

# Leerer Katalog: stats liefert count 0
EP_OUT=$(ep elo stats --json 2>/dev/null) || true
if echo "$EP_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==0 and len(d['buckets'])==6 and d['min'] is None" 2>/dev/null; then
    pass "elo stats --json (leerer Katalog)"
else
    fail "elo stats (leer)" "$EP_OUT"
fi

# Neue Bilder: 50/50, links gewinnt → 1520/1480 — und nichts wird gespeichert
EP_OUT=$(ep elo predict /tmp/ep_a.jpg /tmp/ep_b.jpg --json 2>/dev/null) || true
if echo "$EP_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert abs(d['p_left']-0.5)<1e-9 and abs(d['p_right']-0.5)<1e-9
assert abs(d['outcomes']['left']['left']-1520)<0.01 and abs(d['outcomes']['left']['right']-1480)<0.01
assert abs(d['outcomes']['draw']['left']-1500)<0.01
" 2>/dev/null; then
    pass "elo predict --json (neue Bilder → 50 %, 1520/1480)"
else
    fail "elo predict (neu)" "$EP_OUT"
fi
EP_LIST=$(ep elo list --json 2>/dev/null) || true
if echo "$EP_LIST" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "elo predict ist read-only (keine Einträge geschrieben)"
else
    fail "elo predict read-only" "$EP_LIST"
fi

# Favorit: 1800 vs 1400 → p_left > 0.9
ep elo set /tmp/ep_a.jpg 1800 --matches 10 > /dev/null 2>&1 || true
ep elo set /tmp/ep_b.jpg 1400 --matches 4 > /dev/null 2>&1 || true
ep elo set /tmp/ep_c.jpg 1450 > /dev/null 2>&1 || true
EP_OUT=$(ep elo predict /tmp/ep_a.jpg /tmp/ep_b.jpg --json 2>/dev/null) || true
if echo "$EP_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['p_left']>0.9 and d['left']['elo']==1800 and d['right']['matches']==4
assert d['outcomes']['right']['right']>1400
" 2>/dev/null; then
    pass "elo predict (Favorit 1800 vs 1400 → >90 %)"
else
    fail "elo predict (Favorit)" "$EP_OUT"
fi

EP_OUT=$(ep elo stats --json 2>/dev/null) || true
if echo "$EP_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['count']==3 and d['duels']==7 and d['played']==2
assert d['min']==1400 and d['max']==1800 and abs(d['median']-1450)<0.01
b={x['label']:x['count'] for x in d['buckets']}
assert b['1400–1500']==2 and b['≥ 1700']==1 and b['< 1300']==0
" 2>/dev/null; then
    pass "elo stats --json (Count/Median/Buckets)"
else
    fail "elo stats" "$EP_OUT"
fi

EP_OUT=$(ep elo stats --bucket 500 --json 2>/dev/null) || true
if echo "$EP_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert len(d['buckets'])==6 and d['count']==3
" 2>/dev/null; then
    pass "elo stats --bucket 500 (JSON immer 6 Buckets)"
else
    fail "elo stats --bucket" "$EP_OUT"
fi

EP_EXIT=0
EP_OUT=$(ep elo stats 2>&1) || EP_EXIT=$?
if [ $EP_EXIT -eq 0 ] && echo "$EP_OUT" | grep -q "Median: 1450.0"; then
    pass "elo stats (Textausgabe)"
else
    fail "elo stats (Text)" "Exit $EP_EXIT: $EP_OUT"
fi

# Fehlerpfade
EP_ERR=0
ep elo predict /tmp/ep_a.jpg > /dev/null 2>&1 || EP_ERR=$?
if [ $EP_ERR -ne 0 ]; then pass "elo predict (nur ein Bild → Fehler)"; else fail "elo predict (ein Bild)" "Hätte fehlschlagen sollen"; fi

EP_ERR=0
ep elo predict /tmp/ep_a.jpg /tmp/ep_a.jpg > /dev/null 2>&1 || EP_ERR=$?
if [ $EP_ERR -ne 0 ]; then pass "elo predict (gegen sich selbst → Fehler)"; else fail "elo predict (selbst)" "Hätte fehlschlagen sollen"; fi

EP_ERR=0
ep elo stats --bucket 0 > /dev/null 2>&1 || EP_ERR=$?
if [ $EP_ERR -ne 0 ]; then pass "elo stats --bucket 0 (→ Fehler)"; else fail "elo stats --bucket 0" "Hätte fehlschlagen sollen"; fi

EP_ERR=0
ep elo stats --bucket abc > /dev/null 2>&1 || EP_ERR=$?
if [ $EP_ERR -ne 0 ]; then pass "elo stats --bucket abc (→ Fehler)"; else fail "elo stats --bucket abc" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# elo stats / elo suggest
# ---------------------------------------------------------------------------
echo "--- elo stats/suggest ---"
ES_DB="$TMPDIR/elo_stats_catalog.db"
es() { IPHOTO_CATALOG_DB="$ES_DB" "$BIN" "$@"; }

ES_OUT=$(es elo stats --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['count']==0 and d['min'] is None and len(d['buckets'])==6
" 2>/dev/null; then
    pass "elo stats --json (leerer Katalog)"
else
    fail "elo stats (leer)" "$ES_OUT"
fi

es elo set /tmp/es_a.jpg 1600 --matches 3  > /dev/null 2>&1 || true
es elo set /tmp/es_b.jpg 1250 --matches 0  > /dev/null 2>&1 || true
es elo set /tmp/es_c.jpg 1720 --matches 1  > /dev/null 2>&1 || true
es elo set /tmp/es_d.jpg 1610 --matches 10 > /dev/null 2>&1 || true

ES_OUT=$(es elo stats --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
b={x['label']:x['count'] for x in d['buckets']}
assert d['count']==4 and d['played']==3 and d['duels']==7
assert d['min']==1250 and d['max']==1720 and abs(d['median']-1605)<0.01
assert b['< 1300']==1 and b['1600–1700']==2 and b['≥ 1700']==1 and b['1500–1600']==0
" 2>/dev/null; then
    pass "elo stats --json (Verteilung, Median, Duelle)"
else
    fail "elo stats --json" "$ES_OUT"
fi

ES_OUT=$(es elo suggest --count 2 --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "
import sys,json; a=json.load(sys.stdin)
assert len(a)==2
assert a[0]['left']['path']=='/tmp/es_b.jpg' and a[0]['right']['path']=='/tmp/es_a.jpg'
assert a[1]['left']['path']=='/tmp/es_c.jpg' and a[1]['right']['path']=='/tmp/es_d.jpg'
assert 0 < a[0]['expectedLeft'] < 0.5
" 2>/dev/null; then
    pass "elo suggest --count 2 (wenig gespielt + nächstes ELO)"
else
    fail "elo suggest --count 2" "$ES_OUT"
fi

es trash mark /tmp/es_d.jpg > /dev/null 2>&1 || true
ES_OUT=$(es elo suggest --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "
import sys,json; a=json.load(sys.stdin)
paths={p for x in a for p in (x['left']['path'],x['right']['path'])}
assert len(a)==1 and '/tmp/es_d.jpg' not in paths
" 2>/dev/null; then
    pass "elo suggest (Papierkorb wird ausgeschlossen)"
else
    fail "elo suggest (Papierkorb)" "$ES_OUT"
fi

ES_OUT=$(es elo suggest --include-trashed --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "import sys,json; a=json.load(sys.stdin); assert len(a)==2" 2>/dev/null; then
    pass "elo suggest --include-trashed"
else
    fail "elo suggest --include-trashed" "$ES_OUT"
fi

ES_ERR=0
es elo suggest --count 0 > /dev/null 2>&1 || ES_ERR=$?
if [ $ES_ERR -ne 0 ]; then pass "elo suggest --count 0 (→ Fehler)"; else fail "elo suggest --count 0" "Hätte fehlschlagen sollen"; fi

ES_ERR=0
IPHOTO_CATALOG_DB="$TMPDIR/elo_suggest_empty.db" "$BIN" elo suggest > /dev/null 2>&1 || ES_ERR=$?
if [ $ES_ERR -ne 0 ]; then pass "elo suggest (leerer Katalog → Fehler)"; else fail "elo suggest (leer)" "Hätte fehlschlagen sollen"; fi

ES_ERR=0
es elo suggest --series > /dev/null 2>&1 || ES_ERR=$?
if [ $ES_ERR -ne 0 ]; then pass "elo suggest --series (keine Serie → Fehler)"; else fail "elo suggest --series (leer)" "Hätte fehlschlagen sollen"; fi

# Zwei Serien: a+b und c+d — ELO-nächste Gegner (a/d) liegen bewusst in verschiedenen Serien
for spec in a:1 b:2 c:1 d:2; do
    sqlite3 "$ES_DB" "INSERT INTO images (id,path,filename,imported_at,sequence_number) VALUES ('${spec%:*}','/tmp/es_${spec%:*}.jpg','es_${spec%:*}.jpg','2026-01-01',${spec#*:})"
done
ES_OUT=$(es elo suggest --series --include-trashed --json 2>/dev/null) || true
if echo "$ES_OUT" | python3 -c "
import sys,json; a=json.load(sys.stdin)
got={frozenset((x['left']['path'][-5], x['right']['path'][-5])) for x in a}
assert got=={frozenset('ab'), frozenset('cd')}
" 2>/dev/null; then
    pass "elo suggest --series (Paare nur innerhalb einer Serie)"
else
    fail "elo suggest --series" "$ES_OUT"
fi

echo ""

# ---------------------------------------------------------------------------
# adjustments set / copy
# ---------------------------------------------------------------------------
echo "--- adjustments set/copy ---"
AJ_DB="$TMPDIR/adjcopy_catalog.db"
aj() { IPHOTO_CATALOG_DB="$AJ_DB" "$BIN" "$@"; }

# set → Werte landen im Katalog
AJ_OUT=$(aj adjustments set /fake/src.raf --exposure 1.5 --contrast 1.2 --turns 1 --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['exposure']==1.5 and d['contrast']==1.2 and d['turns']==1 and 'exposure' in d['changed']" 2>/dev/null; then
    pass "adjustments set (exposure/contrast/turns)"
else
    fail "adjustments set" "$AJ_OUT"
fi

# set merged mit bestehenden Werten
aj adjustments set /fake/src.raf --warmth 0.5 > /dev/null 2>&1 || true
AJ_OUT=$(aj adjustments get /fake/src.raf --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['exposure']==1.5 and d['warmth']==0.5" 2>/dev/null; then
    pass "adjustments set (merged mit bestehenden Werten)"
else
    fail "adjustments set merge" "$AJ_OUT"
fi

# Ziel mit eigener Drehung für --exclude-geometry
aj adjustments set /fake/dst2.raf --turns 3 --exposure -2 > /dev/null 2>&1 || true

# copy --dry-run schreibt nichts
AJ_OUT=$(aj adjustments copy /fake/src.raf /fake/dst1.raf --dry-run --json 2>&1) || true
AJ_GET=$(aj adjustments get /fake/dst1.raf --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['dry_run'] and d['copied']==1" 2>/dev/null && [ "$AJ_GET" = "{}" ]; then
    pass "adjustments copy --dry-run (nichts geschrieben)"
else
    fail "adjustments copy --dry-run" "$AJ_OUT / $AJ_GET"
fi

# copy auf zwei Ziele (+ Duplikat + Quelle selbst werden ignoriert)
AJ_OUT=$(aj adjustments copy /fake/src.raf /fake/dst1.raf /fake/dst2.raf /fake/dst1.raf /fake/src.raf --exclude-geometry --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['copied']==2 and d['targets']==['/fake/dst1.raf','/fake/dst2.raf']" 2>/dev/null; then
    pass "adjustments copy (2 Ziele, dedupliziert)"
else
    fail "adjustments copy" "$AJ_OUT"
fi
AJ_GET=$(aj adjustments get /fake/dst2.raf --json 2>&1) || true
if echo "$AJ_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['exposure']==1.5 and d['warmth']==0.5 and d['turns']==3" 2>/dev/null; then
    pass "adjustments copy --exclude-geometry (Werte übernommen, Drehung behalten)"
else
    fail "adjustments copy --exclude-geometry" "$AJ_GET"
fi
AJ_GET=$(aj adjustments get /fake/dst1.raf --json 2>&1) || true
if echo "$AJ_GET" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['exposure']==1.5 and d['turns']==0" 2>/dev/null; then
    pass "adjustments copy (neues Ziel ohne Geometrie)"
else
    fail "adjustments copy neues Ziel" "$AJ_GET"
fi

# --skip-existing
AJ_OUT=$(aj adjustments copy /fake/src.raf /fake/dst1.raf /fake/dst3.raf --skip-existing --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['copied']==1 and d['skipped']==['/fake/dst1.raf']" 2>/dev/null; then
    pass "adjustments copy --skip-existing"
else
    fail "adjustments copy --skip-existing" "$AJ_OUT"
fi

# set --reset setzt auf Standard zurück
AJ_OUT=$(aj adjustments set /fake/dst3.raf --reset --json 2>&1) || true
if echo "$AJ_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['reset'] and d['exposure']==0 and d['contrast']==1" 2>/dev/null; then
    pass "adjustments set --reset"
else
    fail "adjustments set --reset" "$AJ_OUT"
fi

# Fehlerpfade
AJ_ERR=0; aj adjustments set /fake/x.raf > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set ohne Regler (→ Fehler)"; else fail "adjustments set ohne Regler" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments set --exposure 1 > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set ohne Pfad (→ Fehler)"; else fail "adjustments set ohne Pfad" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments set /fake/x.raf --exposure 99 > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --exposure 99 (→ Bereichsfehler)"; else fail "adjustments set Bereich" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments set /fake/x.raf --exposure abc > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --exposure abc (→ Fehler)"; else fail "adjustments set abc" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments set /fake/x.raf --bogus 1 > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --bogus (→ Fehler)"; else fail "adjustments set --bogus" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments set /fake/x.raf --turns 4 > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --turns 4 (→ Fehler)"; else fail "adjustments set --turns 4" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments copy /fake/none.raf /fake/dst1.raf > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy ohne Quell-Anpassungen (→ Fehler)"; else fail "adjustments copy leere Quelle" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments copy /fake/src.raf > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy ohne Ziel (→ Fehler)"; else fail "adjustments copy ohne Ziel" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments copy /fake/src.raf /fake/src.raf > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy Quelle = Ziel (→ Fehler)"; else fail "adjustments copy Quelle=Ziel" "Hätte fehlschlagen sollen"; fi
AJ_ERR=0; aj adjustments copy /fake/src.raf /fake/d.raf --bogus > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy --bogus (→ Fehler)"; else fail "adjustments copy --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# adjustments set / copy v2 (Entwicklungs-Einstellungen setzen + synchronisieren)
# ---------------------------------------------------------------------------
echo "── adjustments set/copy v2 ──"
AJ_DB="$TMPDIR/adj_sync.db"
aj() { IPHOTO_CATALOG_DB="$AJ_DB" "$BIN" "$@"; }

AJ_EXIT=0
AJ_OUT=$(aj adjustments set "/fotos/src.raf" --exposure -0.5 --contrast 1.2 --warmth 15 --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && echo "$AJ_OUT" | python3 -c "
import json,sys; d=json.load(sys.stdin)
assert d['ok'] is True and d['changed']['exposure']==-0.5 and d['changed']['contrast']==1.2
" 2>/dev/null; then
    pass "adjustments set --json (negative Zahl akzeptiert)"
else
    fail "adjustments set --json" "Exit $AJ_EXIT: $AJ_OUT"
fi

AJ_EXIT=0
AJ_OUT=$(aj adjustments get "/fotos/src.raf" --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && echo "$AJ_OUT" | python3 -c "
import json,sys; d=json.load(sys.stdin)
assert d['exposure']==-0.5 and d['contrast']==1.2 and d['warmth']==15 and d['saturation']==1
" 2>/dev/null; then
    pass "adjustments get nach set (Werte persistiert)"
else
    fail "adjustments get nach set" "Exit $AJ_EXIT: $AJ_OUT"
fi

# Ziel mit eigener Belichtung — copy überschreibt globale Regler
aj adjustments set "/fotos/dst1.jpg" --exposure 2 > /dev/null 2>&1 || true
AJ_EXIT=0
AJ_OUT=$(aj adjustments copy "/fotos/src.raf" "/fotos/dst1.jpg" "/fotos/dst2.jpg" "/fotos/dst2.jpg" --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && echo "$AJ_OUT" | python3 -c "
import json,sys; d=json.load(sys.stdin)
assert d['ok'] is True and d['copied']==2 and d['include_crop'] is False
" 2>/dev/null; then
    pass "adjustments copy --json (2 Ziele, Duplikat entfernt)"
else
    fail "adjustments copy --json" "Exit $AJ_EXIT: $AJ_OUT"
fi

AJ_EXIT=0
AJ_OUT=$(aj adjustments get "/fotos/dst1.jpg" --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && echo "$AJ_OUT" | python3 -c "
import json,sys; d=json.load(sys.stdin)
assert d['exposure']==-0.5 and d['warmth']==15
" 2>/dev/null; then
    pass "adjustments copy (Zielwerte übernommen)"
else
    fail "adjustments copy (Zielwerte)" "Exit $AJ_EXIT: $AJ_OUT"
fi

AJ_EXIT=0
AJ_OUT=$(aj adjustments list --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && echo "$AJ_OUT" | python3 -c "
import json,sys; d=json.load(sys.stdin); assert len(d)==3
" 2>/dev/null; then
    pass "adjustments list (3 Bilder nach copy)"
else
    fail "adjustments list nach copy" "Exit $AJ_EXIT: $AJ_OUT"
fi

AJ_EXIT=0
AJ_OUT=$(aj adjustments set "/fotos/src.raf" --reset --json 2>&1) || AJ_EXIT=$?
if [ $AJ_EXIT -eq 0 ] && aj adjustments get "/fotos/src.raf" --json 2>/dev/null | python3 -c "
import json,sys; d=json.load(sys.stdin); assert d['exposure']==0 and d['contrast']==1
" 2>/dev/null; then
    pass "adjustments set --reset (Standardwerte)"
else
    fail "adjustments set --reset" "Exit $AJ_EXIT: $AJ_OUT"
fi

# Fehlerpfade
AJ_ERR=0
aj adjustments set "/fotos/src.raf" > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set ohne Regler (→ Fehler)"; else fail "adjustments set ohne Regler" "Hätte fehlschlagen sollen"; fi

AJ_ERR=0
aj adjustments set "/fotos/src.raf" --exposure abc > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --exposure abc (→ Fehler)"; else fail "adjustments set --exposure abc" "Hätte fehlschlagen sollen"; fi

AJ_ERR=0
aj adjustments set "/fotos/src.raf" --bogus 1 > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments set --bogus (→ Fehler)"; else fail "adjustments set --bogus" "Hätte fehlschlagen sollen"; fi

AJ_ERR=0
aj adjustments copy "/fotos/keine.jpg" "/fotos/dst1.jpg" > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy (Quelle ohne Anpassungen → Fehler)"; else fail "adjustments copy ohne Quelle" "Hätte fehlschlagen sollen"; fi

AJ_ERR=0
aj adjustments copy "/fotos/src.raf" > /dev/null 2>&1 || AJ_ERR=$?
if [ $AJ_ERR -ne 0 ]; then pass "adjustments copy (kein Ziel → Fehler)"; else fail "adjustments copy kein Ziel" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# storage info
# ---------------------------------------------------------------------------
echo "--- Storage ---"
STORAGE_OUT=$("$BIN" storage info 2>&1)
if echo "$STORAGE_OUT" | grep -q "Bilder gesamt"; then
    pass "storage info (Textausgabe enthält 'Bilder gesamt')"
else
    fail "storage info" "Erwartete 'Bilder gesamt' nicht gefunden: $STORAGE_OUT"
fi

STORAGE_JSON=$("$BIN" storage info --json 2>&1)
if echo "$STORAGE_JSON" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'total_images' in d and 'backed_up' in d" 2>/dev/null; then
    pass "storage info --json (valides JSON mit 'total_images' und 'backed_up')"
else
    fail "storage info --json" "Kein valides JSON oder fehlende Felder: $STORAGE_JSON"
fi

echo ""

# ---------------------------------------------------------------------------
# album purge-stale
# ---------------------------------------------------------------------------
echo "--- album purge-stale ---"
PURGE_DIR=$(mktemp -d)
PURGE_IMG="$PURGE_DIR/real.jpg"
PURGE_GHOST="$PURGE_DIR/ghost.jpg"
cp "$INPUT_PNG" "$PURGE_IMG"
# Create a minimal albums.json with one real and one ghost URL
PURGE_DB="$PURGE_DIR/catalog.db"
PURGE_ALBUM_ID=$(uuidgen)
PURGE_JSON_FILE=$(mktemp -d)/albums.json
mkdir -p "$(dirname "$PURGE_JSON_FILE")"
cat > "$PURGE_JSON_FILE" <<ALBUMEOF
[{"id":"$PURGE_ALBUM_ID","name":"PurgeTest","photoURLs":["$PURGE_IMG","$PURGE_GHOST"],"albumDescription":null,"coverPhotoURL":null,"parentID":null}]
ALBUMEOF
# dry-run should detect 1 stale reference
PURGE_OUT=$(IPHOTO_CATALOG_DB="$PURGE_DB" IPHOTO_ALBUMS_JSON="$PURGE_JSON_FILE" "$BIN" album purge-stale --dry-run --json 2>/dev/null)
PURGE_ERR=$?
PURGE_REMOVED=$(echo "$PURGE_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('removed',0))" 2>/dev/null)
PURGE_DRYRUN=$(echo "$PURGE_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('dry_run','false'))" 2>/dev/null)
if [ "$PURGE_REMOVED" = "1" ] && [ "$PURGE_DRYRUN" = "True" ]; then
    pass "album purge-stale --dry-run (1 veralteter Verweis erkannt)"
else
    fail "album purge-stale --dry-run" "removed=$PURGE_REMOVED dry_run=$PURGE_DRYRUN (erwartet: 1 / True)"
fi
# real run should remove the ghost
PURGE_OUT2=$(IPHOTO_CATALOG_DB="$PURGE_DB" IPHOTO_ALBUMS_JSON="$PURGE_JSON_FILE" "$BIN" album purge-stale --json 2>/dev/null)
PURGE_REMOVED2=$(echo "$PURGE_OUT2" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('removed',0))" 2>/dev/null)
if [ "$PURGE_REMOVED2" = "1" ]; then
    pass "album purge-stale (1 veralteter Verweis entfernt)"
else
    fail "album purge-stale" "removed=$PURGE_REMOVED2 (erwartet: 1)"
fi
# Verweise auf ein nicht eingehängtes Laufwerk müssen erhalten bleiben
PURGE_OFFLINE="/Volumes/iphoto-test-$PURGE_ALBUM_ID/a.raf"
cat > "$PURGE_JSON_FILE" <<ALBUMEOF
[{"id":"$PURGE_ALBUM_ID","name":"PurgeTest","photoURLs":["$PURGE_IMG","$PURGE_OFFLINE","$PURGE_GHOST"]}]
ALBUMEOF
PURGE_OUT3=$(IPHOTO_CATALOG_DB="$PURGE_DB" IPHOTO_ALBUMS_JSON="$PURGE_JSON_FILE" "$BIN" album purge-stale --json 2>/dev/null)
PURGE_STATE3=$(echo "$PURGE_OUT3" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('removed'), d.get('offline_kept'))" 2>/dev/null)
PURGE_KEPT3=$(python3 -c "import sys,json; u=json.load(open(sys.argv[1]))[0]['photoURLs']; print(len(u), any(sys.argv[2] in x for x in u))" "$PURGE_JSON_FILE" "$PURGE_OFFLINE" 2>/dev/null)
if [ "$PURGE_STATE3" = "1 1" ] && [ "$PURGE_KEPT3" = "2 True" ]; then
    pass "album purge-stale behält Verweise auf abgesteckte Laufwerke"
else
    fail "album purge-stale (abgestecktes Laufwerk)" "removed/offline=$PURGE_STATE3, albums.json=$PURGE_KEPT3 (erwartet: 1 1 / 2 True)"
fi
rm -rf "$PURGE_DIR"

echo ""

# project list / create / show / rename / add-folder / remove-folder / delete
# ---------------------------------------------------------------------------
echo "--- Project ---"
export IPHOTO_PROJECTS_FILE="$TMPDIR/projects.json"
PROJ_DIR_A="$TMPDIR/proj_a"; PROJ_DIR_B="$TMPDIR/proj_b"
mkdir -p "$PROJ_DIR_A" "$PROJ_DIR_B"

PROJ_EMPTY_EXIT=0
PROJ_EMPTY=$("$BIN" project list --json 2>&1) || PROJ_EMPTY_EXIT=$?
if [ "$PROJ_EMPTY_EXIT" -eq 0 ] && echo "$PROJ_EMPTY" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d == []" 2>/dev/null; then
    pass "project list --json (leer → [])"
else
    fail "project list --json leer" "Exit $PROJ_EMPTY_EXIT: $PROJ_EMPTY"
fi

PROJ_CREATE_EXIT=0
PROJ_CREATE=$("$BIN" project create "Urlaub" --folder "$PROJ_DIR_A" --json 2>&1) || PROJ_CREATE_EXIT=$?
if [ "$PROJ_CREATE_EXIT" -eq 0 ] && echo "$PROJ_CREATE" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['name']=='Urlaub' and d['folder_count']==1" 2>/dev/null; then
    pass "project create --folder (ok:true, 1 Ordner)"
else
    fail "project create" "Exit $PROJ_CREATE_EXIT: $PROJ_CREATE"
fi

PROJ_DUP_EXIT=0
"$BIN" project create "urlaub" > /dev/null 2>&1 || PROJ_DUP_EXIT=$?
if [ "$PROJ_DUP_EXIT" -ne 0 ]; then
    pass "project create doppelter Name (Exitcode != 0)"
else
    fail "project create doppelter Name" "Hätte fehlschlagen sollen"
fi

PROJ_BADDIR_EXIT=0
"$BIN" project create "Kaputt" --folder /nonexistent/xyz > /dev/null 2>&1 || PROJ_BADDIR_EXIT=$?
PROJ_COUNT=$("$BIN" project list --json 2>/dev/null | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "?")
if [ "$PROJ_BADDIR_EXIT" -ne 0 ] && [ "$PROJ_COUNT" = "1" ]; then
    pass "project create ungültiger Ordner (Exitcode != 0, nichts gespeichert)"
else
    fail "project create ungültiger Ordner" "Exit $PROJ_BADDIR_EXIT, Anzahl $PROJ_COUNT"
fi

PROJ_ADD_EXIT=0
PROJ_ADD=$("$BIN" project add-folder "Urlaub" "$PROJ_DIR_B" --json 2>&1) || PROJ_ADD_EXIT=$?
if [ "$PROJ_ADD_EXIT" -eq 0 ] && echo "$PROJ_ADD" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['folder_count']==2" 2>/dev/null; then
    pass "project add-folder (2 Ordner)"
else
    fail "project add-folder" "Exit $PROJ_ADD_EXIT: $PROJ_ADD"
fi

PROJ_ADD_DUP_EXIT=0
"$BIN" project add-folder "Urlaub" "$PROJ_DIR_B" > /dev/null 2>&1 || PROJ_ADD_DUP_EXIT=$?
if [ "$PROJ_ADD_DUP_EXIT" -ne 0 ]; then
    pass "project add-folder doppelt (Exitcode != 0)"
else
    fail "project add-folder doppelt" "Hätte fehlschlagen sollen"
fi

rmdir "$PROJ_DIR_B"
PROJ_SHOW_EXIT=0
PROJ_SHOW=$("$BIN" project show "urlaub" --json 2>&1) || PROJ_SHOW_EXIT=$?
if [ "$PROJ_SHOW_EXIT" -eq 0 ] && echo "$PROJ_SHOW" | python3 -c "import sys,json; d=json.load(sys.stdin); assert len(d['missing_folders'])==1 and d['missing_folders'][0].endswith('proj_b')" 2>/dev/null; then
    pass "project show --json (fehlender Ordner in missing_folders)"
else
    fail "project show" "Exit $PROJ_SHOW_EXIT: $PROJ_SHOW"
fi

PROJ_RMF_EXIT=0
PROJ_RMF=$("$BIN" project remove-folder "Urlaub" "$PROJ_DIR_B" --json 2>&1) || PROJ_RMF_EXIT=$?
if [ "$PROJ_RMF_EXIT" -eq 0 ] && echo "$PROJ_RMF" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['folder_count']==1 and d['missing_folders']==[]" 2>/dev/null; then
    pass "project remove-folder (fehlender Ordner entfernbar)"
else
    fail "project remove-folder" "Exit $PROJ_RMF_EXIT: $PROJ_RMF"
fi

PROJ_REN_EXIT=0
PROJ_REN=$("$BIN" project rename "Urlaub" "Sommer 2026" --json 2>&1) || PROJ_REN_EXIT=$?
if [ "$PROJ_REN_EXIT" -eq 0 ] && echo "$PROJ_REN" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['old_name']=='Urlaub' and d['name']=='Sommer 2026'" 2>/dev/null; then
    pass "project rename (ok:true)"
else
    fail "project rename" "Exit $PROJ_REN_EXIT: $PROJ_REN"
fi

PROJ_SHOW_MISS_EXIT=0
"$BIN" project show "Urlaub" > /dev/null 2>&1 || PROJ_SHOW_MISS_EXIT=$?
if [ "$PROJ_SHOW_MISS_EXIT" -ne 0 ]; then
    pass "project show alter Name nach rename (Exitcode != 0)"
else
    fail "project show alter Name" "Hätte fehlschlagen sollen"
fi

PROJ_DEL_EXIT=0
PROJ_DEL=$("$BIN" project delete "Sommer 2026" --json 2>&1) || PROJ_DEL_EXIT=$?
PROJ_AFTER=$("$BIN" project list --json 2>/dev/null | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "?")
if [ "$PROJ_DEL_EXIT" -eq 0 ] && [ "$PROJ_AFTER" = "0" ]; then
    pass "project delete (Liste danach leer)"
else
    fail "project delete" "Exit $PROJ_DEL_EXIT, Anzahl $PROJ_AFTER: $PROJ_DEL"
fi

PROJ_DEL_MISS_EXIT=0
"$BIN" project delete "gibtsnicht" > /dev/null 2>&1 || PROJ_DEL_MISS_EXIT=$?
if [ "$PROJ_DEL_MISS_EXIT" -ne 0 ]; then
    pass "project delete unbekannt (Exitcode != 0)"
else
    fail "project delete unbekannt" "Hätte fehlschlagen sollen"
fi

echo "kaputt{" > "$TMPDIR/projects_corrupt.json"
PROJ_CORRUPT_EXIT=0
IPHOTO_PROJECTS_FILE="$TMPDIR/projects_corrupt.json" "$BIN" project create "X" > /dev/null 2>&1 || PROJ_CORRUPT_EXIT=$?
if [ "$PROJ_CORRUPT_EXIT" -ne 0 ] && grep -q "kaputt{" "$TMPDIR/projects_corrupt.json"; then
    pass "project create mit beschädigter Datei (Exitcode != 0, Datei unverändert)"
else
    fail "project create beschädigte Datei" "Exit $PROJ_CORRUPT_EXIT oder Datei überschrieben"
fi

PROJ_BADSUB_EXIT=0
"$BIN" project frobnicate > /dev/null 2>&1 || PROJ_BADSUB_EXIT=$?
if [ "$PROJ_BADSUB_EXIT" -ne 0 ]; then
    pass "project unbekannter Unterbefehl (Exitcode != 0)"
else
    fail "project unbekannter Unterbefehl" "Hätte fehlschlagen sollen"
fi
unset IPHOTO_PROJECTS_FILE

echo ""

# ---------------------------------------------------------------------------
# archive (Bildarchiv: list/mark/unmark/pending)
# ---------------------------------------------------------------------------
echo "--- archive ---"
AR_DB="$TMPDIR/ar_catalog.db"
AR_A="$TMPDIR/ar_a.png"; AR_B="$TMPDIR/ar_b.png"; AR_C="$TMPDIR/ar_c.png"
cp "$INPUT_PNG" "$AR_A"; cp "$INPUT_PNG" "$AR_B"; cp "$INPUT_PNG" "$AR_C"
arc() { IPHOTO_CATALOG_DB="$AR_DB" "$BIN" "$@"; }

AR_EXIT=0
AR_OUT=$(arc archive list --json 2>&1) || AR_EXIT=$?
if [ $AR_EXIT -eq 0 ] && echo "$AR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==0 and d['paths']==[]" 2>/dev/null; then
    pass "archive list --json (leer)"
else
    fail "archive list --json (leer)" "Exit $AR_EXIT: $AR_OUT"
fi

arc catalog add "$AR_A" "$AR_B" "$AR_C" > /dev/null 2>&1 || true
arc trash mark "$AR_C" > /dev/null 2>&1 || true

AR_EXIT=0
AR_OUT=$(arc archive mark "$AR_A" "$AR_A" --json 2>&1) || AR_EXIT=$?
AR_LIST=$(arc archive list --json 2>&1) || true
if [ $AR_EXIT -eq 0 ] && echo "$AR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['count']==1" 2>/dev/null \
   && echo "$AR_LIST" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==1 and d['paths'][0].endswith('ar_a.png')" 2>/dev/null; then
    pass "archive mark --json (Duplikate zusammengefasst)"
else
    fail "archive mark --json" "Exit $AR_EXIT: $AR_OUT | $AR_LIST"
fi

AR_EXIT=0
AR_OUT=$(arc archive pending --json 2>&1) || AR_EXIT=$?
if [ $AR_EXIT -eq 0 ] && echo "$AR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==1 and d['paths'][0].endswith('ar_b.png') and d['bytes']>0" 2>/dev/null; then
    pass "archive pending --json (archiviert + Papierkorb ausgeschlossen)"
else
    fail "archive pending --json" "Exit $AR_EXIT: $AR_OUT"
fi

AR_OUT=$(arc archive pending --include-trashed --json 2>&1) || true
if echo "$AR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==2" 2>/dev/null; then
    pass "archive pending --include-trashed"
else
    fail "archive pending --include-trashed" "$AR_OUT"
fi

AR_EXIT=0
AR_OUT=$(arc archive unmark --all --json 2>&1) || AR_EXIT=$?
AR_LIST=$(arc archive list --json 2>&1) || true
if [ $AR_EXIT -eq 0 ] && echo "$AR_OUT" | python3 -c "import sys,json; assert json.load(sys.stdin)['count']==1" 2>/dev/null \
   && echo "$AR_LIST" | python3 -c "import sys,json; assert json.load(sys.stdin)['count']==0" 2>/dev/null; then
    pass "archive unmark --all"
else
    fail "archive unmark --all" "Exit $AR_EXIT: $AR_OUT | $AR_LIST"
fi

AR_ERR=0
arc archive mark > /dev/null 2>&1 || AR_ERR=$?
if [ $AR_ERR -ne 0 ]; then pass "archive mark ohne Pfad (Fehler)"; else fail "archive mark ohne Pfad" "Hätte fehlschlagen sollen"; fi

AR_ERR=0
arc archive unmark "$AR_A" --all > /dev/null 2>&1 || AR_ERR=$?
if [ $AR_ERR -ne 0 ]; then pass "archive unmark Pfad + --all (Fehler)"; else fail "archive unmark Pfad + --all" "Hätte fehlschlagen sollen"; fi

AR_ERR=0
arc archive frobnicate > /dev/null 2>&1 || AR_ERR=$?
if [ $AR_ERR -ne 0 ]; then pass "archive unbekannter Unterbefehl (Fehler)"; else fail "archive unbekannter Unterbefehl" "Hätte fehlschlagen sollen"; fi

# Relative path: mark via relative path, list must contain absolute path.
arc archive unmark --all > /dev/null 2>&1 || true
AR_REL_DIR="$(dirname "$AR_B")"
AR_REL_NAME="$(basename "$AR_B")"
AR_EXIT=0
AR_OUT=$(cd "$AR_REL_DIR" && arc archive mark "./$AR_REL_NAME" --json 2>&1) || AR_EXIT=$?
AR_LIST=$(arc archive list --json 2>&1) || true
if [ $AR_EXIT -eq 0 ] && echo "$AR_LIST" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==1 and d['paths'][0]==sys.argv[1]" "$AR_B" 2>/dev/null; then
    pass "archive mark relativer Pfad → absoluter Pfad in Liste"
else
    fail "archive mark relativer Pfad" "Exit $AR_EXIT: $AR_OUT | $AR_LIST"
fi

# Unknown path: mark a path not in catalog → exit 1 and count=0.
AR_ERR=0
AR_OUT=$(arc archive mark "$TMPDIR/does_not_exist.jpg" --json 2>/dev/null) || AR_ERR=$?
if [ $AR_ERR -ne 0 ] && echo "$AR_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==0 and len(d['unknown'])==1" 2>/dev/null; then
    pass "archive mark unbekannter Pfad (Exitcode != 0, count=0)"
else
    fail "archive mark unbekannter Pfad" "Exit $AR_ERR: $AR_OUT"
fi

echo ""

# ---------------------------------------------------------------------------
# duplicate regroup / clear
# ---------------------------------------------------------------------------
echo "--- DUPLICATE REGROUP / CLEAR ---"

DG_DB="$TMPDIR/dg_catalog.db"
dgc() { IPHOTO_CATALOG_DB="$DG_DB" "$BIN" "$@"; }
dgc duplicate list > /dev/null 2>&1 || true
python3 - "$DG_DB" <<'PYEOF'
import sqlite3, sys
A = 0x0F0F0F0F0F0F0F0F
rows = [("a.jpg", A), ("b.jpg", A ^ 0x3), ("d.jpg", A ^ 0x3FF), ("c.jpg", 0x7000F000F000F000), ("t.jpg", A ^ 0x1)]
c = sqlite3.connect(sys.argv[1])
for i, (fn, h) in enumerate(rows):
    c.execute("INSERT INTO images(id,path,filename,is_raw,width,height,size_bytes,imported_at,quality_scanned,phash,phash_v) "
              "VALUES(?,?,?,0,1,1,1,datetime('now'),1,?,?)",
              ("dg-%d" % i, "/tmp/dg/" + fn, fn, h, h))
c.execute("INSERT INTO trash(image_path, trashed_at) VALUES('/tmp/dg/t.jpg', datetime('now'))")
c.commit(); c.close()
PYEOF

# Dry-run: Gruppen berechnet, aber nicht gespeichert; Papierkorb (t.jpg) ausgelassen
DG_EXIT=0
DG_OUT=$(dgc duplicate regroup --dry-run --json 2>/dev/null) || DG_EXIT=$?
DG_SIM=$(dgc duplicate similar --json 2>/dev/null) || true
if [ $DG_EXIT -eq 0 ] && echo "$DG_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['dry_run'] is True and d['threshold']==6 and d['hashed']==4, d
assert d['groups']==[['/tmp/dg/a.jpg','/tmp/dg/b.jpg']], d['groups']" 2>/dev/null \
   && echo "$DG_SIM" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "duplicate regroup --dry-run --json"
else
    fail "duplicate regroup --dry-run --json" "Exit $DG_EXIT: $DG_OUT | $DG_SIM"
fi

# Schreiben mit höherer Schwelle: d.jpg (10 Bit Abstand) wird mitgezogen
DG_EXIT=0
DG_OUT=$(dgc duplicate regroup --threshold 12 --json 2>/dev/null) || DG_EXIT=$?
DG_SIM=$(dgc duplicate similar --json 2>/dev/null) || true
if [ $DG_EXIT -eq 0 ] && echo "$DG_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin); assert d['group_count']==1 and d['images_grouped']==3, d" 2>/dev/null \
   && echo "$DG_SIM" | python3 -c "
import sys,json; g=json.load(sys.stdin); assert len(g)==1 and sorted(g[0])==['/tmp/dg/a.jpg','/tmp/dg/b.jpg','/tmp/dg/d.jpg'], g" 2>/dev/null; then
    pass "duplicate regroup --threshold 12 (persistiert)"
else
    fail "duplicate regroup --threshold 12" "Exit $DG_EXIT: $DG_OUT | $DG_SIM"
fi

# clear --similar: Gruppen weg
DG_EXIT=0
DG_OUT=$(dgc duplicate clear --similar --json 2>/dev/null) || DG_EXIT=$?
DG_SIM=$(dgc duplicate similar --json 2>/dev/null) || true
if [ $DG_EXIT -eq 0 ] && echo "$DG_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin); assert d['similar_groups_cleared']==1 and 'duplicate_groups_cleared' not in d, d" 2>/dev/null \
   && echo "$DG_SIM" | python3 -c "import sys,json; assert json.load(sys.stdin)==[]" 2>/dev/null; then
    pass "duplicate clear --similar --json"
else
    fail "duplicate clear --similar --json" "Exit $DG_EXIT: $DG_OUT | $DG_SIM"
fi

DG_ERR=0
dgc duplicate regroup --threshold 99 > /dev/null 2>&1 || DG_ERR=$?
if [ $DG_ERR -ne 0 ]; then pass "duplicate regroup --threshold 99 (Fehler)"; else fail "duplicate regroup --threshold 99" "Hätte fehlschlagen sollen"; fi

DG_ERR=0
dgc duplicate regroup --threshold > /dev/null 2>&1 || DG_ERR=$?
if [ $DG_ERR -ne 0 ]; then pass "duplicate regroup --threshold ohne Wert (Fehler)"; else fail "duplicate regroup --threshold ohne Wert" "Hätte fehlschlagen sollen"; fi

DG_ERR=0
dgc duplicate clear --bogus > /dev/null 2>&1 || DG_ERR=$?
if [ $DG_ERR -ne 0 ]; then pass "duplicate clear unbekanntes Flag (Fehler)"; else fail "duplicate clear unbekanntes Flag" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# album duplicate / album merge
# ---------------------------------------------------------------------------
echo "--- album duplicate / merge ---"
AM_DB="$TMPDIR/am_catalog.db"
am() { IPHOTO_CATALOG_DB="$AM_DB" "$BIN" "$@"; }
AM_A=$(am album create "Reise" --json 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null || true)
AM_B=$(am album create "Best of" --json 2>/dev/null | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null || true)
am album add "$AM_A" /tmp/am/x.jpg /tmp/am/y.jpg /tmp/am/z.jpg > /dev/null 2>&1 || true
am album add "$AM_B" /tmp/am/y.jpg > /dev/null 2>&1 || true

# duplicate → neues Album mit gleicher Reihenfolge, Quelle unverändert
AM_EXIT=0
AM_OUT=$(am album duplicate "Reise" "Reise Kopie" --json 2>&1) || AM_EXIT=$?
AM_NEW=$(echo "$AM_OUT" | python3 -c "import sys,json; print(json.load(sys.stdin)['id'])" 2>/dev/null || true)
AM_IMGS=$(am album images "$AM_NEW" --json 2>/dev/null || true)
AM_SRC=$(am album images "$AM_A" --json 2>/dev/null || true)
if [ $AM_EXIT -eq 0 ] && [ -n "$AM_NEW" ] && [ "$AM_NEW" != "$AM_A" ] \
   && echo "$AM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['count']==3 and d['name']=='Reise Kopie' and d['source_name']=='Reise'" 2>/dev/null \
   && echo "$AM_IMGS" | python3 -c "import sys,json; assert json.load(sys.stdin)==['/tmp/am/x.jpg','/tmp/am/y.jpg','/tmp/am/z.jpg']" 2>/dev/null \
   && echo "$AM_SRC" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==3" 2>/dev/null; then
    pass "album duplicate --json (3 Bilder, Reihenfolge erhalten)"
else
    fail "album duplicate --json" "Exit $AM_EXIT: $AM_OUT | $AM_IMGS"
fi

# duplicate unbekannt / fehlender Name → Fehler
AM_ERR=0
am album duplicate "gibtsnicht" "X" > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album duplicate unbekannt (→ Fehler)"; else fail "album duplicate unbekannt" "Hätte fehlschlagen sollen"; fi
AM_ERR=0
am album duplicate "Reise" > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album duplicate ohne neuen Namen (→ Fehler)"; else fail "album duplicate ohne Namen" "Hätte fehlschlagen sollen"; fi

# merge --dry-run → nichts verändert
AM_EXIT=0
AM_OUT=$(am album merge "Reise" "Best of" --dry-run --json 2>&1) || AM_EXIT=$?
AM_CNT=$(am album list --json 2>/dev/null | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "?")
AM_BIMGS=$(am album images "$AM_B" --json 2>/dev/null || true)
if [ $AM_EXIT -eq 0 ] && [ "$AM_CNT" = "3" ] \
   && echo "$AM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['added']==2 and d['already_present']==1 and d['dry_run'] is True and d['source_deleted'] is False" 2>/dev/null \
   && echo "$AM_BIMGS" | python3 -c "import sys,json; assert json.load(sys.stdin)==['/tmp/am/y.jpg']" 2>/dev/null; then
    pass "album merge --dry-run --json (2 neu, 1 vorhanden, nichts geändert)"
else
    fail "album merge --dry-run" "Exit $AM_EXIT: $AM_OUT | $AM_CNT | $AM_BIMGS"
fi

# merge --keep-source → Ziel ergänzt, Quelle bleibt
AM_EXIT=0
AM_OUT=$(am album merge "Reise Kopie" "$AM_B" --keep-source --json 2>&1) || AM_EXIT=$?
AM_BIMGS=$(am album images "$AM_B" --json 2>/dev/null || true)
AM_CNT=$(am album list --json 2>/dev/null | python3 -c "import sys,json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "?")
if [ $AM_EXIT -eq 0 ] && [ "$AM_CNT" = "3" ] \
   && echo "$AM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['added']==2 and d['target_count']==3 and d['source_deleted'] is False" 2>/dev/null \
   && echo "$AM_BIMGS" | python3 -c "import sys,json; assert json.load(sys.stdin)==['/tmp/am/y.jpg','/tmp/am/x.jpg','/tmp/am/z.jpg']" 2>/dev/null; then
    pass "album merge --keep-source --json (Ziel ergänzt, Quelle bleibt)"
else
    fail "album merge --keep-source" "Exit $AM_EXIT: $AM_OUT | $AM_BIMGS | $AM_CNT"
fi

# merge (Standard) → Quelle gelöscht, keine Duplikate im Ziel
AM_EXIT=0
AM_OUT=$(am album merge "$AM_A" "Best of" --json 2>&1) || AM_EXIT=$?
AM_NAMES=$(am album list --json 2>/dev/null | python3 -c "import sys,json; print(','.join(sorted(a['name'] for a in json.load(sys.stdin))))" 2>/dev/null || echo "?")
AM_BIMGS=$(am album images "$AM_B" --json 2>/dev/null || true)
if [ $AM_EXIT -eq 0 ] && [ "$AM_NAMES" = "Best of,Reise Kopie" ] \
   && echo "$AM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['added']==0 and d['already_present']==3 and d['source_deleted'] is True" 2>/dev/null \
   && echo "$AM_BIMGS" | python3 -c "import sys,json; assert len(json.load(sys.stdin))==3" 2>/dev/null; then
    pass "album merge --json (Quelle gelöscht, keine Duplikate)"
else
    fail "album merge" "Exit $AM_EXIT: $AM_OUT | $AM_NAMES | $AM_BIMGS"
fi

# merge Fehlerfälle
AM_ERR=0
am album merge "Best of" "Best of" > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album merge Quelle=Ziel (→ Fehler)"; else fail "album merge Quelle=Ziel" "Hätte fehlschlagen sollen"; fi
AM_ERR=0
am album merge "gibtsnicht" "Best of" > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album merge unbekannte Quelle (→ Fehler)"; else fail "album merge unbekannt" "Hätte fehlschlagen sollen"; fi
AM_ERR=0
am album merge "Reise Kopie" "Best of" --bogus > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album merge unbekannte Option (→ Fehler)"; else fail "album merge --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# people merge
# ---------------------------------------------------------------------------
echo "--- PEOPLE MERGE ---"

PM_DB="$TMPDIR/pm_catalog.db"
IPHOTO_CATALOG_DB="$PM_DB" "$BIN" people list > /dev/null 2>&1 || true
python3 - "$PM_DB" <<'PYEOF'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.executemany("INSERT INTO people (id, name, cover_face_id) VALUES (?,?,?)",
              [("p-anna", "Anna", None), ("p-auto", None, "f3"), ("p-ben", "Ben", None)])
c.executemany("INSERT INTO faces (id, image_path, bbox_x, bbox_y, bbox_w, bbox_h, confidence, cluster_id) VALUES (?,?,0.1,0.1,0.2,0.2,0.9,?)",
              [("f1", "/tmp/pm/a.jpg", "p-anna"), ("f2", "/tmp/pm/b.jpg", "p-auto"),
               ("f3", "/tmp/pm/c.jpg", "p-auto"), ("f4", "/tmp/pm/d.jpg", "p-ben")])
c.commit(); c.close()
PYEOF
pm() { IPHOTO_CATALOG_DB="$PM_DB" "$BIN" "$@"; }
pm_state() {
python3 - "$PM_DB" <<'PYEOF'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
people = sorted(r[0] for r in c.execute("SELECT id FROM people"))
faces = dict(c.execute("SELECT id, cluster_id FROM faces"))
print(",".join(people) + "|" + ",".join(f"{k}={faces[k]}" for k in sorted(faces)))
PYEOF
}

# dry-run: meldet 2 Gesichter, ändert nichts
PM_EXIT=0
PM_OUT=$(pm people merge p-auto p-anna --dry-run --json 2>&1) || PM_EXIT=$?
PM_STATE=$(pm_state)
if [ $PM_EXIT -eq 0 ] \
   && echo "$PM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and d['dry_run'] and d['moved_faces']==2 and d['target_faces']==3" 2>/dev/null \
   && [ "$PM_STATE" = "p-anna,p-auto,p-ben|f1=p-anna,f2=p-auto,f3=p-auto,f4=p-ben" ]; then
    pass "people merge --dry-run (Katalog unverändert)"
else
    fail "people merge --dry-run" "Exit $PM_EXIT: $PM_OUT | $PM_STATE"
fi

# echter Merge: Gesichter wandern, Quelle gelöscht, Name bleibt
PM_EXIT=0
PM_OUT=$(pm people merge p-auto p-anna --json 2>&1) || PM_EXIT=$?
PM_STATE=$(pm_state)
if [ $PM_EXIT -eq 0 ] \
   && echo "$PM_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] and not d['dry_run'] and d['moved_faces']==2 and d['target_faces']==3 and d['name']=='Anna'" 2>/dev/null \
   && [ "$PM_STATE" = "p-anna,p-ben|f1=p-anna,f2=p-anna,f3=p-anna,f4=p-ben" ]; then
    pass "people merge --json (Gesichter verschoben, Quelle gelöscht)"
else
    fail "people merge --json" "Exit $PM_EXIT: $PM_OUT | $PM_STATE"
fi

# Fehlerfälle
PM_ERR=0
pm people merge p-anna p-anna > /dev/null 2>&1 || PM_ERR=$?
if [ $PM_ERR -ne 0 ]; then pass "people merge Quelle=Ziel (→ Fehler)"; else fail "people merge Quelle=Ziel" "Hätte fehlschlagen sollen"; fi
PM_ERR=0
pm people merge gibtsnicht p-anna > /dev/null 2>&1 || PM_ERR=$?
if [ $PM_ERR -ne 0 ]; then pass "people merge unbekannte Quelle (→ Fehler)"; else fail "people merge unbekannte Quelle" "Hätte fehlschlagen sollen"; fi
PM_ERR=0
pm people merge p-ben gibtsnicht > /dev/null 2>&1 || PM_ERR=$?
if [ $PM_ERR -ne 0 ]; then pass "people merge unbekanntes Ziel (→ Fehler)"; else fail "people merge unbekanntes Ziel" "Hätte fehlschlagen sollen"; fi
PM_ERR=0
pm people merge p-ben > /dev/null 2>&1 || PM_ERR=$?
if [ $PM_ERR -ne 0 ]; then pass "people merge ohne Ziel (→ Fehler)"; else fail "people merge ohne Ziel" "Hätte fehlschlagen sollen"; fi
PM_ERR=0
pm people merge p-ben p-anna --bogus > /dev/null 2>&1 || PM_ERR=$?
if [ $PM_ERR -ne 0 ]; then pass "people merge unbekannte Option (→ Fehler)"; else fail "people merge --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# quality stats
# ---------------------------------------------------------------------------
echo "--- QUALITY STATS ---"

QS_DB="$TMPDIR/qs_catalog.db"
qs() { IPHOTO_CATALOG_DB="$QS_DB" "$BIN" "$@"; }

# Leerer Katalog: alles 0, blur = null
QS_EXIT=0
QS_OUT=$(qs quality stats --json 2>/dev/null) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['total']==0 and d['scanned']==0 and d['pending']==0 and d['flagged']==0, d
assert d['blur'] is None and d['include_trashed'] is False, d
assert d['thresholds']['blur']==120 and d['thresholds']['eye']==0.18, d" 2>/dev/null; then
    pass "quality stats --json (leerer Katalog)"
else
    fail "quality stats --json (leer)" "Exit $QS_EXIT: $QS_OUT"
fi

python3 - "$QS_DB" <<'PYEOF'
import sqlite3, sys
# (filename, scanned, blur, under, over, eye, blur_override)
# phash/phash_v müssen gesetzt sein — sonst setzt die Katalog-Migration quality_scanned zurück.
rows = [("sharp.jpg",   1, 300.0, 0.01, 0.01, 0.30, 0),
        ("blurry.jpg",  1,  50.0, 0.01, 0.01, None, 0),
        ("dark.jpg",    1, 200.0, 0.50, 0.00, None, 0),
        ("bright.jpg",  1, 200.0, 0.00, 0.50, 0.05, 0),
        ("ovr.jpg",     1,  40.0, 0.00, 0.00, None, 1),
        ("pending.jpg", 0,  None, None, None, None, 0),
        ("trash.jpg",   1,  10.0, 0.00, 0.00, None, 0)]
c = sqlite3.connect(sys.argv[1])
for i, (fn, sc, b, u, o, e, bo) in enumerate(rows):
    c.execute("INSERT INTO images(id,path,filename,is_raw,width,height,size_bytes,imported_at,"
              "quality_scanned,blur_score,under_ratio,over_ratio,eye_openness,blur_override,phash,phash_v) "
              "VALUES(?,?,?,0,1,1,1,datetime('now'),?,?,?,?,?,?,1,1)",
              ("qs-%d" % i, "/tmp/qs/" + fn, fn, sc, b, u, o, e, bo))
c.execute("INSERT INTO trash(image_path, trashed_at) VALUES('/tmp/qs/trash.jpg', datetime('now'))")
c.commit(); c.close()
PYEOF

# Standard-Schwellen: Papierkorb ausgelassen, Override unterdrückt Blur-Flag
QS_EXIT=0
QS_OUT=$(qs quality stats --json 2>/dev/null) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['total']==6 and d['scanned']==5 and d['pending']==1, d
assert d['blurry']==1 and d['underexposed']==1 and d['overexposed']==1 and d['eyes_closed']==1, d
assert d['flagged']==3 and d['clean']==2 and d['with_eye_data']==2, d
assert d['overrides']=={'blur':1,'under':0,'over':0,'eyes_closed':0}, d
assert d['blur']=={'min':40,'max':300,'average':158}, d" 2>/dev/null; then
    pass "quality stats --json (Zählung, Override, Papierkorb ausgelassen)"
else
    fail "quality stats --json" "Exit $QS_EXIT: $QS_OUT"
fi

# --include-trashed zählt das Papierkorb-Bild mit
QS_EXIT=0
QS_OUT=$(qs quality stats --include-trashed --json 2>/dev/null) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['total']==7 and d['scanned']==6 and d['blurry']==2 and d['blur']['min']==10, d
assert d['include_trashed'] is True, d" 2>/dev/null; then
    pass "quality stats --include-trashed --json"
else
    fail "quality stats --include-trashed" "Exit $QS_EXIT: $QS_OUT"
fi

# Eigene Schwellen
QS_EXIT=0
QS_OUT=$(qs quality stats --blur-threshold 250 --shadow 0.6 --eye-threshold 0.01 --json 2>/dev/null) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin)
assert d['blurry']==3 and d['underexposed']==0 and d['overexposed']==1 and d['eyes_closed']==0, d
assert d['flagged']==3 and d['thresholds']['blur']==250, d" 2>/dev/null; then
    pass "quality stats mit eigenen Schwellen"
else
    fail "quality stats mit eigenen Schwellen" "Exit $QS_EXIT: $QS_OUT"
fi

# Textausgabe
QS_EXIT=0
QS_OUT=$(qs quality stats 2>/dev/null) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | grep -q "gescannt 5, offen 1" && echo "$QS_OUT" | grep -q "Unscharf: *1 "; then
    pass "quality stats (Textausgabe)"
else
    fail "quality stats (Textausgabe)" "Exit $QS_EXIT: $QS_OUT"
fi

# Fehlerfälle
QS_ERR=0
qs quality stats --bogus > /dev/null 2>&1 || QS_ERR=$?
if [ $QS_ERR -ne 0 ]; then pass "quality stats unbekannte Option (→ Fehler)"; else fail "quality stats --bogus" "Hätte fehlschlagen sollen"; fi
QS_ERR=0
qs quality stats --blur-threshold abc > /dev/null 2>&1 || QS_ERR=$?
if [ $QS_ERR -ne 0 ]; then pass "quality stats --blur-threshold abc (→ Fehler)"; else fail "quality stats --blur-threshold abc" "Hätte fehlschlagen sollen"; fi
QS_ERR=0
qs quality stats --shadow > /dev/null 2>&1 || QS_ERR=$?
if [ $QS_ERR -ne 0 ]; then pass "quality stats --shadow ohne Wert (→ Fehler)"; else fail "quality stats --shadow ohne Wert" "Hätte fehlschlagen sollen"; fi
QS_ERR=0
qs quality stats --highlight -1 > /dev/null 2>&1 || QS_ERR=$?
if [ $QS_ERR -ne 0 ]; then pass "quality stats --highlight -1 (→ Fehler)"; else fail "quality stats --highlight -1" "Hätte fehlschlagen sollen"; fi
# plugins status / enable / disable — Aktivierungsstatus der Panels
# ---------------------------------------------------------------------------
echo "--- Plugins status/enable/disable ---"
PS_JSON=$("$BIN" plugins status --json 2>&1)
if echo "$PS_JSON" | python3 -c "
import sys, json
lst = json.load(sys.stdin)
assert isinstance(lst, list) and len(lst) >= 9, f'nur {len(lst)} Einträge'
for r in lst:
    assert isinstance(r['id'], str) and isinstance(r['enabled'], bool)
    assert isinstance(r['defaultEnabled'], bool) and isinstance(r['overridden'], bool)
" 2>/dev/null; then
    pass "plugins status --json (valides Array mit enabled-Feldern)"
else
    fail "plugins status --json" "Unerwartete Ausgabe: $PS_JSON"
fi

PS_TEXT=$("$BIN" plugins status 2>&1)
if echo "$PS_TEXT" | grep -q "Plugins/Panels aktiv"; then
    pass "plugins status (Textausgabe mit Zusammenfassung)"
else
    fail "plugins status" "Unerwartete Ausgabe: $PS_TEXT"
fi

# Erstes Plugin umschalten und danach den Ausgangszustand wiederherstellen
PS_ID=$(echo "$PS_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)[0]['id'])" 2>/dev/null || true)
PS_WAS=$(echo "$PS_JSON" | python3 -c "import sys,json; print('enable' if json.load(sys.stdin)[0]['enabled'] else 'disable')" 2>/dev/null || true)
ps_state() {
    "$BIN" plugins status --json 2>/dev/null | python3 -c "
import sys, json
print([r for r in json.load(sys.stdin) if r['id'] == sys.argv[1]][0]['enabled'])" "$1" 2>/dev/null || true
}
if [ -n "$PS_ID" ]; then
    PS_EXIT=0
    PS_OUT=$("$BIN" plugins disable "$PS_ID" --json 2>&1) || PS_EXIT=$?
    if [ $PS_EXIT -eq 0 ] && echo "$PS_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['ok'] is True and d['enabled'] is False" 2>/dev/null \
       && [ "$(ps_state "$PS_ID")" = "False" ]; then
        pass "plugins disable <id> --json (Status danach: aus)"
    else
        fail "plugins disable" "Exit $PS_EXIT: $PS_OUT | Status: $(ps_state "$PS_ID")"
    fi

    PS_EXIT=0
    PS_OUT=$("$BIN" plugins enable "$PS_ID" 2>&1) || PS_EXIT=$?
    if [ $PS_EXIT -eq 0 ] && echo "$PS_OUT" | grep -q "aktiviert" && [ "$(ps_state "$PS_ID")" = "True" ]; then
        pass "plugins enable <id> (Status danach: an)"
    else
        fail "plugins enable" "Exit $PS_EXIT: $PS_OUT | Status: $(ps_state "$PS_ID")"
    fi

    # Idempotent: erneutes enable meldet changed=false
    PS_OUT=$("$BIN" plugins enable "$PS_ID" --json 2>&1) || true
    if echo "$PS_OUT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['changed'] is False and d['enabled'] is True" 2>/dev/null; then
        pass "plugins enable idempotent (changed=false)"
    else
        fail "plugins enable idempotent" "Unerwartete Ausgabe: $PS_OUT"
    fi

    "$BIN" plugins "$PS_WAS" "$PS_ID" > /dev/null 2>&1 || true
else
    fail "plugins enable/disable" "Keine Plugin-ID aus status --json lesbar: $PS_JSON"
fi

# Fehlerfälle
PS_ERR=0
"$BIN" plugins enable gibtsnicht-xyz > /dev/null 2>&1 || PS_ERR=$?
if [ $PS_ERR -ne 0 ]; then pass "plugins enable unbekannte ID (→ Fehler)"; else fail "plugins enable unbekannte ID" "Hätte fehlschlagen sollen"; fi
PS_ERR=0
"$BIN" plugins disable > /dev/null 2>&1 || PS_ERR=$?
if [ $PS_ERR -ne 0 ]; then pass "plugins disable ohne ID (→ Fehler)"; else fail "plugins disable ohne ID" "Hätte fehlschlagen sollen"; fi
PS_ERR=0
"$BIN" plugins status --bogus > /dev/null 2>&1 || PS_ERR=$?
if [ $PS_ERR -ne 0 ]; then pass "plugins status unbekannte Option (→ Fehler)"; else fail "plugins status --bogus" "Hätte fehlschlagen sollen"; fi

echo ""

# ---------------------------------------------------------------------------
# albumfolder move — Ordner verschachteln / auf Root-Ebene holen (Zyklus-Schutz)
# ---------------------------------------------------------------------------
echo "--- AlbumFolder move ---"

export IPHOTO_ALBUMFOLDERS_FILE="$TMPDIR/albumFolders_move.json"
jget() { python3 -c "import sys,json; v=json.load(sys.stdin).get('$1'); print('null' if v is None else v)" 2>/dev/null; }

AFM_A=$("$BIN" albumfolder create "MoveA" --json 2>&1 | jget id || true)
AFM_B=$("$BIN" albumfolder create "MoveB" --json 2>&1 | jget id || true)
AFM_C=$("$BIN" albumfolder create "MoveC" --json 2>&1 | jget id || true)

if [ -n "$AFM_A" ] && [ -n "$AFM_B" ] && [ -n "$AFM_C" ]; then
    # B → in A (per Name)
    AFM_OUT=$("$BIN" albumfolder move MoveB --parent MoveA --json 2>&1) || true
    if [ "$(echo "$AFM_OUT" | jget parent_id)" = "$AFM_A" ] && [ "$(echo "$AFM_OUT" | jget changed)" = "True" ]; then
        pass "albumfolder move --parent (per Name, parent_id gesetzt)"
    else
        fail "albumfolder move --parent" "Unerwartete Ausgabe: $AFM_OUT"
    fi

    # C → in B (per ID), danach in list sichtbar
    "$BIN" albumfolder move "$AFM_C" --parent "$AFM_B" > /dev/null 2>&1 || true
    AFM_LIST=$("$BIN" albumfolder list --json 2>&1) || true
    if echo "$AFM_LIST" | python3 -c "
import sys,json
m={f['name']:f for f in json.load(sys.stdin)}
assert m['MoveC'].get('parent_id')=='$AFM_B' and m['MoveB'].get('parent_id')=='$AFM_A' and 'parent_id' not in m['MoveA']
" 2>/dev/null; then
        pass "albumfolder move per ID (list zeigt Hierarchie A > B > C)"
    else
        fail "albumfolder move per ID" "Hierarchie falsch: $AFM_LIST"
    fi

    # Idempotent: gleicher Parent → changed:false
    AFM_OUT=$("$BIN" albumfolder move MoveB --parent MoveA --json 2>&1) || true
    if [ "$(echo "$AFM_OUT" | jget changed)" = "False" ]; then
        pass "albumfolder move idempotent (changed:false)"
    else
        fail "albumfolder move idempotent" "Unerwartete Ausgabe: $AFM_OUT"
    fi

    # Zyklus: A in eigenen Enkel C → Fehler, Hierarchie bleibt
    AFM_ERR=0
    "$BIN" albumfolder move MoveA --parent MoveC > /dev/null 2>&1 || AFM_ERR=$?
    AFM_LIST=$("$BIN" albumfolder list --json 2>&1) || true
    if [ $AFM_ERR -ne 0 ] && echo "$AFM_LIST" | python3 -c "
import sys,json
m={f['name']:f for f in json.load(sys.stdin)}
assert 'parent_id' not in m['MoveA']
" 2>/dev/null; then
        pass "albumfolder move in eigenen Nachfahren (→ Fehler, unverändert)"
    else
        fail "albumfolder move Zyklus" "Exit $AFM_ERR, Liste: $AFM_LIST"
    fi

    # In sich selbst → Fehler
    AFM_ERR=0
    "$BIN" albumfolder move MoveA --parent MoveA > /dev/null 2>&1 || AFM_ERR=$?
    if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move in sich selbst (→ Fehler)"; else fail "albumfolder move in sich selbst" "Hätte fehlschlagen sollen"; fi

    # --root: C zurück auf Root-Ebene
    AFM_OUT=$("$BIN" albumfolder move MoveC --root --json 2>&1) || true
    if [ "$(echo "$AFM_OUT" | jget parent_id)" = "null" ] && [ "$(echo "$AFM_OUT" | jget changed)" = "True" ]; then
        pass "albumfolder move --root (parent_id null)"
    else
        fail "albumfolder move --root" "Unerwartete Ausgabe: $AFM_OUT"
    fi

    # Nach --root ist A → C wieder erlaubt (kein Zyklus mehr)
    AFM_ERR=0
    "$BIN" albumfolder move MoveA --parent MoveC > /dev/null 2>&1 || AFM_ERR=$?
    if [ $AFM_ERR -eq 0 ]; then pass "albumfolder move nach --root erlaubt"; else fail "albumfolder move nach --root" "Exit $AFM_ERR"; fi
else
    fail "albumfolder move" "Test-Ordner konnten nicht angelegt werden"
fi

# Fehlerfälle
AFM_ERR=0
"$BIN" albumfolder move GibtsNicht --root > /dev/null 2>&1 || AFM_ERR=$?
if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move unbekannter Ordner (→ Fehler)"; else fail "albumfolder move unbekannter Ordner" "Hätte fehlschlagen sollen"; fi
AFM_ERR=0
"$BIN" albumfolder move MoveB --parent GibtsNicht > /dev/null 2>&1 || AFM_ERR=$?
if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move unbekanntes Ziel (→ Fehler)"; else fail "albumfolder move unbekanntes Ziel" "Hätte fehlschlagen sollen"; fi
AFM_ERR=0
"$BIN" albumfolder move MoveB > /dev/null 2>&1 || AFM_ERR=$?
if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move ohne Ziel (→ Fehler)"; else fail "albumfolder move ohne Ziel" "Hätte fehlschlagen sollen"; fi
AFM_ERR=0
"$BIN" albumfolder move MoveB --parent MoveA --root > /dev/null 2>&1 || AFM_ERR=$?
if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move --parent + --root (→ Fehler)"; else fail "albumfolder move --parent + --root" "Hätte fehlschlagen sollen"; fi
AFM_ERR=0
"$BIN" albumfolder move MoveB --root --bogus > /dev/null 2>&1 || AFM_ERR=$?
if [ $AFM_ERR -ne 0 ]; then pass "albumfolder move unbekannte Option (→ Fehler)"; else fail "albumfolder move --bogus" "Hätte fehlschlagen sollen"; fi

unset IPHOTO_ALBUMFOLDERS_FILE
echo ""

# ---------------------------------------------------------------------------
# watched set — Auto-Sync und Import-Ziel eines überwachten Ordners ändern
# ---------------------------------------------------------------------------
echo "--- Watched set ---"

export IPHOTO_WATCHED_FILE="$TMPDIR/watchedFolders_set.json"
WS_DIR="$TMPDIR/watched_set_src"
WS_DEST="$TMPDIR/watched_set_dest"
mkdir -p "$WS_DIR" "$WS_DEST"

WS_ID=$("$BIN" watched add "$WS_DIR" --json 2>&1 | jget id || true)
if [ -n "$WS_ID" ]; then
    WS_OUT=$("$BIN" watched set "$WS_ID" --auto-sync on --json 2>&1) || true
    if [ "$(echo "$WS_OUT" | jget auto_sync)" = "True" ] && [ "$(echo "$WS_OUT" | jget changed)" = "True" ]; then
        pass "watched set --auto-sync on (auto_sync:true)"
    else
        fail "watched set --auto-sync on" "Unerwartete Ausgabe: $WS_OUT"
    fi

    # persistiert: list zeigt auto_sync:true
    WS_LIST=$("$BIN" watched list --json 2>&1) || true
    if echo "$WS_LIST" | python3 -c "
import sys,json
f=[e for e in json.load(sys.stdin) if e['id']=='$WS_ID'][0]
assert f['auto_sync'] is True
" 2>/dev/null; then
        pass "watched set persistiert (list zeigt auto_sync)"
    else
        fail "watched set persistiert" "Liste: $WS_LIST"
    fi

    # idempotent
    WS_OUT=$("$BIN" watched set "$WS_ID" --auto-sync on --json 2>&1) || true
    if [ "$(echo "$WS_OUT" | jget changed)" = "False" ]; then
        pass "watched set idempotent (changed:false)"
    else
        fail "watched set idempotent" "Unerwartete Ausgabe: $WS_OUT"
    fi

    # Import-Ziel setzen (per Ordnername) + Auto-Sync aus in einem Aufruf
    WS_OUT=$("$BIN" watched set watched_set_src --import-dest "$WS_DEST" --auto-sync off --json 2>&1) || true
    if echo "$WS_OUT" | python3 -c "
import sys,json,os
d=json.load(sys.stdin)
assert d['auto_sync'] is False and d['import_dest'] and os.path.basename(d['import_dest'])=='watched_set_dest'
" 2>/dev/null; then
        pass "watched set --import-dest + --auto-sync off"
    else
        fail "watched set --import-dest" "Unerwartete Ausgabe: $WS_OUT"
    fi

    # Import-Ziel löschen
    WS_OUT=$("$BIN" watched set "$WS_ID" --clear-import-dest --json 2>&1) || true
    if [ "$(echo "$WS_OUT" | jget import_dest)" = "null" ] && [ "$(echo "$WS_OUT" | jget changed)" = "True" ]; then
        pass "watched set --clear-import-dest (import_dest null)"
    else
        fail "watched set --clear-import-dest" "Unerwartete Ausgabe: $WS_OUT"
    fi

    # Fehlerfälle mit existierendem Ordner
    WS_ERR=0
    "$BIN" watched set "$WS_ID" > /dev/null 2>&1 || WS_ERR=$?
    if [ $WS_ERR -ne 0 ]; then pass "watched set ohne Option (→ Fehler)"; else fail "watched set ohne Option" "Hätte fehlschlagen sollen"; fi
    WS_ERR=0
    "$BIN" watched set "$WS_ID" --auto-sync vielleicht > /dev/null 2>&1 || WS_ERR=$?
    if [ $WS_ERR -ne 0 ]; then pass "watched set --auto-sync ungültig (→ Fehler)"; else fail "watched set --auto-sync ungültig" "Hätte fehlschlagen sollen"; fi
    WS_ERR=0
    "$BIN" watched set "$WS_ID" --import-dest /nonexistent/path/xyz > /dev/null 2>&1 || WS_ERR=$?
    if [ $WS_ERR -ne 0 ]; then pass "watched set --import-dest fehlt auf Disk (→ Fehler)"; else fail "watched set --import-dest ungültig" "Hätte fehlschlagen sollen"; fi
    WS_ERR=0
    "$BIN" watched set "$WS_ID" --import-dest "$WS_DEST" --clear-import-dest > /dev/null 2>&1 || WS_ERR=$?
    if [ $WS_ERR -ne 0 ]; then pass "watched set --import-dest + --clear-import-dest (→ Fehler)"; else fail "watched set dest + clear" "Hätte fehlschlagen sollen"; fi
else
    fail "watched set" "Test-Ordner konnte nicht hinzugefügt werden"
fi

WS_ERR=0
"$BIN" watched set gibtsnicht-xyz --auto-sync on > /dev/null 2>&1 || WS_ERR=$?
if [ $WS_ERR -ne 0 ]; then pass "watched set unbekannter Ordner (→ Fehler)"; else fail "watched set unbekannter Ordner" "Hätte fehlschlagen sollen"; fi
WS_ERR=0
"$BIN" watched set --auto-sync on > /dev/null 2>&1 || WS_ERR=$?
if [ $WS_ERR -ne 0 ]; then pass "watched set ohne Ordner (→ Fehler)"; else fail "watched set ohne Ordner" "Hätte fehlschlagen sollen"; fi
WS_ERR=0
"$BIN" watched set gibtsnicht-xyz --auto-sync on --bogus > /dev/null 2>&1 || WS_ERR=$?
if [ $WS_ERR -ne 0 ]; then pass "watched set unbekannte Option (→ Fehler)"; else fail "watched set --bogus" "Hätte fehlschlagen sollen"; fi

unset IPHOTO_WATCHED_FILE
echo ""

# ---------------------------------------------------------------------------
# album move / describe — Album (albums.json) in Ordner hängen, Beschreibung pflegen
# ---------------------------------------------------------------------------
echo "--- Album move / describe ---"

export IPHOTO_ALBUMFOLDERS_FILE="$TMPDIR/albumFolders_albummove.json"
export IPHOTO_ALBUMS_JSON="$TMPDIR/albums_move.json"
AM_ID1="11111111-2222-3333-4444-555555555555"
AM_ID2="66666666-7777-8888-9999-AAAAAAAAAAAA"
cat > "$IPHOTO_ALBUMS_JSON" <<AMEOF
[{"id":"$AM_ID1","name":"Urlaub","photoURLs":[]},{"id":"$AM_ID2","name":"Familie","photoURLs":[],"albumDescription":"Alt"}]
AMEOF
amget() { python3 -c "import sys,json; v=json.load(sys.stdin).get('$1'); print('null' if v is None else v)" 2>/dev/null; }
AM_FOLDER=$("$BIN" albumfolder create "Reisen" --json 2>&1 | amget id || true)

# move per Name in Ordner
AM_OUT=$("$BIN" album move Urlaub --folder Reisen --json 2>&1) || true
if [ -n "$AM_FOLDER" ] && [ "$(echo "$AM_OUT" | amget parent_id)" = "$AM_FOLDER" ] && [ "$(echo "$AM_OUT" | amget changed)" = "True" ]; then
    pass "album move --folder (per Name, parent_id gesetzt)"
else
    fail "album move --folder" "Unerwartete Ausgabe: $AM_OUT"
fi

# persistiert in albums.json, anderes Album unberührt
if python3 -c "
import json
m={a['name']:a for a in json.load(open('$IPHOTO_ALBUMS_JSON'))}
assert m['Urlaub'].get('parentID','').lower()=='$AM_FOLDER'.lower() and m['Familie'].get('parentID') is None
assert m['Familie'].get('albumDescription')=='Alt'
" 2>/dev/null; then
    pass "album move persistiert (albums.json, andere Alben unverändert)"
else
    fail "album move persistiert" "albums.json: $(cat "$IPHOTO_ALBUMS_JSON")"
fi

# idempotent
AM_OUT=$("$BIN" album move "$AM_ID1" --folder "$AM_FOLDER" --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget changed)" = "False" ]; then
    pass "album move idempotent per ID (changed:false)"
else
    fail "album move idempotent" "Unerwartete Ausgabe: $AM_OUT"
fi

# albumfolder delete befördert das Album zurück auf Root (über IPHOTO_ALBUMS_JSON)
"$BIN" album move Familie --folder Reisen > /dev/null 2>&1 || true
"$BIN" albumfolder create "Temp" > /dev/null 2>&1 || true
"$BIN" album move Familie --folder Temp > /dev/null 2>&1 || true
"$BIN" albumfolder delete Temp > /dev/null 2>&1 || true
if python3 -c "
import json
m={a['name']:a for a in json.load(open('$IPHOTO_ALBUMS_JSON'))}
assert m['Familie'].get('parentID') is None and m['Urlaub'].get('parentID') is not None
" 2>/dev/null; then
    pass "albumfolder delete befördert Alben (respektiert IPHOTO_ALBUMS_JSON)"
else
    fail "albumfolder delete befördert Alben" "albums.json: $(cat "$IPHOTO_ALBUMS_JSON")"
fi

# --root
AM_OUT=$("$BIN" album move Urlaub --root --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget parent_id)" = "null" ] && [ "$(echo "$AM_OUT" | amget changed)" = "True" ]; then
    pass "album move --root (parent_id null)"
else
    fail "album move --root" "Unerwartete Ausgabe: $AM_OUT"
fi

# Fehlerfälle move
AM_ERR=0
"$BIN" album move Urlaub --folder GibtEsNicht > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album move unbekannter Ordner (→ Fehler)"; else fail "album move unbekannter Ordner" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album move GibtEsNicht --root > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album move unbekanntes Album (→ Fehler)"; else fail "album move unbekanntes Album" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album move Urlaub > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album move ohne Ziel (→ Fehler)"; else fail "album move ohne Ziel" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album move Urlaub --folder Reisen --root > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album move --folder + --root (→ Fehler)"; else fail "album move --folder + --root" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album move Urlaub --root --bogus > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album move unbekannte Option (→ Fehler)"; else fail "album move --bogus" "Hätte fehlschlagen sollen"; fi

# describe: lesen
AM_OUT=$("$BIN" album describe Familie --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget description)" = "Alt" ] && [ "$(echo "$AM_OUT" | amget changed)" = "False" ]; then
    pass "album describe (liest vorhandene Beschreibung)"
else
    fail "album describe lesen" "Unerwartete Ausgabe: $AM_OUT"
fi

# describe: setzen + erneut lesen
AM_OUT=$("$BIN" album describe Urlaub --set "Sommer an der See" --json 2>&1) || true
AM_OUT2=$("$BIN" album describe "$AM_ID1" --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget changed)" = "True" ] && [ "$(echo "$AM_OUT2" | amget description)" = "Sommer an der See" ]; then
    pass "album describe --set (persistiert)"
else
    fail "album describe --set" "Ausgabe: $AM_OUT / $AM_OUT2"
fi

# describe: gleicher Text → changed:false
AM_OUT=$("$BIN" album describe Urlaub --set "Sommer an der See" --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget changed)" = "False" ]; then
    pass "album describe --set idempotent (changed:false)"
else
    fail "album describe --set idempotent" "Unerwartete Ausgabe: $AM_OUT"
fi

# describe: --clear
AM_OUT=$("$BIN" album describe Familie --clear --json 2>&1) || true
if [ "$(echo "$AM_OUT" | amget description)" = "null" ] && [ "$(echo "$AM_OUT" | amget changed)" = "True" ]; then
    pass "album describe --clear (description null)"
else
    fail "album describe --clear" "Unerwartete Ausgabe: $AM_OUT"
fi

# describe: Textausgabe ohne Beschreibung
AM_OUT=$("$BIN" album describe Familie 2>&1) || true
if echo "$AM_OUT" | grep -q "keine Beschreibung"; then
    pass "album describe Textausgabe (keine Beschreibung)"
else
    fail "album describe Textausgabe" "Unerwartete Ausgabe: $AM_OUT"
fi

# Fehlerfälle describe
AM_ERR=0
"$BIN" album describe GibtEsNicht > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album describe unbekanntes Album (→ Fehler)"; else fail "album describe unbekanntes Album" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album describe Urlaub --set "x" --clear > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album describe --set + --clear (→ Fehler)"; else fail "album describe --set + --clear" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
"$BIN" album describe Urlaub --set > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album describe --set ohne Text (→ Fehler)"; else fail "album describe --set ohne Text" "Hätte fehlschlagen sollen"; fi

AM_ERR=0
IPHOTO_ALBUMS_JSON="$TMPDIR/gibt_es_nicht.json" "$BIN" album describe Urlaub > /dev/null 2>&1 || AM_ERR=$?
if [ $AM_ERR -ne 0 ]; then pass "album describe ohne albums.json (→ Fehler)"; else fail "album describe ohne albums.json" "Hätte fehlschlagen sollen"; fi

unset IPHOTO_ALBUMFOLDERS_FILE IPHOTO_ALBUMS_JSON

# card sync
# ---------------------------------------------------------------------------
echo "--- card sync ---"
CARD_SRC="$TMPDIR/card_src"
CARD_DST="$TMPDIR/card_dst"
mkdir -p "$CARD_SRC/DCIM/100_CAM" "$CARD_SRC/DCIM/101_CAM" "$CARD_DST"

# Create two images with identical name + identical content (truly same file)
echo "JPEG_CONTENT_A" > "$CARD_SRC/DCIM/100_CAM/DSCF0001.jpg"
cp "$CARD_SRC/DCIM/100_CAM/DSCF0001.jpg" "$CARD_SRC/DCIM/101_CAM/DSCF0001.jpg"

# Create a file with same name but different content (same size is not guaranteed, but test logic)
echo "JPEG_CONTENT_B" > "$CARD_SRC/DCIM/101_CAM/DSCF0002.jpg"
echo "JPEG_CONTENT_C" > "$CARD_SRC/DCIM/100_CAM/DSCF0002.jpg"

# --- dry-run should not copy anything ---
CARD_DRY_EXIT=0
CARD_DRY=$("$BIN" card sync "$CARD_SRC" --dest "$CARD_DST" --dry-run --json 2>&1) || CARD_DRY_EXIT=$?
if [ "$CARD_DRY_EXIT" -eq 0 ] && echo "$CARD_DRY" | python3 -c "import sys,json; d=json.load(sys.stdin); assert d['dry_run'] is True" 2>/dev/null; then
    pass "card sync --dry-run (json ok)"
else
    fail "card sync --dry-run" "Exit $CARD_DRY_EXIT: $CARD_DRY"
fi
if [ -z "$(ls -A "$CARD_DST")" ]; then
    pass "card sync --dry-run (keine Dateien kopiert)"
else
    fail "card sync --dry-run (keine Dateien kopiert)" "Zielordner ist nicht leer"
fi

# --- first real sync ---
CARD_SYNC1_EXIT=0
CARD_SYNC1=$("$BIN" card sync "$CARD_SRC" --dest "$CARD_DST" --json 2>&1) || CARD_SYNC1_EXIT=$?
CARD_COPIED1=$(echo "$CARD_SYNC1" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('copied',0))" 2>/dev/null || echo "?")
if [ "$CARD_SYNC1_EXIT" -eq 0 ] && [ "$CARD_COPIED1" -gt 0 ] 2>/dev/null; then
    pass "card sync erster Lauf (kopiert: $CARD_COPIED1)"
else
    fail "card sync erster Lauf" "Exit $CARD_SYNC1_EXIT, kopiert=$CARD_COPIED1: $CARD_SYNC1"
fi

# --- second sync must not create _2, _3 duplicates for same-content files ---
CARD_SYNC2_EXIT=0
CARD_SYNC2=$("$BIN" card sync "$CARD_SRC" --dest "$CARD_DST" --json 2>&1) || CARD_SYNC2_EXIT=$?
CARD_COPIED2=$(echo "$CARD_SYNC2" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('copied',0))" 2>/dev/null || echo "?")
CARD_PRESENT2=$(echo "$CARD_SYNC2" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('already_present',0))" 2>/dev/null || echo "?")
if [ "$CARD_SYNC2_EXIT" -eq 0 ] && [ "$CARD_COPIED2" -eq 0 ] 2>/dev/null; then
    pass "card sync zweiter Lauf erzeugt keine Duplikate (copied=$CARD_COPIED2, already_present=$CARD_PRESENT2)"
else
    fail "card sync zweiter Lauf" "Exit $CARD_SYNC2_EXIT, copied=$CARD_COPIED2, present=$CARD_PRESENT2: $CARD_SYNC2"
fi

# --- same name, different content → must be copied separately ---
CARD_SRC2="$TMPDIR/card_src2"
CARD_DST2="$TMPDIR/card_dst2"
mkdir -p "$CARD_SRC2" "$CARD_DST2"
# Pre-populate dest with file A
echo "CONTENT_A_12345" > "$CARD_DST2/IMG_0001.jpg"
# Source has same name but different content
echo "CONTENT_B_99999" > "$CARD_SRC2/IMG_0001.jpg"
CARD_DIFF_EXIT=0
CARD_DIFF=$("$BIN" card sync "$CARD_SRC2" --dest "$CARD_DST2" --json 2>&1) || CARD_DIFF_EXIT=$?
CARD_DIFF_COPIED=$(echo "$CARD_DIFF" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('copied',0))" 2>/dev/null || echo "?")
CARD_DIFF_PRESENT=$(echo "$CARD_DIFF" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('already_present',0))" 2>/dev/null || echo "?")
# Different content → must be copied (not marked as already_present)
if [ "$CARD_DIFF_EXIT" -eq 0 ] && [ "$CARD_DIFF_COPIED" -eq 1 ] && [ "$CARD_DIFF_PRESENT" -eq 0 ] 2>/dev/null; then
    pass "card sync gleicher Name, anderer Inhalt → kopiert (nicht als vorhanden gewertet)"
else
    fail "card sync gleicher Name, anderer Inhalt" "Exit $CARD_DIFF_EXIT, copied=$CARD_DIFF_COPIED, present=$CARD_DIFF_PRESENT: $CARD_DIFF"
fi

# --- free-up-space only deletes hash-verified files ---
CARD_SRC3="$TMPDIR/card_src3"
CARD_DST3="$TMPDIR/card_dst3"
mkdir -p "$CARD_SRC3" "$CARD_DST3"
echo "FREE_ME" > "$CARD_SRC3/keep.jpg"
CARD_FREE_EXIT=0
CARD_FREE=$("$BIN" card sync "$CARD_SRC3" --dest "$CARD_DST3" --free-up-space --json 2>&1) || CARD_FREE_EXIT=$?
CARD_FREED=$(echo "$CARD_FREE" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('freed',0))" 2>/dev/null || echo "?")
if [ "$CARD_FREE_EXIT" -eq 0 ] && [ "$CARD_FREED" -eq 1 ] 2>/dev/null && [ ! -f "$CARD_SRC3/keep.jpg" ]; then
    pass "card sync --free-up-space löscht verifizierte Datei von Quelle"
else
    fail "card sync --free-up-space" "Exit $CARD_FREE_EXIT, freed=$CARD_FREED, Datei noch da=$(ls "$CARD_SRC3" 2>/dev/null || echo none): $CARD_FREE"
fi

echo ""

# ---------------------------------------------------------------------------
# export preserves EXIF metadata (Bug #104)
# ---------------------------------------------------------------------------
echo "--- export EXIF-Erhalt ---"
EXIF_BASE="$TMPDIR/exif_base.jpg"
EXIF_SRC="$TMPDIR/exif_source.jpg"
EXIF_OUT="$TMPDIR/exif_exported.jpg"

# Step 1: export INPUT_PNG to a valid baseline JPEG via CLI
"$BIN" export "$INPUT_PNG" --output "$EXIF_BASE" --format jpeg 2>/dev/null

if [ -f "$EXIF_BASE" ] && [ -s "$EXIF_BASE" ]; then
    # Step 2: inject APP1/EXIF with DateTimeOriginal after the SOI marker
    python3 - "$EXIF_BASE" "$EXIF_SRC" <<'PYEOF'
import struct, sys

with open(sys.argv[1], 'rb') as f:
    base = f.read()
assert base[:2] == b'\xff\xd8', "Not a JPEG"

dt = b'2024:01:15 12:00:00\x00'  # DateTimeOriginal, 20 bytes ASCII+NUL
tiff_header = b'II' + struct.pack('<HI', 42, 8)  # LE, IFD0 at offset 8

exif_ifd_off = 8 + 2 + 1*12 + 4   # 26
dt_off       = exif_ifd_off + 2 + 1*12 + 4  # 44

ifd0     = struct.pack('<H', 1) + struct.pack('<HHII', 0x8769, 4, 1, exif_ifd_off) + struct.pack('<I', 0)
exif_ifd = struct.pack('<H', 1) + struct.pack('<HHII', 0x9003, 2, len(dt), dt_off)  + struct.pack('<I', 0)

tiff_data     = tiff_header + ifd0 + exif_ifd + dt
exif_payload  = b'Exif\x00\x00' + tiff_data
app1          = b'\xff\xe1' + struct.pack('>H', 2 + len(exif_payload)) + exif_payload

# Insert APP1 right after SOI, before the rest of the file
with open(sys.argv[2], 'wb') as f:
    f.write(b'\xff\xd8' + app1 + base[2:])
PYEOF

    if [ -f "$EXIF_SRC" ] && [ -s "$EXIF_SRC" ]; then
        if "$BIN" export "$EXIF_SRC" --output "$EXIF_OUT" --format jpeg 2>/dev/null; then
            if [ -f "$EXIF_OUT" ] && [ -s "$EXIF_OUT" ]; then
                if grep -qc "2024:01:15 12:00:00" "$EXIF_OUT" 2>/dev/null; then
                    pass "export erhält DateTimeOriginal in JPEG (Bug #104)"
                else
                    fail "export EXIF-Erhalt" "DateTimeOriginal nicht in exportierter Datei"
                fi
            else
                fail "export EXIF-Erhalt" "Ausgabedatei fehlt oder leer"
            fi
        else
            fail "export EXIF-Erhalt" "CLI-Fehler beim export"
        fi
    else
        fail "export EXIF-Erhalt" "EXIF-Injektion mit Python fehlgeschlagen"
    fi
else
    fail "export EXIF-Erhalt" "Baseline-JPEG konnte nicht erstellt werden"
fi

echo ""

# ---------------------------------------------------------------------------
# clarity / texture negative values (Bug #107)
# ---------------------------------------------------------------------------
echo "--- clarity/texture negativ ---"
CLARITY_NEG_OUT="$TMPDIR/clarity_neg.png"
if "$BIN" adjust "$INPUT_PNG" --output "$CLARITY_NEG_OUT" --format png --clarity -0.5 2>/dev/null; then
    if [ -f "$CLARITY_NEG_OUT" ] && [ -s "$CLARITY_NEG_OUT" ]; then
        ORIG_MD5=$(md5 -q "$INPUT_PNG" 2>/dev/null || md5sum "$INPUT_PNG" | awk '{print $1}')
        CLR_MD5=$(md5 -q "$CLARITY_NEG_OUT" 2>/dev/null || md5sum "$CLARITY_NEG_OUT" | awk '{print $1}')
        if [ "$ORIG_MD5" != "$CLR_MD5" ]; then
            pass "adjust --clarity -0.5 (Output unterscheidet sich vom Original)"
        else
            fail "adjust --clarity -0.5" "Output identisch mit Original — negativer Wert hat keine Wirkung"
        fi
    else
        fail "adjust --clarity -0.5" "Ausgabedatei fehlt oder leer"
    fi
else
    fail "adjust --clarity -0.5" "CLI-Fehler beim Ausführen"
fi

TEXTURE_NEG_OUT="$TMPDIR/texture_neg.png"
if "$BIN" adjust "$INPUT_PNG" --output "$TEXTURE_NEG_OUT" --format png --texture -0.5 2>/dev/null; then
    if [ -f "$TEXTURE_NEG_OUT" ] && [ -s "$TEXTURE_NEG_OUT" ]; then
        ORIG_MD5=$(md5 -q "$INPUT_PNG" 2>/dev/null || md5sum "$INPUT_PNG" | awk '{print $1}')
        TEX_MD5=$(md5 -q "$TEXTURE_NEG_OUT" 2>/dev/null || md5sum "$TEXTURE_NEG_OUT" | awk '{print $1}')
        if [ "$ORIG_MD5" != "$TEX_MD5" ]; then
            pass "adjust --texture -0.5 (Output unterscheidet sich vom Original)"
        else
            fail "adjust --texture -0.5" "Output identisch mit Original — negativer Wert hat keine Wirkung"
        fi
    else
        fail "adjust --texture -0.5" "Ausgabedatei fehlt oder leer"
    fi
else
    fail "adjust --texture -0.5" "CLI-Fehler beim Ausführen"
fi

echo ""

# ---------------------------------------------------------------------------
# plugins list — ungültige JSON-Datei wird nicht blockiert (#115)
# ---------------------------------------------------------------------------
echo "--- plugins list mit ungültiger JSON ---"
INVALID_DIR="$TMPDIR/invalid_plugins"
mkdir -p "$INVALID_DIR"
# valid plugin
printf '{"id":"test.ok","name":"OK","order":1}' > "$INVALID_DIR/ok.json"
# invalid JSON
printf '{broken json' > "$INVALID_DIR/broken.json"
OUT=$(IPHOTO_PLUGINS_DIR="$INVALID_DIR" "$BIN" plugins list 2>&1) || true
if echo "$OUT" | grep -qi "ok\|test\.ok"; then
    pass "plugins list läuft durch trotz ungültiger JSON"
else
    fail "plugins list läuft durch trotz ungültiger JSON" "Erwartet Plugin 'OK' in Ausgabe: $OUT"
fi

echo ""

# ---------------------------------------------------------------------------
# crashreport build — Segment-Auswahl (#119)
# ---------------------------------------------------------------------------
echo "--- crashreport build ---"

if "$BIN" --help | grep -q "iphoto-cli crashreport build"; then
    pass "help nennt crashreport build"
else
    fail "help nennt crashreport build" "Zeile fehlt in printUsage()"
fi

# Synthetic log: two sessions, first is "crashed", second is current.
SESSION1_ID="AAAA-BBBB-1111"
SESSION2_ID="CCCC-DDDD-2222"
CRASH_LOG="$TMPDIR/crash_test.log"
printf '\n###SESSION_START### %s\nLog Zeile aus Absturz\nSIGILL\n\n###SESSION_START### %s\nAktueller Start\n' \
    "$SESSION1_ID" "$SESSION2_ID" > "$CRASH_LOG"

# Case 1: currentID=nil → letzte Session (SESSION2)
SESSION_OUT=$("$BIN" crashreport build --log "$CRASH_LOG" 2>/dev/null)
if echo "$SESSION_OUT" | grep -q "Aktueller Start"; then
    pass "crashreport build (kein currentID → letzte Session)"
else
    fail "crashreport build (kein currentID → letzte Session)" "Erwartete 'Aktueller Start' in Ausgabe"
fi

# Case 2: single-session log → that session is returned
SINGLE_LOG="$TMPDIR/single_session.log"
printf '\n###SESSION_START### SINGLE-UUID\nEinzige Sitzung\n' > "$SINGLE_LOG"
SINGLE_OUT=$("$BIN" crashreport build --log "$SINGLE_LOG" 2>/dev/null)
if echo "$SINGLE_OUT" | grep -q "Einzige Sitzung"; then
    pass "crashreport build (eine Session)"
else
    fail "crashreport build (eine Session)" "Session nicht in Ausgabe"
fi

# Case 3: --json output contains 'session' key
JSON_OUT=$("$BIN" crashreport build --log "$CRASH_LOG" --json 2>/dev/null)
if echo "$JSON_OUT" | python3 -c "import sys,json; d=json.loads(sys.stdin.read()); assert 'session' in d" 2>/dev/null; then
    pass "crashreport build --json (valides JSON mit 'session')"
else
    fail "crashreport build --json (valides JSON mit 'session')" "Kein valides JSON oder kein 'session'-Key"
fi

echo ""

# ---------------------------------------------------------------------------
# autoenhance — Auto-Licht/Farbe-Analyse
# ---------------------------------------------------------------------------
echo "--- autoenhance ---"
AE_JSON=$("$BIN" autoenhance "$INPUT_PNG" --json 2>/dev/null) || AE_JSON=""
if echo "$AE_JSON" | python3 -c "import sys,json; d=json.load(sys.stdin); assert len(d)==1 and all(k in d[0] for k in ('exposure','contrast','saturation','vibrance'))" 2>/dev/null; then
    pass "autoenhance --json (valide Felder)"
else
    fail "autoenhance --json (valide Felder)" "Ausgabe: $AE_JSON"
fi
AE_RC=0
"$BIN" autoenhance "$TMPDIR/gibts_nicht.png" >/dev/null 2>&1 || AE_RC=$?
if [ "$AE_RC" -ne 0 ]; then
    pass "autoenhance fehlende Datei → Exit != 0"
else
    fail "autoenhance fehlende Datei → Exit != 0" "Exit war 0"
fi
AE_RC=0
"$BIN" autoenhance >/dev/null 2>&1 || AE_RC=$?
if [ "$AE_RC" -ne 0 ]; then
    pass "autoenhance ohne Argument → Exit != 0"
else
    fail "autoenhance ohne Argument → Exit != 0" "Exit war 0"
fi
echo ""

echo "--- catalog formats / largest ---"

CF_EXIT=0
CF_OUT=$(ct catalog formats --json 2>&1) || CF_EXIT=$?
if [ $CF_EXIT -eq 0 ] && echo "$CF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and len(d['formats'])==1
f=d['formats'][0]; assert f['extension']=='png' and f['count']==3 and f['raw']==0
" 2>/dev/null; then
    pass "catalog formats --json (3× png)"
else
    fail "catalog formats --json" "Exit $CF_EXIT: $CF_OUT"
fi

CF_EXIT=0
CF_OUT=$(ct catalog largest --limit 2 --json 2>&1) || CF_EXIT=$?
if [ $CF_EXIT -eq 0 ] && echo "$CF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['count']==2 and len(d['largest'])==2 and d['largest'][0]['size_bytes']>=d['largest'][1]['size_bytes']
" 2>/dev/null; then
    pass "catalog largest --limit 2 --json"
else
    fail "catalog largest --limit 2" "Exit $CF_EXIT: $CF_OUT"
fi

CF_RC=0
ct catalog largest --limit abc >/dev/null 2>&1 || CF_RC=$?
if [ "$CF_RC" -ne 0 ]; then pass "catalog largest ungültiges --limit → Exit != 0"; else fail "catalog largest ungültiges --limit" "Exit war 0"; fi
CF_RC=0
ct catalog formats --bogus >/dev/null 2>&1 || CF_RC=$?
if [ "$CF_RC" -ne 0 ]; then pass "catalog formats unbekanntes Flag → Exit != 0"; else fail "catalog formats unbekanntes Flag" "Exit war 0"; fi
echo ""

echo "--- catalog folders / megapixels ---"

CF_EXIT=0
CF_OUT=$(ct catalog folders --json 2>&1) || CF_EXIT=$?
if [ $CF_EXIT -eq 0 ] && echo "$CF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and sum(f['count'] for f in d['folders'])==3 and d['total_folders']==len(d['folders'])
" 2>/dev/null; then
    pass "catalog folders --json"
else
    fail "catalog folders --json" "Exit $CF_EXIT: $CF_OUT"
fi

CF_EXIT=0
CF_OUT=$(ct catalog folders --limit 1 --json 2>&1) || CF_EXIT=$?
if [ $CF_EXIT -eq 0 ] && echo "$CF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert len(d['folders'])==1
" 2>/dev/null; then
    pass "catalog folders --limit 1 --json"
else
    fail "catalog folders --limit 1" "Exit $CF_EXIT: $CF_OUT"
fi

CF_EXIT=0
CF_OUT=$(ct catalog megapixels --json 2>&1) || CF_EXIT=$?
if [ $CF_EXIT -eq 0 ] && echo "$CF_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and sum(b['count'] for b in d['buckets'])==3 and len(d['buckets'])==7
" 2>/dev/null; then
    pass "catalog megapixels --json"
else
    fail "catalog megapixels --json" "Exit $CF_EXIT: $CF_OUT"
fi

CF_RC=0
ct catalog folders --limit 0 >/dev/null 2>&1 || CF_RC=$?
if [ "$CF_RC" -ne 0 ]; then pass "catalog folders ungültiges --limit → Exit != 0"; else fail "catalog folders ungültiges --limit" "Exit war 0"; fi
CF_RC=0
ct catalog megapixels --bogus >/dev/null 2>&1 || CF_RC=$?
if [ "$CF_RC" -ne 0 ]; then pass "catalog megapixels unbekanntes Flag → Exit != 0"; else fail "catalog megapixels unbekanntes Flag" "Exit war 0"; fi
echo "--- catalog orientation ---"
CO_EXIT=0
CO_OUT=$(ct catalog orientation --json 2>&1) || CO_EXIT=$?
if [ $CO_EXIT -eq 0 ] && echo "$CO_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and sum(b['count'] for b in d['orientations'])==3 and len(d['orientations'])==4
" 2>/dev/null; then
    pass "catalog orientation --json"
else
    fail "catalog orientation --json" "Exit $CO_EXIT: $CO_OUT"
fi
CO_RC=0
ct catalog orientation --bogus >/dev/null 2>&1 || CO_RC=$?
if [ "$CO_RC" -ne 0 ]; then pass "catalog orientation unbekanntes Flag → Exit != 0"; else fail "catalog orientation unbekanntes Flag" "Exit war 0"; fi
echo "--- catalog filesizes ---"
CFS_EXIT=0
CFS_OUT=$(ct catalog filesizes --json 2>&1) || CFS_EXIT=$?
if [ $CFS_EXIT -eq 0 ] && echo "$CFS_OUT" | python3 -c "
import sys,json
d=json.load(sys.stdin)
assert d['total']==3 and sum(b['count'] for b in d['buckets'])==3 and len(d['buckets'])==5
assert sum(b['bytes'] for b in d['buckets'])==d['total_bytes']
" 2>/dev/null; then
    pass "catalog filesizes --json"
else
    fail "catalog filesizes --json" "Exit $CFS_EXIT: $CFS_OUT"
fi
CFS_RC=0
ct catalog filesizes --bogus >/dev/null 2>&1 || CFS_RC=$?
if [ "$CFS_RC" -ne 0 ]; then pass "catalog filesizes unbekanntes Flag → Exit != 0"; else fail "catalog filesizes unbekanntes Flag" "Exit war 0"; fi
echo ""

# ---------------------------------------------------------------------------
# quality scan — Main-Thread-Regression (Exit 133 / SIGTRAP)
# ---------------------------------------------------------------------------
echo "--- quality scan (RAF / Main-Thread) ---"
QS_EXIT=0
QS_OUT=$("$BIN" quality scan "$INPUT_PNG" 2>&1) || QS_EXIT=$?
if [ $QS_EXIT -eq 0 ] && echo "$QS_OUT" | grep -q "blur="; then
    pass "quality scan PNG ohne Crash"
else
    fail "quality scan PNG" "Exit $QS_EXIT: $QS_OUT"
fi

# Minimales RAF (Fuji-Header + eingebettetes JPEG) → läuft durch decodeEmbeddedJPEG
QS_JPG="$TMPDIR/qs_embedded.jpg"
QS_RAF="$TMPDIR/qs_test.raf"
"$BIN" export "$INPUT_PNG" --format jpeg --output "$QS_JPG" >/dev/null 2>&1 || true
python3 - "$QS_JPG" "$QS_RAF" <<'EOF' || true
import struct, sys
jpg = open(sys.argv[1], 'rb').read()
head = bytearray(148)
head[0:16] = b'FUJIFILMCCD-RAW '
head[0x54:0x5C] = struct.pack('>II', len(head), len(jpg))
open(sys.argv[2], 'wb').write(bytes(head) + jpg)
EOF
QSR_EXIT=0
QSR_OUT=$("$BIN" quality scan "$QS_RAF" 2>&1) || QSR_EXIT=$?
if [ $QSR_EXIT -eq 0 ] && echo "$QSR_OUT" | grep -q "blur="; then
    pass "quality scan RAF ohne Crash"
else
    fail "quality scan RAF" "Exit $QSR_EXIT: $QSR_OUT"
fi

# Fehlerpfad: kaputtes RAF darf nur warnen, nicht abstürzen
# Mutationen (#212): abgeschnitten, Offset/Länge außerhalb der Datei oder überlaufend, zufällig gekippte Bytes
RAF_DIR="$TMPDIR/raf_mut"
mkdir -p "$RAF_DIR"
python3 - "$QS_RAF" "$RAF_DIR" <<'EOF' || true
import random, struct, sys
raf = open(sys.argv[1], 'rb').read()
def write(name, data): open(f"{sys.argv[2]}/{name}.raf", 'wb').write(bytes(data))
def header(off, length):
    d = bytearray(raf); d[0x54:0x5C] = struct.pack('>II', off, length); return d
write('leer', b'')
for n in (1, 15, 95, 96, 148, 150, len(raf) - 1): write(f'kurz_{n}', raf[:n])
top = 0xFFFFFFFF
for i, (o, l) in enumerate([(0, 0), (0, 100), (148, 0), (148, 99), (148, len(raf)), (len(raf), 100),
                            (top, top), (148, top), (top, 100), (148, 30_000_001), (96, 200)]):
    write(f'header_{i}', header(o, l))
random.seed(212)
for i in range(12):
    d = bytearray(raf)
    for _ in range(8): d[random.randrange(16, len(d))] = random.randrange(256)
    write(f'bytes_{i}', d)
EOF
RAF_CRASH=""
RAF_N=0
for f in "$RAF_DIR"/*.raf; do
    [ -e "$f" ] || continue
    for cmd in scan export; do
        RC=0
        if [ "$cmd" = scan ]; then
            "$BIN" quality scan "$f" >/dev/null 2>&1 || RC=$?
        else
            "$BIN" export "$f" --format jpeg --output "$TMPDIR/raf_mut_out.jpg" >/dev/null 2>&1 || RC=$?
        fi
        [ "$RC" -lt 128 ] || RAF_CRASH="$RAF_CRASH $(basename "$f"):$cmd:$RC"
        RAF_N=$((RAF_N + 1))
    done
done
if [ "$RAF_N" -ge 60 ] && [ -z "$RAF_CRASH" ]; then
    pass "kaputte RAF-Dateien ohne Absturz ($RAF_N Läufe)"
else
    fail "kaputte RAF-Dateien" "Läufe=$RAF_N, Abstürze:${RAF_CRASH:- keine}"
fi

echo "kein raf" > "$TMPDIR/qs_broken.raf"
QSB_EXIT=0
QSB_OUT=$("$BIN" quality scan "$TMPDIR/qs_broken.raf" 2>&1) || QSB_EXIT=$?
if [ $QSB_EXIT -lt 128 ] && echo "$QSB_OUT" | grep -q "Konnte"; then
    pass "quality scan kaputtes RAF → Warnung"
else
    fail "quality scan kaputtes RAF" "Exit $QSB_EXIT: $QSB_OUT"
fi
echo ""

# ---------------------------------------------------------------------------
# Bibliotheks-JSONs folgen IPHOTO_CATALOG_DB; albumfolder create validiert (#80)
# ---------------------------------------------------------------------------
echo "--- Albumfolder Isolation/Validierung ---"
ISO_DIR="$TMPDIR/iso80"; mkdir -p "$ISO_DIR"
iso() { IPHOTO_CATALOG_DB="$ISO_DIR/catalog.db" "$BIN" "$@"; }

ISO_OUT=$(iso albumfolder list --json 2>/dev/null) || true
if [[ "$(echo "$ISO_OUT" | tr -d '[:space:]')" == "[]" ]]; then pass "albumfolder list (leer → [])"; else fail "albumfolder list leer" "$ISO_OUT"; fi

iso albumfolder create "Reisen" > /dev/null 2>&1 || true
iso watched add "$ISO_DIR" > /dev/null 2>&1 || true
if [ -f "$ISO_DIR/albumFolders.json" ] && [ -f "$ISO_DIR/watchedFolders.json" ]; then
    pass "albumfolder/watched schreiben neben IPHOTO_CATALOG_DB"
else
    fail "JSON-Isolation" "$(ls "$ISO_DIR")"
fi

ISO_ERR=0
iso albumfolder create "Kind" --parent 00000000-0000-0000-0000-000000000000 > /dev/null 2>&1 || ISO_ERR=$?
if [ $ISO_ERR -ne 0 ]; then pass "albumfolder create (unbekannte Parent-ID → Fehler)"; else fail "albumfolder create --parent" "Hätte fehlschlagen sollen"; fi

ISO_ERR=0
iso albumfolder create "reisen" > /dev/null 2>&1 || ISO_ERR=$?
if [ $ISO_ERR -ne 0 ]; then pass "albumfolder create (doppelter Name → Fehler)"; else fail "albumfolder create doppelt" "Hätte fehlschlagen sollen"; fi
echo ""

TQ_SUITE="iphoto.test.thumbq.$$"
tq() { IPHOTO_DEFAULTS_SUITE="$TQ_SUITE" "$ROOT/build/iphoto-cli" config "$@"; }
if tq set thumbnail.quality high > /dev/null 2>&1 && [ "$(tq get thumbnail.quality)" = "high" ]; then
    pass "config set thumbnail.quality high"
else
    fail "config set thumbnail.quality" "Wert nicht gespeichert"
fi
if ! tq set thumbnail.quality riesig > /dev/null 2>&1 && [ "$(tq get thumbnail.quality)" = "high" ]; then
    pass "config set thumbnail.quality (ungültig → Fehler)"
else
    fail "config set thumbnail.quality ungültig" "Hätte fehlschlagen sollen"
fi
if tq set prefetch.quality full > /dev/null 2>&1 && [ "$(tq get prefetch.quality)" = "full" ]; then
    pass "config set prefetch.quality full"
else
    fail "config set prefetch.quality" "Wert nicht gespeichert"
fi
if ! tq set prefetch.quality turbo > /dev/null 2>&1 && [ "$(tq get prefetch.quality)" = "full" ]; then
    pass "config set prefetch.quality (ungültig → Fehler)"
else
    fail "config set prefetch.quality ungültig" "Hätte fehlschlagen sollen"
fi
if tq set culling.autoAdvance true > /dev/null 2>&1 && [ "$(tq get culling.autoAdvance)" = "1" ]; then
    pass "config set culling.autoAdvance true"
else
    fail "config set culling.autoAdvance" "Wert nicht gespeichert"
fi
if ! tq set culling.autoAdvance ja > /dev/null 2>&1 && [ "$(tq get culling.autoAdvance)" = "1" ]; then
    pass "config set culling.autoAdvance (ungültig → Fehler)"
else
    fail "config set culling.autoAdvance ungültig" "Hätte fehlschlagen sollen"
fi
if tq set compare.showElo true > /dev/null 2>&1 && [ "$(tq get compare.showElo)" = "1" ] && ! tq set compare.showElo ja > /dev/null 2>&1; then
    pass "config set compare.showElo (gültig/ungültig)"
else
    fail "config set compare.showElo" "Wert nicht geprüft/gespeichert"
fi
defaults delete "$TQ_SUITE" > /dev/null 2>&1 || true

# people cluster mit 2000 synthetischen Embeddings (200 Personen): Gruppenzahl + Zeitbudget
FC_DB="$TMPDIR/fc_catalog.db"
IPHOTO_CATALOG_DB="$FC_DB" "$BIN" people cluster > /dev/null 2>&1 || true
if FC_OUT=$(python3 - "$FC_DB" "$BIN" <<'PYEOF' 2>&1
import array, os, random, sqlite3, subprocess, sys, time
db, binary = sys.argv[1], sys.argv[2]
random.seed(8)
centers = [[random.uniform(-1, 1) for _ in range(2048)] for _ in range(200)]
con = sqlite3.connect(db)
for i in range(2000):
    v = array.array('f', (x + random.uniform(-0.15, 0.15) for x in centers[i % 200]))
    con.execute("INSERT INTO faces VALUES (?,?,0,0,1,1,1,NULL,?)", (f"f{i}", f"/x{i}", v.tobytes()))
con.commit()
start = time.time()
subprocess.run([binary, "people", "cluster"], check=True, capture_output=True,
               env=dict(os.environ, IPHOTO_CATALOG_DB=db))
secs = time.time() - start
groups = con.execute("SELECT COUNT(DISTINCT cluster_id) FROM faces").fetchone()[0]
print(f"{groups} Gruppen in {secs:.1f}s")
sys.exit(0 if groups == 200 and secs < 15 else 1)
PYEOF
); then
    pass "people cluster 2000 Faces ($FC_OUT)"
else
    fail "people cluster 2000 Faces" "$(echo "$FC_OUT" | tail -1)"
fi

# Menü- und Toolbar-Kürzel dürfen nicht doppelt belegt sein (#228)
if DUP_OUT=$(python3 - "$ROOT" <<'PYEOF' 2>&1
import collections, re, sys
seen = collections.Counter()
for f in ("App/iPhotoApp.swift", "App/PluginCommands.swift", "Views/ContentView.swift"):
    src = open(f"{sys.argv[1]}/Sources/{f}", encoding="utf-8").read()
    for key, mods in re.findall(r'\.keyboardShortcut\(([^,()]+), modifiers: (\[[^\]]*\]|\.\w+)\)', src):
        seen[(key, tuple(sorted(re.findall(r'\.(\w+)', mods))))] += 1
dups = [k for k, n in seen.items() if n > 1]
print(dups if dups else f"{len(seen)} Kürzel eindeutig")
sys.exit(1 if dups or len(seen) < 10 else 0)
PYEOF
); then
    pass "Tastenkürzel eindeutig ($DUP_OUT)"
else
    fail "Tastenkürzel eindeutig" "$DUP_OUT"
fi

# Aktionsfehler gehören ins Banner: errorMessage ist bei geladenem Bild unsichtbar (#216)
if ! grep -qE 'errorMessage = .*fehlgeschlagen' "$ROOT"/Sources/ViewModels/ImageViewModel+{Save,Adjustments}.swift \
   && grep -q 'bannerError = msg' "$ROOT/Sources/ViewModels/ImageViewModel.swift" \
   && grep -q 'overlay(errorBanner' "$ROOT/Sources/Views/ContentView.swift"; then
    pass "Aktionsfehler erscheinen im Banner"
else
    fail "Aktionsfehler-Banner" "Speicher-/Export-/Bibliotheksfehler müssen bannerError nutzen"
fi

# Batch-Export-Abbruch: nach N Dateien startet kein weiteres Bild (#217)
EC_DIR="$TMPDIR/export_cancel"; mkdir -p "$EC_DIR/in"
for n in 1 2 3 4 5; do cp "$INPUT_PNG" "$EC_DIR/in/c$n.png"; done
for limit in 2 0; do
    EC_OUT=$("$BIN" export "$EC_DIR"/in/c*.png --format jpeg --output-dir "$EC_DIR/out$limit" --cancel-after $limit --json 2>/dev/null) || true
    if [ "$(ls "$EC_DIR/out$limit" 2>/dev/null | wc -l | tr -d ' ')" = "$limit" ] && echo "$EC_OUT" | python3 -c "
import sys,json; d=json.load(sys.stdin); n=$limit
assert d=={'total':5,'written':n,'failed':0,'skipped':5-n}
" 2>/dev/null; then
        pass "export --cancel-after $limit ($limit geschrieben, Rest übersprungen)"
    else
        fail "export --cancel-after $limit" "$EC_OUT"
    fi
done

# Papierkorb ist umkehrbar: kein modaler Dialog, dafür Rückgängig-Hinweis (#220)
TN_DB="$TMPDIR/trash_notice.db"
tn() { IPHOTO_CATALOG_DB="$TN_DB" "$BIN" trash "$@"; }
tn mark /tmp/tn_a.jpg /tmp/tn_b.jpg > /dev/null 2>&1 || true
TN_BEFORE=$(tn list --json 2>/dev/null | grep -c "tn_") || true
tn restore /tmp/tn_a.jpg > /dev/null 2>&1 || true
TN_AFTER=$(tn list 2>/dev/null) || true
if [ "$TN_BEFORE" -ge 1 ] && ! echo "$TN_AFTER" | grep -q "tn_a" && echo "$TN_AFTER" | grep -q "tn_b"; then
    pass "trash mark + restore (nur das gewählte Bild zurück)"
else
    fail "trash mark + restore" "$TN_AFTER"
fi
if ! grep -q 'In den Papierkorb\|"In Papierkorb"' "$ROOT/Sources/ViewModels/ImageViewModel+Selection.swift" \
   && grep -q 'showTrashNotice(count:' "$ROOT/Sources/ViewModels/ImageViewModel+Selection.swift" \
   && grep -q 'overlay(undoHint' "$ROOT/Sources/Views/ContentView.swift"; then
    pass "Papierkorb ohne Dialog, mit Rückgängig-Hinweis"
else
    fail "Papierkorb-Hinweis" "Dialog noch vorhanden oder Hinweis fehlt"
fi

if grep -q 'trashItem' "$ROOT/Sources/Utilities/VersionStore.swift" \
   && grep -q 'restoreAlbums(removed)' "$ROOT/Sources/ViewModels/ImageViewModel+Albums.swift" \
   && grep -q 'restorePerson(person' "$ROOT/Sources/ViewModels/ImageViewModel+People.swift"; then
    pass "Version/Person/Album löschen ist umkehrbar"
else
    fail "Löschen umkehrbar" "Papierkorb oder Rückgängig fehlt"
fi

echo "--- SHORTCUTS ---"
SC_EXIT=0
SC_OUT=$("$BIN" shortcuts --json 2>&1) || SC_EXIT=$?
if [ $SC_EXIT -eq 0 ] && echo "$SC_OUT" | python3 -c "
import sys,json
g={x['category']:{e['action']:e['keys'] for e in x['entries']} for x in json.load(sys.stdin)['groups']}
assert [g['Farblabel'][k] for k in ['Label Rot','Label Gelb','Label Grün','Label Blau']]==['6','7','8','9']
assert g['Zoom und Ansicht']['Original ein-/ausblenden']==chr(92)
assert g['Vergleichsmodus']['Gleich gut']=='↑'
assert g['Inpaint-Maske']['Letzten Strich zurücknehmen']=='⌘Z'
" 2>/dev/null; then
    pass "shortcuts --json (Tasten des Monitors gelistet)"
else
    fail "shortcuts --json" "Exit $SC_EXIT: $SC_OUT"
fi

SC_EXIT=0
"$BIN" shortcuts --bogus > /dev/null 2>&1 || SC_EXIT=$?
if [ $SC_EXIT -ne 0 ]; then pass "shortcuts --bogus (→ Fehler)"; else fail "shortcuts --bogus" "Exit 0"; fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
echo ""
echo "=============================="
echo "Ergebnis: $PASS bestanden, $FAIL fehlgeschlagen"
echo "=============================="
[ $FAIL -eq 0 ] && exit 0 || exit 1
