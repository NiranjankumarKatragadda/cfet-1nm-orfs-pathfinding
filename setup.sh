#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORFS_DIR="${1:-${ORFS_DIR:-$HOME/eda/all_free_pdks/pdks/orfs}}"
MODE="${SETUP_MODE:-link}" # link | copy

if [ ! -d "$ORFS_DIR/flow" ]; then
  echo "Error: ORFS flow directory not found at '$ORFS_DIR/flow'." >&2
  echo "Usage: ./setup.sh [/path/to/OpenROAD-flow-scripts]" >&2
  exit 1
fi

install_asset() {
  local src="$1"
  local dst="$2"

  if [ ! -e "$src" ]; then
    echo "Error: Missing source path '$src'" >&2
    exit 1
  fi

  mkdir -p "$(dirname "$dst")"

  if [ -L "$dst" ] || [ -e "$dst" ]; then
    rm -rf "$dst"
  fi

  if [ "$MODE" = "copy" ]; then
    cp -r "$src" "$dst"
  else
    ln -s "$src" "$dst"
  fi
}

install_asset "$REPO_DIR/platforms/cfet_1nm" "$ORFS_DIR/flow/platforms/cfet_1nm"
install_asset "$REPO_DIR/designs/cfet_1nm/ibex" "$ORFS_DIR/flow/designs/cfet_1nm/ibex"

echo "Installed cfet_1nm platform and ibex design ($MODE) into: $ORFS_DIR/flow"
echo "Run with: cd \"$ORFS_DIR/flow\" && make DESIGN_CONFIG=designs/cfet_1nm/ibex/config.mk"
