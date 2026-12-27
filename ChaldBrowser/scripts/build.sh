#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPOT_TOOLS="${DEPOT_TOOLS:-$ROOT/depot_tools}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
BUILD_TYPE="${BUILD_TYPE:-Release}"
JOBS="${JOBS:-$(nproc)}"

export PATH="$DEPOT_TOOLS:$PATH"
cd "$CHROMIUM_SRC"

if [[ ! -f build/install-build-deps.sh ]]; then
  echo "Chromium source is missing. Run scripts/bootstrap.sh first." >&2
  exit 1
fi

# Installs system packages; on Linux this may require sudo.
if [[ "${SKIP_BUILD_DEPS:-0}" != "1" ]]; then
  sudo ./build/install-build-deps.sh
fi

mkdir -p "out/Chald${BUILD_TYPE}"
cat > "out/Chald${BUILD_TYPE}/args.gn" <<EOF
is_debug = $([[ "$BUILD_TYPE" == "Debug" ]] && echo true || echo false)
is_component_build = false
is_official_build = false
symbol_level = 1
enable_nacl = false
EOF

gn gen "out/Chald${BUILD_TYPE}"
autoninja -C "out/Chald${BUILD_TYPE}" -j"$JOBS" chrome

echo "Build complete: $CHROMIUM_SRC/out/Chald${BUILD_TYPE}/chrome"
