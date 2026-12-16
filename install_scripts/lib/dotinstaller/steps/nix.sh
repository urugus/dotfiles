#!/usr/bin/env bash

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/utilfuncs.sh"

if command -v nix >/dev/null 2>&1; then
  exit 0
fi

print_info "Installing Nix (multi-user)..."
run_installer sh https://releases.nixos.org/nix/nix-2.36.1/install \
  70747cfedea7aa9306e0aed7344736d95602c7c85578a2d4b5f23e9a3f1bcd36 --daemon
nix --version
