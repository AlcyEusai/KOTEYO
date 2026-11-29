#!/usr/bin/env bash
# KOTEYO - vérification qualité (macOS / Linux) : analyze + test, rapport dans check-report.log
set -u
report="check-report.log"
command -v flutter >/dev/null || { echo "Flutter est introuvable dans le PATH." >&2; exit 2; }

{
  echo "=== KOTEYO check - $(date -u +%FT%TZ) ==="
  git rev-parse --abbrev-ref HEAD 2>/dev/null; git rev-parse --short HEAD 2>/dev/null
  flutter --version
  echo; echo "--- flutter pub get ---";  flutter pub get;  pub=$?
  echo; echo "--- flutter analyze ---";  flutter analyze;  analyze=$?
  echo; echo "--- flutter test ---";     flutter test;     test=$?
  echo; echo "Résultat : pub get=$pub analyze=$analyze test=$test (0 = succès)"
  [ $((pub + analyze + test)) -eq 0 ]
} 2>&1 | tee "$report"
exit "${PIPESTATUS[0]}"
