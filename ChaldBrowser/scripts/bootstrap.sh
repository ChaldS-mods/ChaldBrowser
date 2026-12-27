#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPOT_TOOLS="${DEPOT_TOOLS:-$ROOT/depot_tools}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
REVISION="${CHROMIUM_REVISION:-main}"
for tool in git python3; do command -v "$tool" >/dev/null || { echo "$tool is required." >&2; exit 1; }; done
if [[ ! -d "$DEPOT_TOOLS/.git" ]]; then
  git clone --depth=1 https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS"
else
  git -C "$DEPOT_TOOLS" fetch --depth=1 origin
  git -C "$DEPOT_TOOLS" reset --hard FETCH_HEAD
fi
export PATH="$DEPOT_TOOLS:$PATH"
export DEPOT_TOOLS_UPDATE=0
mkdir -p "$(dirname "$CHROMIUM_SRC")"
cd "$(dirname "$CHROMIUM_SRC")"
if [[ ! -d "$CHROMIUM_SRC/.git" ]]; then fetch --nohooks --no-history chromium; fi
cd "$CHROMIUM_SRC"
git fetch --depth=1 origin "$REVISION"
git checkout --detach FETCH_HEAD
gclient sync --no-history --nohooks -D
gclient runhooks
echo "Chromium source prepared at: $CHROMIUM_SRC"
