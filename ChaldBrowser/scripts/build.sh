#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPOT_TOOLS="${DEPOT_TOOLS:-$ROOT/depot_tools}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
JOBS="${JOBS:-2}"
export PATH="$DEPOT_TOOLS:$PATH"
cd "$CHROMIUM_SRC"
if [[ ! -f build/install-build-deps.sh ]]; then echo "Chromium source is missing. Run scripts/bootstrap.sh first." >&2; exit 1; fi
if [[ "${SKIP_BUILD_DEPS:-0}" != "1" ]]; then sudo ./build/install-build-deps.sh; fi
OUT="out/Chald${BUILD_TYPE}"
mkdir -p "$OUT"
cat > "$OUT/args.gn" <<'EOF'
is_debug = false
is_component_build = false
is_official_build = false
symbol_level = 0
blink_symbol_level = 0
v8_symbol_level = 0
enable_nacl = false
enable_printing = false
enable_pdf = false
proprietary_codecs = false
ffmpeg_branding = "Chromium"
EOF
gn gen "$OUT"
autoninja -C "$OUT" -j"$JOBS" chrome
echo "Build complete: $CHROMIUM_SRC/$OUT/chrome"
