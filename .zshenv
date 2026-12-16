#--------------------------------------------------#
##             Environment Variables              ##
#--------------------------------------------------#

# Locale Configuration
if [[ "$OSTYPE" == darwin* ]]; then
  export LC_ALL=en_US.UTF-8
  export LANG=en_US.UTF-8
fi

# XDG
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

if [[ ! -f /etc/fonts/fonts.conf && -f "$XDG_STATE_HOME/nix/profiles/dotfiles/etc/fonts/fonts.conf" ]]; then
  export FONTCONFIG_FILE="${FONTCONFIG_FILE:-$XDG_STATE_HOME/nix/profiles/dotfiles/etc/fonts/fonts.conf}"
fi

export ZDOTDIR=$HOME/.config/zsh
export ZHOMEDIR=$HOME/.config/zsh
export ZENVDIR=$ZDOTDIR/environment.sh
export ZRCDIR=$ZHOMEDIR/rc
export ZDATADIR=$XDG_DATA_HOME/zsh
export ZCACHEDIR=$XDG_CACHE_HOME/zsh
export ZINIT_PLUGINS_DIR="${ZDATADIR}/zinit/plugins"


# Backup
export BACKUP_DIR=$HOME/backup
export AQUA_SKK_DIR=$HOME/Library/Application\ Support/AquaSKK


# editor
export EDITOR="nvim"

# AI
# export CLAUDE_CODE_USE_BEDROCK=1

typeset -U path PATH manpath sudo_path

# paths
path=(
  $XDG_STATE_HOME/nix/profiles/dotfiles/bin(N-/)
  $HOME/.nix-profile/bin(N-/)
  /nix/var/nix/profiles/default/bin(N-/)
  $HOME/.ghcup/bin(N-/)
  /opt/homebrew/bin(N-/)
  /usr/local/bin(N-/)
  $HOME/.rbenv/shims
  $HOME/.local/share/zsh/zinit/polaris/bin(N-/)
  $HOME/bin(N-/)
  $HOME/.local/bin(N-/)
  $HOME/go/bin(N-/)
  $HOME/.go/bin(N-/)
  $HOME/Library/Python/3.9/bin(N-/)
  $HOME/.cargo/bin(N-/)
  $HOME/.rustup/toolchains/*/bin(N-/)
  $HOME/.nimble/bin(N-/)
  $HOME/.yarn/bin(N-/)
  $HOME/.config/yarn/global/node_modules/.bin(N-/)
  $HOME/.deno/bin(N-/)
  $path
)

export PATH

command -v rbenv >/dev/null && eval "$(rbenv init -)"
setopt no_global_rcs

[[ -f "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"

# Load local secrets (not tracked by git)
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"

# Android SDK (adb / emulator / sdkmanager)
if [ -z "${ANDROID_HOME:-}" ] && [ -d "$HOME/Library/Android/sdk" ]; then
  export ANDROID_HOME="$HOME/Library/Android/sdk"
fi

if [ -n "${ANDROID_HOME:-}" ]; then
  export ANDROID_HOME
  export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$ANDROID_HOME}"
  path=(
    $ANDROID_HOME/platform-tools(N-/)
    $ANDROID_HOME/emulator(N-/)
    $ANDROID_HOME/cmdline-tools/latest/bin(N-/)
    $path
  )
  export PATH
fi
