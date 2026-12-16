#!/usr/bin/env bash

# Install Neovim from the upstream prebuilt tarball.
#
# Debian/Ubuntu's apt neovim lags behind the dotfiles requirements
# (denops needs >= 0.11.3, treesitter config targets 0.12). We pin a
# known-good upstream release and install it under /opt/nvim with a
# /usr/local/bin/nvim symlink so PATH picks it up over the apt binary.

set -ue

source "$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)/utilfuncs.sh"

PINNED_VERSION="v0.12.1"
NVIM_VERSION="${NVIM_VERSION:-$PINNED_VERSION}"
PREFIX="/opt/nvim"
BIN_LINK="/usr/local/bin/nvim"

run() {
  local arch tarball sha256 tmpdir
  case "$(uname -m)" in
    aarch64|arm64)
      arch="arm64"
      sha256="a3f8aa5590fd2ac930bcc5c9070b9ac1ec33461d262b6428874c5fc640f3f13c" ;;
    x86_64|amd64)
      arch="x86_64"
      sha256="ab757a1fd9ad307d53d2df4045698906a7ca3993d92260dd8fe49108712d57d0" ;;
    *) print_error "unsupported arch: $(uname -m)"; return 1 ;;
  esac

  if [[ -x "$PREFIX/bin/nvim" ]] && "$PREFIX/bin/nvim" --version | head -1 | grep -qF "${NVIM_VERSION#v}"; then
    print_success "neovim ${NVIM_VERSION} already installed at $PREFIX"
    run_privileged ln -sfn "$PREFIX/bin/nvim" "$BIN_LINK"
    return 0
  fi

  tarball="nvim-linux-${arch}.tar.gz"
  tmpdir="$(mktemp -d)"
  # shellcheck disable=SC2064
  trap "rm -rf '$tmpdir'" EXIT

  download_github_release neovim/neovim "$NVIM_VERSION" "$tmpdir/$tarball" "$PINNED_VERSION" "$sha256"

  print_info "installing to $PREFIX"
  run_privileged rm -rf "$PREFIX"
  run_privileged mkdir -p "$PREFIX"
  run_privileged tar -xzf "$tmpdir/$tarball" -C "$PREFIX" --strip-components=1
  run_privileged ln -sfn "$PREFIX/bin/nvim" "$BIN_LINK"

  print_success "neovim $("$PREFIX/bin/nvim" --version | head -1) installed"
}

run "$@"
