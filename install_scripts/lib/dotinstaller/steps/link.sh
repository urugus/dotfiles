#!/usr/bin/env bash

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

run() {
  require_repo
  check_legacy_config
  local src dest
  while IFS=$'\t' read -r src dest; do
    link_one "$src" "$dest"
  done < <(link_targets)
}

run "$@"
