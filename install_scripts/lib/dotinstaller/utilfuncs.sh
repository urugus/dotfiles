#!/bin/bash

function print_default() {
  echo -e "$*"
}

function print_info() {
  echo -e "\e[1;36m$*\e[m" # cyan
}

function print_notice() {
  echo -e "\e[1;35m$*\e[m" # magenta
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

function print_debug() {
  echo -e "\e[1;34m$*\e[m" # blue
}

function chkcmd() {
if ! builtin command -v "$1"; then
  print_error "${1} command not found"
  exit
fi
}

function yes_or_no_select() {
local answer
print_notice "Are you ready? [yes/no]"
read -r answer
case $answer in
  yes | y)
    return 0
    ;;
  no | n)
    return 1
    ;;
  *)
    yes_or_no_select
    ;;
esac
}

# 設定ファイルを読み込み、設定ペアを返す関数
parse_settings_file() {
  local file="$1"
  local ext="${file##*.}"

  case "$ext" in
    json)
      jq -r 'to_entries[] | "\(.key) \(.value | to_entries[] | "\(.key) \(.value)")"' "$file"
      ;;
    yml|yaml)
      yq -r 'to_entries[] | "\(.key) \(.value | to_entries[] | "\(.key) \(.value)")"' "$file"
      ;;
    *)
      echo "Unsupported file format. Please use .json or .yml"
      exit 1
      ;;
  esac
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

# Linux の既定版は固定の SHA256、バージョン指定時は該当リリースの digest と照合する。
download_github_release() {
  local repo="$1" version="$2" dest="$3" pinned_version="$4" expected="sha256:$5"
  local asset="${dest##*/}" url actual
  if [[ "$version" != "$pinned_version" ]]; then
    expected=$(curl -fsSL "https://api.github.com/repos/$repo/releases/tags/$version" |
      jq -er --arg name "$asset" '.assets[] | select(.name == $name) | .digest') || {
      print_error "No SHA256 available for $repo $version $asset"
      return 1
    }
  fi

  url="https://github.com/$repo/releases/download/$version/$asset"
  print_info "downloading $url"
  curl -fsSL "$url" -o "$dest" || return 1
  actual=$(sha256sum < "$dest") || return 1
  if [[ "sha256:${actual%% *}" != "$expected" ]]; then
    print_error "SHA256 mismatch for $asset"
    return 1
  fi
}

# rootでなければsudoを前置して実行する
run_privileged() {
  if [[ $EUID -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    print_error "root privileges required but sudo is not available: $*"
    return 1
  fi
}
