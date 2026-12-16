#!/usr/bin/env bash

set -ue
set -o pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

# Stream the tracked brew-file inventory to Homebrew Bundle. Third-party
# casks in this inventory are grouped under the tap that provides them.
bundle() {
  local kind name rest tap="" trust
  while read -r kind name rest; do
    case "$kind" in
      ''|'#'*|appstore) continue ;;
      tap|brew|cask) ;;
      *) print_error "Unknown Brewfile entry: $kind" >&2; return 1 ;;
    esac
    if [[ ! "$name" =~ ^[a-zA-Z0-9@+./_-]+$ || -n "$rest" ]]; then
      print_error "Unsupported Brewfile entry: $kind $name $rest" >&2
      return 1
    fi

    if [[ "$kind" == tap ]]; then
      tap="$name"
      continue
    fi

    case "$name" in
      postgresql@14) print_warning "Skipping disabled postgresql@14" >&2; continue ;;
      rcmdnk/file/brew-file|font-plemol-jp|font-plemol-jp-nf) continue ;;
      neovim|ripgrep) continue ;; # The Nix executables are nvim and rg.
    esac
    if [[ "$kind" == brew && -x "$DOTFILES_PROFILE/bin/$name" ]]; then
      continue
    fi

    trust=""
    if [[ "$tap" != homebrew/core && "$kind" == cask && "$name" != */* ]]; then
      name="$tap/$name"
    fi
    if [[ "$name" == */* ]]; then
      trust=", trusted: true"
    fi
    printf '%s "%s"%s\n' "$kind" "$name" "$trust"
  done < "$REPO/.config/brewfile/Brewfile"
}

mode=--no-upgrade
if [[ ${1:-} == --upgrade ]]; then
  mode=--upgrade
fi
bundle | brew bundle install --file=- "$mode"
