#!/usr/bin/env bash

set -ue

SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
LIB_DIR="$SELF_DIR/lib/dotinstaller"

source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/pipeline.sh"

helpmsg() {
  print_default "Usage: $(basename "${BASH_SOURCE[0]:-$0}") [install|update|link|doctor] [minimal|dev|desktop|full]"
  print_default "  install: link dotfiles + install packages for the current OS [default]"
  print_default "  update:  update nix/flake.lock and refresh managed packages"
  print_default "  link:    only symlink dotfiles and set git include"
  print_default "  doctor:  check links, or use doctor full for Nix, tools and local settings"
  print_default ""
  print_default "Supported OS: macOS (Apple Silicon) and Linux (x86_64, aarch64)."
}

# Compose the pipeline for a given (mode, os) pair.
# This is where the Composite pattern pays off: each branch is just an ordered
# list of leaf step names, no platform-specific branching inside the steps.
pipeline_for() {
  local mode="$1" os="$2"
  case "$mode:$os" in
    link:*)          echo link gitconfig ;;
    doctor:*)        echo doctor ;;
    install:macos)
      case "$DOTINSTALLER_PROFILE" in
        minimal) echo preflight nix nix-darwin link gitconfig doctor ;;
        dev)     echo preflight nix homebrew nix-darwin rustup link gitconfig doctor ;;
        desktop) echo preflight nix homebrew nix-darwin link gitconfig aquaskk doctor ;;
        full)    echo preflight nix homebrew nix-darwin rustup link gitconfig aquaskk doctor ;;
      esac
      ;;
    install:linux)   echo preflight nix nix-profile link gitconfig doctor ;;
    update:macos)    echo preflight nix-update nix-darwin ;;
    update:linux)    echo preflight nix-update nix-profile ;;
    *)
      print_error "unsupported combination: mode=$mode os=$os"
      return 1
      ;;
  esac
}

main() {
  local mode="${1-install}"
  if (( $# > 2 )); then helpmsg; exit 1; fi
  case "$mode" in
    -h|--help) helpmsg; exit 0 ;;
    install|update|link|doctor) ;;
    *) print_error "[ERROR] Invalid argument '$mode'"; helpmsg; exit 1 ;;
  esac

  local os
  os="$(current_os)"
  export DOTINSTALLER_PROFILE="${2-}"
  if [[ "$mode" == install || "$mode" == update ]]; then
    : "${DOTINSTALLER_PROFILE:=full}"
  fi
  if (( $# == 2 )); then
    case "$os:$mode:$DOTINSTALLER_PROFILE" in
      *:doctor:full) ;;
      macos:install:*|macos:update:*)
        case "$DOTINSTALLER_PROFILE" in
          minimal|dev|desktop|full) ;;
          *) print_error "Unknown profile: $DOTINSTALLER_PROFILE"; exit 1 ;;
        esac ;;
      *) print_error "Use a macOS install/update profile or doctor full"; exit 1 ;;
    esac
  fi
  if [[ "$mode" == install || "$mode" == update ]]; then
    case "$os:$(uname -m)" in
      macos:arm64|linux:aarch64|linux:x86_64) ;;
      *) print_error "Unsupported Nix platform: $os $(uname -m)"; exit 1 ;;
    esac
  fi
  # Each step runs in a new shell, including the one after installation.
  export PATH="$PATH:$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin"
  if [[ "$os" == macos ]]; then
    export PATH="/run/current-system/sw/bin:/opt/homebrew/bin:$PATH"
  else
    export PATH="$DOTFILES_PROFILE/bin:$PATH"
  fi
  if [[ "$os" == "unknown" ]]; then
    print_error "unsupported OS: $(uname)"
    exit 1
  fi

  local steps
  read -r -a steps <<< "$(pipeline_for "$mode" "$os")"

  print_info "pipeline: mode=$mode os=$os steps=(${steps[*]})"
  run_pipeline "$mode" "${steps[@]}"

  print_info ""
  print_info "#####################################################"
  print_info "dotinstaller '$mode' finished successfully"
  print_info "#####################################################"
}

main "$@"
