#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
OUT="$CHROMIUM_SRC/out/Chald$BUILD_TYPE"
DEST="$ROOT/artifacts/ChaldBrowser-linux-x64"
if [[ ! -x "$OUT/chrome" ]]; then echo "Built Chromium executable not found: $OUT/chrome" >&2; exit 1; fi
rm -rf "$DEST"
mkdir -p "$DEST" "$ROOT/artifacts"
cp -a "$OUT/chrome" "$DEST/"
for file in chrome_crashpad_handler chrome_sandbox icudtl.dat v8_context_snapshot.bin snapshot_blob.bin resources.pak chrome_100_percent.pak chrome_200_percent.pak libEGL.so libGLESv2.so libvk_swiftshader.so vk_swiftshader_icd.json; do
  [[ ! -e "$OUT/$file" ]] || cp -a "$OUT/$file" "$DEST/"
done
find "$OUT" -maxdepth 1 \( -type f -o -type l \) -name '*.so*' -exec cp -a {} "$DEST/" \;
for dir in locales resources MEIPreload; do [[ ! -d "$OUT/$dir" ]] || cp -a "$OUT/$dir" "$DEST/"; done
if [[ ! -f "$DEST/resources.pak" || ! -d "$DEST/locales" ]]; then echo "Expected Chromium runtime resources are missing from $OUT." >&2; exit 1; fi
tar -C "$ROOT/artifacts" -czf "$ROOT/artifacts/ChaldBrowser-linux-x64.tar.gz" "ChaldBrowser-linux-x64"
du -h "$ROOT/artifacts/ChaldBrowser-linux-x64.tar.gz"
echo "Package created: $ROOT/artifacts/ChaldBrowser-linux-x64.tar.gz"
