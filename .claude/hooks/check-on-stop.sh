#!/bin/bash
# Stop-Hook: Claude soll nicht mit kaputter Syntax oder Lint-Fehlern aufhören.
# Meldet höchstens einmal pro Runde und nur, wenn prüfbare Dateien geändert sind.
input=$(cat)
case "$input" in *'"stop_hook_active":true'* | *'"stop_hook_active": true'*) exit 0 ;; esac
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
git status --porcelain -- '*.swift' '*.rs' '*.sh' '*.toml' Resources/Info.plist CHANGELOG.md 2>/dev/null | grep -q . || exit 0
if ! out=$(./scripts/check.sh 2>&1); then
    printf 'scripts/check.sh schlägt fehl. Bitte beheben oder begründen, warum es nicht an deiner Änderung liegt:\n%s\n' "$out" >&2
    exit 2
fi
