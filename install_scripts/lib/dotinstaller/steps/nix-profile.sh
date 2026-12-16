#!/usr/bin/env bash

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

mkdir -p "$(dirname "$DOTFILES_PROFILE")"
nix --extra-experimental-features 'nix-command flakes' build --no-link \
  --profile "$DOTFILES_PROFILE" "path:$REPO/nix"

fonts="$DOTFILES_PROFILE/share/fonts"
if is_macos; then
  while IFS= read -r font; do
    link_one "$font" "$HOME/Library/Fonts/${font##*/}"
  done < <(find -L "$fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' \))
else
  link_one "$fonts" "${XDG_DATA_HOME:-$HOME/.local/share}/fonts/dotfiles"
  FONTCONFIG_FILE="$DOTFILES_PROFILE/etc/fonts/fonts.conf" "$DOTFILES_PROFILE/bin/fc-cache" "$fonts"
fi
