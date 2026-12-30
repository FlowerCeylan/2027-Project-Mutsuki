#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
OUT_LOVE="$DIST_DIR/mutsuki.love"

mkdir -p "$DIST_DIR"
rm -f "$OUT_LOVE"

cd "$ROOT_DIR"
zip -9 -r "$OUT_LOVE" \
  conf.lua \
  main.lua \
  lib \
  src \
  assets \
  -x '*/.DS_Store' '*/__pycache__/*' '*.pyc' 'lib/*/README.md' >/dev/null

ls -lh "$OUT_LOVE"
