#!/usr/bin/env bash

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

run() {
  local shared="$HOME/.config/git/gitconfig_shared"
  if [[ ! -f "$shared" || ! "$shared" -ef "$REPO/.config/git/gitconfig_shared" ]]; then
    print_warning "skip git include: $shared does not point to this checkout"
    return 0
  fi
  if ! git config --global --get-all include.path | grep -Fxq "$shared"; then
    git config --global --add include.path "$shared"
  fi
  print_success "git include.path → $shared"
}

run "$@"
