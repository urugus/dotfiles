#!/usr/bin/env bash

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)/utilfuncs.sh"

run() {
  local shared="$HOME/.config/git/gitconfig_shared"
  if [[ ! -f "$shared" ]]; then
    print_warning "skip git include: $shared is missing"
    return 0
  fi
  if ! git config --global --get-all include.path | grep -Fxq "$shared"; then
    git config --global --add include.path "$shared"
  fi
  print_success "git include.path → $shared"
}

run "$@"
