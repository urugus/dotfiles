#!/usr/bin/env bash

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/links.sh"

nix --extra-experimental-features 'nix-command flakes' flake update --flake "path:$REPO/nix"
