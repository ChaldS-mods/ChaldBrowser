#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
OUT="$CHROMIUM_SRC/out/Chald${BUILD_TYPE}"
DEST="$ROOT/artifacts/ChaldBrowser-linux-x64"

if [[ ! -x "$OUT/chrome" ]]; then
  echo "Built Chromium executable not found: $OUT/chrome" >&2
  echo "Run scripts/build.sh first." >&2
  exit 1
fi

rm -rf "$DEST"
mkdir -p "$DEST"
cp -a "$OUT/." "$DEST/"
mkdir -p "$ROOT/artifacts"
tar -C "$ROOT/artifacts" -czf "$ROOT/artifacts/ChaldBrowser-linux-x64.tar.gz" "ChaldBrowser-linux-x64"
echo "Package created: $ROOT/artifacts/ChaldBrowser-linux-x64.tar.gz"
