#!/usr/bin/env bash

# Install Deno from upstream release archives.
#
# Required by the denops.vim runtime that several Neovim plugins
# (skkeleton, etc.) depend on.

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)/utilfuncs.sh"

PINNED_VERSION="v2.7.12"
DENO_VERSION="${DENO_VERSION:-$PINNED_VERSION}"
BIN_PATH="/usr/local/bin/deno"

run() {
  local arch_triple zip sha256 tmpdir
  case "$(uname -m)" in
    aarch64|arm64)
      arch_triple="aarch64-unknown-linux-gnu"
      sha256="4116c1bb5fa2bba348a1f89c5392d5ecdbb505dd7166796870660556ea6c6c53" ;;
    x86_64|amd64)
      arch_triple="x86_64-unknown-linux-gnu"
      sha256="4646ec32b4296fdf963a62a3df3d57e342a3c70376976e5690c34d42e23a3080" ;;
    *) print_error "unsupported arch: $(uname -m)"; return 1 ;;
  esac

  if [[ -x "$BIN_PATH" ]] && "$BIN_PATH" --version | head -1 | grep -qF "${DENO_VERSION#v}"; then
    print_success "deno ${DENO_VERSION} already installed at $BIN_PATH"
    return 0
  fi

  zip="deno-${arch_triple}.zip"
  tmpdir="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmpdir'" EXIT

  download_github_release denoland/deno "$DENO_VERSION" "$tmpdir/$zip" "$PINNED_VERSION" "$sha256"
  unzip -q "$tmpdir/$zip" -d "$tmpdir"

  print_info "installing to $BIN_PATH"
  run_privileged install -m 0755 "$tmpdir/deno" "$BIN_PATH"

  print_success "deno $("$BIN_PATH" --version | head -1) installed"
}

run "$@"
