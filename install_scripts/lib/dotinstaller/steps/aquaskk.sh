#!/usr/bin/env bash

# Symlink AquaSKK shareable config into ~/Library/Application Support/AquaSKK/.
# The personal learned dictionary (skk-jisyo.utf8 / ~/.skk-jisyo) stays outside
# the repo for privacy.

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

if ! is_macos; then
  print_info "skipping aquaskk (macOS only)"
  exit 0
fi

REPO_DIR="$REPO/.config/skk/aquaskk"
TARGET_DIR="$HOME/Library/Application Support/AquaSKK"

FILES=(
  "keymap.conf"
  "BlacklistApps.plist"
  "DictionarySet.plist"
)

run() {
  if [[ ! -d "$REPO_DIR" ]]; then
    print_error "repo dir not found: $REPO_DIR"
    return 1
  fi
  if [[ ! -s /run/current-system/sw/share/skk/SKK-JISYO.L ]]; then
    print_error "Missing SKK dictionaries in the active nix-darwin system"
    return 1
  fi
  mkdir -p "$TARGET_DIR"
  local f
  for f in "${FILES[@]}"; do
    link_one "$REPO_DIR/$f" "$TARGET_DIR/$f"
  done
  for f in /run/current-system/sw/share/skk/SKK-JISYO.*; do
    link_one "$f" "$TARGET_DIR/${f##*/}"
  done
}

run "$@"
