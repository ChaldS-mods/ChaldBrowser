#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEPOT_TOOLS="${DEPOT_TOOLS:-$ROOT/depot_tools}"
CHROMIUM_SRC="${CHROMIUM_SRC:-$ROOT/chromium/src}"
REVISION="${CHROMIUM_REVISION:-main}"

if ! command -v git >/dev/null || ! command -v python3 >/dev/null; then
  echo "git and python3 are required." >&2
  exit 1
fi

if [[ ! -d "$DEPOT_TOOLS/.git" ]]; then
  git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS"
else
  git -C "$DEPOT_TOOLS" pull --ff-only
fi

export PATH="$DEPOT_TOOLS:$PATH"
mkdir -p "$(dirname "$CHROMIUM_SRC")"
cd "$(dirname "$CHROMIUM_SRC")"

if [[ ! -d "$CHROMIUM_SRC/.git" ]]; then
  fetch --nohooks chromium
fi

cd "$CHROMIUM_SRC"
git fetch origin "$REVISION"
git checkout FETCH_HEAD

# Sync all Chromium dependencies. This step downloads many gigabytes.
gclient sync -D
gclient runhooks

echo "Chromium source prepared at: $CHROMIUM_SRC"
