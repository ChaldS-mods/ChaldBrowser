#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPOT_TOOLS="${DEPOT_TOOLS:-$ROOT/depot_tools}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
REVISION="${CHROMIUM_REVISION:-main}"

for tool in git python3; do
  command -v "$tool" >/dev/null || {
    echo "$tool is required." >&2
    exit 1
  }
done

if [[ ! -d "$DEPOT_TOOLS/.git" ]]; then
  git clone --depth=1 https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS"
else
  git -C "$DEPOT_TOOLS" fetch --depth=1 origin
  git -C "$DEPOT_TOOLS" reset --hard FETCH_HEAD
fi

# depot_tools must bootstrap its managed Python/CIPD tools before gclient,
# gn, ninja, or autoninja wrappers are used. Do not set DEPOT_TOOLS_UPDATE=0
# before this initialization: that can leave python3_bin_reldir.txt absent.
export PATH="$DEPOT_TOOLS:$PATH"
unset DEPOT_TOOLS_UPDATE || true

if [[ -x "$DEPOT_TOOLS/ensure_bootstrap" ]]; then
  "$DEPOT_TOOLS/ensure_bootstrap"
elif [[ -x "$DEPOT_TOOLS/update_depot_tools" ]]; then
  "$DEPOT_TOOLS/update_depot_tools"
else
  echo "No depot_tools bootstrap entry point found." >&2
  ls -la "$DEPOT_TOOLS" >&2
  exit 1
fi

if [[ ! -s "$DEPOT_TOOLS/python3_bin_reldir.txt" ]]; then
  echo "depot_tools bootstrap did not create python3_bin_reldir.txt." >&2
  exit 1
fi

# Freeze automatic self-updates only after successful bootstrap.
export DEPOT_TOOLS_UPDATE=0

mkdir -p "$(dirname "$CHROMIUM_SRC")"
cd "$(dirname "$CHROMIUM_SRC")"
if [[ ! -d "$CHROMIUM_SRC/.git" ]]; then
  fetch --nohooks --no-history chromium
fi

cd "$CHROMIUM_SRC"
git fetch --depth=1 origin "$REVISION"
git checkout --detach FETCH_HEAD

gclient sync --no-history --nohooks -D
gclient runhooks

echo "Chromium source prepared at: $CHROMIUM_SRC"
