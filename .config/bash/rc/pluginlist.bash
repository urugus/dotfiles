### autojump ###
[ -f /opt/homebrew/etc/profile.d/autojump.sh ] && . /opt/homebrew/etc/profile.d/autojump.sh

### powerline-shell ###
function _update_ps1() {
  PS1="\n$(powerline-shell $?)\n"
}
if command -v powerline-shell >/dev/null && [[ $TERM != linux && ! $PROMPT_COMMAND =~ _update_ps1 ]]; then
    PROMPT_COMMAND="_update_ps1; $PROMPT_COMMAND"
fi

