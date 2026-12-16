#!/usr/bin/env bash

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/links.sh"

target=mac
if [[ "${DOTINSTALLER_PROFILE:-full}" != full ]]; then
  target+="-$DOTINSTALLER_PROFILE"
fi
if [[ "$1" == update ]]; then
  target+="-update"
fi

# Use the same locked nix-darwin on first install and subsequent switches.
flake="path:$REPO/nix"
rebuild=$(nix --extra-experimental-features 'nix-command flakes' build \
  --no-update-lock-file --no-link --print-out-paths "$flake#darwin-rebuild")
# sudo supplies SUDO_USER for system.primaryUser.
sudo -H "$rebuild/bin/darwin-rebuild" switch --flake "$flake#$target" --impure --no-update-lock-file
