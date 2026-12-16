#!/usr/bin/env bash

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

fail() {
  print_error "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null || fail "Missing $1. Install the prerequisites listed in README.md."
}

(( EUID != 0 )) || fail "Run setup.sh as your login user without sudo."
if is_macos; then
  xcode-select -p >/dev/null 2>&1 || fail "Run xcode-select --install and wait for it to finish."
  require_command sudo
  if [[ "$1" == update && "${DOTINSTALLER_PROFILE:-full}" != minimal && ! -x /opt/homebrew/bin/brew ]]; then
    fail "Homebrew is missing. Run ./setup.sh --install first."
  fi
fi
require_command git
require_repo
check_legacy_config
[[ -f "$REPO/nix/flake.lock" ]] || fail "Missing nix/flake.lock. Restore it from Git before continuing."

if [[ "$1" == update ]]; then
  command -v nix >/dev/null || fail "Nix is missing. Run ./setup.sh --install first."
  exit 0
fi

require_command curl
require_command tar
if is_macos; then
  require_command shasum
elif ! command -v nix >/dev/null; then
  require_command sudo
  require_command xz
  require_command sha256sum
  [[ -d /run/systemd/system ]] || fail "Automatic multi-user Nix installation needs systemd. Install Nix first on this host."
fi
