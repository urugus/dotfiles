#==============================================================#
#               .zshrc                                         #
#==============================================================#

# profile
if [ "$ZSHRC_PROFILE" != "" ]; then
  zmodload zsh/zprof && zprof > /dev/null
fi

mkdir -p "$ZDATADIR" "$ZCACHEDIR"

#--------------------------------------------------------------#
##                     Aliases                                ##
#--------------------------------------------------------------#
source-safe() { if [ -f "$1" ]; then source "$1"; fi }
source "$ZRCDIR/alias.zsh"

#--------------------------------------------------------------#
##              Base Configuration                            ##
#--------------------------------------------------------------#
source "$ZRCDIR/base.zsh"

#--------------------------------------------------------------#
##                Plugins                                     ##
#--------------------------------------------------------------#
source "$ZRCDIR/pluginlist.zsh"

#--------------------------------------------------------------#
##             Shell Prompt                                   ##
#--------------------------------------------------------------#
PROMPT='%F{244}%1~ %#%f '
RPROMPT=''

#--------------------------------------------------------------#
##          Key Bindings                                      ##
#--------------------------------------------------------------#
source "$ZRCDIR/bindkey.zsh"

#--------------------------------------------------------------#
##          Functions                                        ##
#--------------------------------------------------------------#
source "$ZRCDIR/function.zsh"

# Added by Antigravity
[[ -d "$HOME/.antigravity/antigravity/bin" ]] && path=("$HOME/.antigravity/antigravity/bin" $path)

# direnv
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

export PATH="$HOME/.npm-global/bin:$PATH"

# Android SDK (adb / emulator / sdkmanager)
# Re-assert here because interactive plugin loading (zinit) drops the path
# entries set in .zshenv.
if [ -n "${ANDROID_HOME:-}" ]; then
  typeset -U path PATH
  path=(
    $ANDROID_HOME/platform-tools(N-/)
    $ANDROID_HOME/emulator(N-/)
    $ANDROID_HOME/cmdline-tools/latest/bin(N-/)
    $path
  )
  export PATH
fi

# Unity CLI
source-safe "$HOME/.unity/env"
