#!/usr/bin/env bash

# Read-only health check for the symlink layout. Exits non-zero on problems.

set -ue

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
source "$LIB_DIR/utilfuncs.sh"
source "$LIB_DIR/links.sh"

problems=0

problem() {
  print_warning "$*"
  problems=$((problems + 1))
}

check_environment() {
  local bin="$DOTFILES_PROFILE/bin" cmd path name file
  local skk="$HOME/Library/Application Support/AquaSKK"
  if is_macos; then bin=/run/current-system/sw/bin; fi

  if nix --extra-experimental-features nix-command store info >/dev/null 2>&1; then
    nix --version
  else
    problem "Nix store unavailable. Check Nix installation and daemon."
  fi
  for cmd in git git-lfs delta gh nvim zsh rg jq mise direnv node; do
    [[ -x "$bin/$cmd" ]] || problem "missing managed CLI: $bin/$cmd"
  done
  for cmd in git nvim node zsh; do
    if [[ -x "$bin/$cmd" ]]; then "$bin/$cmd" --version | head -1; fi
  done

  for name in user.name user.email; do
    git config --global --includes --get "$name" >/dev/null || print_warning "unset: git $name"
  done
  for file in .zshenv.local .ssh/config .config/gh/hosts.yml; do
    [[ -s "$HOME/$file" ]] || print_warning "not configured: ~/$file"
  done

  if is_macos; then
    [[ -S "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" ]] ||
      print_warning "1Password SSH agent socket not found"
    for path in "$bin"/*; do
      name=${path##*/}
      if [[ -x "$path" && -x "/opt/homebrew/bin/$name" ]]; then
        print_warning "Nix and Homebrew both provide $name"
      fi
    done
    if [[ -d /run/current-system/sw/share/skk ]]; then
      for path in /run/current-system/sw/share/skk/SKK-JISYO.*; do
        [[ -s "$skk/${path##*/}" ]] || problem "missing SKK dictionary: ${path##*/}"
      done
      for file in "$HOME/.skk-jisyo" "$skk/skk-jisyo.utf8"; do
        [[ -s "$file" ]] || print_warning "personal dictionary not restored: ${file##*/}"
      done
    fi
  fi
}

run() {
  require_repo
  check_legacy_config || problems=$((problems + 1))

  # Tracked entries that are not linked (or linked elsewhere).
  local src dest
  while IFS=$'\t' read -r src dest; do
    if [[ ! -L "$dest" ]]; then
      problem "missing link: $dest → $src"
    elif [[ "$(readlink "$dest")" != "$src" ]]; then
      problem "foreign link: $dest → $(readlink "$dest") (expected $src)"
    fi
  done < <(link_targets)

  # Links into the repo that are dangling or point at untracked entries.
  local link target abs repo_real
  repo_real=$(cd "$REPO" && pwd -P)
  while IFS= read -r link; do
    target=$(readlink "$link")
    abs=$(resolve_link "$link")
    [[ "$abs" == "$repo_real"/* ]] || continue
    if [[ ! -e "$link" ]]; then
      problem "dangling link: $link → $target"
    elif [[ -z "$(git -C "$REPO" ls-files -- "${abs#"$repo_real"/}" | head -1)" ]]; then
      problem "untracked link: $link → $target"
    fi
  done < <(find "$HOME" "$HOME/.config" -maxdepth 1 -type l 2>/dev/null)

  if [[ "${1-}" == doctor && "${DOTINSTALLER_PROFILE-}" == full ]]; then
    check_environment
  fi
  if (( problems > 0 )); then
    print_error "doctor: $problems problem(s) found"
    return 1
  fi
  print_success "doctor: checks passed"
}

run "$@"
