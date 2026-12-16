#!/usr/bin/env bash

# Offline smoke tests. Never run installers or change host settings.
set -ue
set -o pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dotinstaller-test.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home"
export XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
mkdir -p "$HOME" "$tmp/bin"

mkdir -p "$HOME/.config/gh"
echo local > "$HOME/.config/gh/hosts.yml"
git config --global --add include.path "$HOME/local.gitconfig"
./dotinstaller.sh link
./dotinstaller.sh link
./dotinstaller.sh doctor
test ! -L "$HOME/.config/gh"
test -L "$HOME/.config/gh/config.yml"
test "$(cat "$HOME/.config/gh/hosts.yml")" = local
test -L "$HOME/.config/git/ignore"
test "$(git config --global --get-all include.path)" = "$HOME/local.gitconfig
$HOME/.config/git/gitconfig_shared"

# Git reads the private identity only from outside the checkout.
git config --file "$HOME/.gitconfig.user" user.email test@example.invalid
test "$(git config --global --includes --get user.email)" = test@example.invalid
test "$(git config --global --includes --get core.pager)" = delta
test "$(git config --global --includes --get filter.lfs.required)" = true

# Existing files must survive a new checkout.
export HOME="$tmp/other"
export XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
mkdir -p "$HOME/.config/git"
echo '[foreign]' > "$HOME/.config/git/gitconfig_shared"
mkdir "$tmp/foreign"
ln -s "$tmp/foreign" "$HOME/.config/gh"
echo original > "$HOME/.zshenv"
./dotinstaller.sh link
test "$(cat "$HOME/.zshenv")" = original
test ! -L "$tmp/foreign/config.yml"
if git config --global --get-all include.path; then
  echo "included a foreign gitconfig" >&2
  exit 1
fi
if ./dotinstaller.sh doctor > "$tmp/conflict.log"; then
  echo "doctor missed a conflicting file" >&2
  exit 1
fi

# Force an unavailable store without touching the real daemon.
cat > "$tmp/bin/nix" <<'MOCK'
#!/bin/sh
exit 1
MOCK
chmod +x "$tmp/bin/nix"
if PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/doctor.sh doctor > "$tmp/basic"; then
  echo "doctor missed the conflicting link" >&2
  exit 1
fi
if grep -q 'Nix store' "$tmp/basic"; then exit 1; fi
if DOTINSTALLER_PROFILE=full PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/doctor.sh doctor > "$tmp/full"; then
  echo "doctor failed to report an unavailable store" >&2
  exit 1
fi
grep -q 'Nix store unavailable' "$tmp/full"

# Exercise macOS targets without invoking real Nix or sudo.
cat > "$tmp/bin/nix" <<'MOCK'
#!/usr/bin/env bash
set -ue
[[ "$*" == *'build --no-update-lock-file --no-link --print-out-paths path:'*'/nix#darwin-rebuild' ]]
echo "$HOME/rebuild"
MOCK
cat > "$tmp/bin/sudo" <<'MOCK'
#!/usr/bin/env bash
set -ue
echo "$*"
MOCK
chmod +x "$tmp/bin/nix" "$tmp/bin/sudo"
for profile in full minimal dev desktop; do
  target=mac
  if [[ "$profile" != full ]]; then target+="-$profile"; fi
  for mode in install update; do
    if [[ "$mode" == update ]]; then target+="-update"; fi
    cmd=$(DOTINSTALLER_PROFILE="$profile" PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/nix-darwin.sh "$mode")
    [[ "$cmd" == "-H $HOME/rebuild/bin/darwin-rebuild switch --flake path:"*"/nix#$target --impure --no-update-lock-file" ]]
  done
done
# Rust setup is only for new installations.
cat > "$tmp/bin/rustup" <<'MOCK'
#!/bin/sh
echo "$*" >> "$RUSTUP_HOME/calls"
touch "$RUSTUP_HOME/settings.toml"
MOCK
chmod +x "$tmp/bin/rustup"
mkdir "$tmp/rust"
for _ in 1 2; do
  RUSTUP_HOME="$tmp/rust" PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/rustup.sh
done
test "$(cat "$tmp/rust/calls")" = "default stable"

# Check first-run failures before any installer can be invoked.
if ../setup.sh --install --help > "$tmp/args"; then
  echo "accepted conflicting options" >&2
  exit 1
fi
cat > "$tmp/bin/uname" <<'MOCK'
#!/bin/sh
echo Darwin
MOCK
cat > "$tmp/bin/xcode-select" <<'MOCK'
#!/bin/sh
exit 1
MOCK
chmod +x "$tmp/bin/uname" "$tmp/bin/xcode-select"
if PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/preflight.sh install 2> "$tmp/error"; then
  echo "accepted an unprepared Mac" >&2
  exit 1
fi
if (( EUID == 0 )); then
  grep -q 'without sudo' "$tmp/error"
else
  grep -q 'xcode-select --install' "$tmp/error"
fi
echo "Smoke tests passed"
