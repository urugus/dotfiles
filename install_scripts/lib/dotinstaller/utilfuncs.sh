#!/bin/bash

export DOTFILES_PROFILE="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles/dotfiles"

function print_default() {
  echo -e "$*"
}

function print_info() {
  echo -e "\e[1;36m$*\e[m" # cyan
}

function print_success() {
  echo -e "\e[1;32m$*\e[m" # green
}

function print_warning() {
  echo -e "\e[1;33m$*\e[m" # yellow
}

function print_error() {
  echo -e "\e[1;31m$*\e[m" # red
}

# macOS環境かどうかをチェックする関数
is_macos() {
  [[ "$(uname)" == "Darwin" ]]
}

# Linux環境かどうかをチェックする関数
is_linux() {
  [[ "$(uname)" == "Linux" ]]
}

# 現在のOS名（pipelineの分岐用）: macos / linux / unknown
current_os() {
  if is_macos; then
    echo "macos"
  elif is_linux; then
    echo "linux"
  else
    echo "unknown"
  fi
}

# Run only a pinned, verified installer. Keep the EXIT trap in this subshell.
run_installer() (
  local shell="$1" url="$2" sha256="$3" digest
  shift 3
  script=$(mktemp "${TMPDIR:-/tmp}/dotinstaller.XXXXXXXX")
  trap 'rm -f "$script"' EXIT
  curl -fsSL "$url" -o "$script"
  if is_macos; then
    digest=$(shasum -a 256 < "$script")
  else
    digest=$(sha256sum < "$script")
  fi
  if [[ "${digest%% *}" != "$sha256" ]]; then
    print_error "SHA256 mismatch for $url"
    exit 1
  fi
  "$shell" "$script" "$@"
)
