#!/usr/bin/env bash

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"

is_macos || exit 0

# Input sources are enabled by the user. Never replace their input history.
settings=$(jq -er '
  (.global | to_entries[] | ["-g", .key, .value]),
  (.com.apple.dock | to_entries[] | ["com.apple.dock", .key, .value]),
  ["-g", "com.apple.trackpad.scaling", .com.apple.trackpad.scaling]
  | @tsv
' "$LIB_DIR/mac_defaults.json")

while IFS=$'\t' read -r domain key value; do
  case "$value" in
    true|false) type=-bool ;;
    ''|*[!0-9]*) type=-string ;;
    *) type=-int ;;
  esac
  defaults write "$domain" "$key" "$type" "$value"
done <<< "$settings"

killall Dock || true
