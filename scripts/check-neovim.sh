#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
unset NVIM_LISTEN_ADDRESS NVIM_APPNAME
export HOME="$tmpdir" CI=true
export XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state" XDG_CACHE_HOME="$HOME/.cache"
mkdir -p "$XDG_CONFIG_HOME"
cp -R .config/nvim "$XDG_CONFIG_HOME/"

nvim -l scripts/test-neovim.lua
python3 scripts/test-neovim-plugins.py
python3 scripts/neovim-plugins.py --install "$XDG_DATA_HOME/nvim/lazy"
nvim -l scripts/test-explorer.lua
nvim -l scripts/test-jsonl.lua
nvim -l scripts/test-yanky.lua
nvim --headless -i NONE -c 'luafile scripts/check-neovim.lua' -c 'cquit'
cmp .config/nvim/lazy-lock.json "$XDG_CONFIG_HOME/nvim/lazy-lock.json"
