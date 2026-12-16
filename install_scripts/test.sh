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

git config --global --add include.path "$HOME/local.gitconfig"
./dotinstaller.sh link
./dotinstaller.sh link
./dotinstaller.sh doctor
test "$(git config --global --get-all include.path)" = "$HOME/local.gitconfig
$HOME/.config/git/gitconfig_shared"

# Existing files must survive a new checkout.
export HOME="$tmp/other"
export XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
mkdir -p "$HOME/.config/git"
echo '[foreign]' > "$HOME/.config/git/gitconfig_shared"
echo original > "$HOME/.zshenv"
./dotinstaller.sh link
test "$(cat "$HOME/.zshenv")" = original
if git config --global --get-all include.path; then
  echo "included a foreign gitconfig" >&2
  exit 1
fi
if ./dotinstaller.sh doctor > "$tmp/conflict.log"; then
  echo "doctor missed a conflicting file" >&2
  exit 1
fi

# Capture the bundle without accessing Homebrew or its trust store.
source lib/dotinstaller/utilfuncs.sh
mkdir -p "$DOTFILES_PROFILE/bin"
ln -s /bin/sh "$DOTFILES_PROFILE/bin/jq"
cat > "$tmp/bin/brew" <<'MOCK'
#!/usr/bin/env bash
set -ue
test "$*" = 'bundle install --file=- --no-upgrade'
touch "$HOME/brew-called"
cat
MOCK
chmod +x "$tmp/bin/brew"
PATH="$tmp/bin:$PATH" bash lib/dotinstaller/steps/brewfile.sh > "$tmp/bundle"
grep -Fx 'cask "ghostty"' "$tmp/bundle"
grep -Fx 'cask "urugus/tap/pullbell", trusted: true' "$tmp/bundle"
if grep -E '^(brew "(jq|neovim|postgresql@14)"|appstore |tap )' "$tmp/bundle"; then
  echo "unexpected bundle entry" >&2
  exit 1
fi

# A malformed last line must prevent even a partial install.
mkdir -p "$tmp/repo/.config/brewfile" "$tmp/repo/install_scripts"
cp -R lib "$tmp/repo/install_scripts/"
printf 'brew bat\nunsupported entry' > "$tmp/repo/.config/brewfile/Brewfile"
if HOME="$tmp" PATH="$tmp/bin:$PATH" bash "$tmp/repo/install_scripts/lib/dotinstaller/steps/brewfile.sh"; then
  echo "accepted a malformed Brewfile" >&2
  exit 1
fi
test ! -e "$tmp/brew-called"
echo "Smoke tests passed"
