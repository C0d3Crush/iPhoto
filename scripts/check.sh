#!/bin/bash
# Schnelle Prüfung ohne Build: Syntax, Lint und typische Projektfehler.
# Läuft lokal, im Claude-Stop-Hook und in der CI. Fehlende Werkzeuge werden übersprungen,
# mit --strict (CI) zählen sie als Fehler.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
export PATH="$HOME/.cargo/bin:$PATH"

STRICT=0
[ "${1:-}" = "--strict" ] && STRICT=1
FAIL=0

run() { # <name> <befehl…>
    local name="$1" out
    shift
    if out=$("$@" 2>&1); then
        echo "  OK    $name"
    else
        echo "  FAIL  $name"
        printf '%s\n' "$out" | tail -n 40 | sed 's/^/        /'
        FAIL=1
    fi
}

skip() { # <name> <werkzeug>
    if [ $STRICT -eq 1 ]; then
        echo "  FAIL  $1 ($2 fehlt)"
        FAIL=1
    else
        echo "  SKIP  $1 ($2 fehlt)"
    fi
}

conflict_markers() { ! git grep -nE '^(<<<<<<<|>>>>>>>) ' -- . ':!CHANGELOG.md'; }

# -parse prüft nur die Syntax, keine Typen: Sekunden statt Minuten und ohne macOS-SDK.
# Code auf oberster Ebene ist nur in einer main.swift pro Aufruf erlaubt, deshalb laufen die einzeln.
swift_syntax() {
    local files=() f rc=0
    while IFS= read -r f; do
        [ -f "$f" ] || continue
        if [ "$(basename "$f")" = main.swift ]; then
            swiftc -frontend -parse "$f" || rc=1
        else
            files+=("$f")
        fi
    done < <(git ls-files -co --exclude-standard '*.swift')
    swiftc -frontend -parse "${files[@]}" || rc=1
    return $rc
}

shell_syntax() {
    local f rc=0
    while IFS= read -r f; do
        [ ! -f "$f" ] || bash -n "$f" || rc=1
    done < <(git ls-files -co --exclude-standard '*.sh')
    return $rc
}

shell_lint() {
    local files=()
    while IFS= read -r f; do [ -f "$f" ] && files+=("$f"); done < <(git ls-files -co --exclude-standard '*.sh')
    shellcheck -S warning "${files[@]}"
}

# Jede CLI-Datei muss in build.sh stehen, sonst fehlt der Befehl im Binary.
cli_sources() {
    local f rc=0
    for f in Sources/CLI/*.swift; do
        grep -qF "$f" build.sh || { echo "$f fehlt in build.sh (CLI_SOURCES)"; rc=1; }
    done
    for f in $(grep -oE 'Sources/[A-Za-z0-9_+/]+\.swift' build.sh); do
        [ -f "$f" ] || { echo "build.sh nennt $f, die Datei gibt es nicht"; rc=1; }
    done
    return $rc
}

version_sync() {
    local plist build log
    plist=$(sed -n '/CFBundleShortVersionString/{n;s/.*<string>\(.*\)<\/string>.*/\1/p;}' Resources/Info.plist)
    build=$(sed -n '/CFBundleVersion/{n;s/.*<string>\(.*\)<\/string>.*/\1/p;}' Resources/Info.plist)
    log=$(sed -n 's/^## \([0-9][0-9.]*\).*/\1/p' CHANGELOG.md | head -n 1)
    [ "$plist" = "$build" ] && [ "$plist" = "$log" ] && return 0
    echo "Info.plist: $plist / $build, oberster CHANGELOG-Eintrag: $log"
    return 1
}

echo "==> Schnellprüfung"
run "keine Konfliktmarker" conflict_markers
run "Version in Info.plist = CHANGELOG" version_sync
run "CLI-Dateien in build.sh" cli_sources
run "Shell-Syntax" shell_syntax

if command -v shellcheck >/dev/null 2>&1; then run "ShellCheck" shell_lint; else skip "ShellCheck" shellcheck; fi

if command -v swiftc >/dev/null 2>&1; then
    run "Swift-Syntax" swift_syntax
else
    skip "Swift-Syntax" swiftc
fi

if command -v cargo >/dev/null 2>&1; then
    run "cargo fmt" cargo fmt --manifest-path Rust/Cargo.toml --all --check
    run "cargo clippy" cargo clippy --manifest-path Rust/Cargo.toml --release --all-targets --quiet -- -D warnings
else
    skip "Rust" cargo
fi

[ $FAIL -eq 0 ] && echo "Alles in Ordnung." || echo "Prüfung fehlgeschlagen."
exit $FAIL
