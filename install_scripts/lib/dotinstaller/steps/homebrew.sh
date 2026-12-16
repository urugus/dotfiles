#!/usr/bin/env bash

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/utilfuncs.sh"

if [[ -x /opt/homebrew/bin/brew ]]; then
  exit 0
fi

print_info "Installing Homebrew..."
run_installer /bin/bash https://raw.githubusercontent.com/Homebrew/install/6d5e2670d07961e7985d2079a2f0a484420f3c38/install.sh \
  dfd5145fe2aa5956a600e35848765273f5798ce6def01bd08ecec088a1268d91
/opt/homebrew/bin/brew --version
