#!/bin/bash
# Einzige Liste aller Test-Suites. Setzt ./build.sh voraus.
#   ./Tests/run_all.sh         Pflicht-Suites (wie in der CI)
#   ./Tests/run_all.sh --full  zusätzlich Skalierung, Benchmarks, CLI-Latenz und Inpaint
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export PATH="$HOME/.cargo/bin:$PATH"

[ -x build/iphoto-cli ] || { echo "Fehler: build/iphoto-cli fehlt. Zuerst ./build.sh ausführen."; exit 1; }

SUITES="rust run_stacking run_catalog run_adjustments run_librarystore test_formats run_viewsmoke run_plugins run_cli"
OPTIONAL="test_faces"   # meldet nur, blockiert nicht
case "${1:-}" in
    "") ;;
    --full) SUITES="$SUITES run_library run_bench run_perf run_inpaint" ;;
    *) echo "Verwendung: $0 [--full]"; exit 2 ;;
esac

RESULTS=""
FAILED=0
run_suite() { # <name> <pflicht 0|1>
    local start=$SECONDS rc=0 label=PASS
    echo ""
    echo "######## $1"
    if [ "$1" = rust ]; then
        (cd Rust && cargo test --release) || rc=$?
    else
        bash "Tests/$1.sh" || rc=$?
    fi
    if [ $rc -ne 0 ]; then
        if [ "$2" -eq 1 ]; then label=FAIL; FAILED=1; else label=WARN; fi
    fi
    RESULTS="$RESULTS$label  $1 ($((SECONDS - start)) s)
"
}

for s in $SUITES; do run_suite "$s" 1; done
for s in $OPTIONAL; do run_suite "$s" 0; done

echo ""
echo "======== Übersicht"
printf '%s' "$RESULTS"
exit $FAILED
