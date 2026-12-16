#!/usr/bin/env bash

set -ue

root="${RUSTUP_HOME:-$HOME/.rustup}"
if [[ ! -e "$root/settings.toml" && ! -d "$root/toolchains" ]]; then
  rustup default stable
fi
