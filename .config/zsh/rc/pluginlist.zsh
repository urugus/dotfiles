#==============================================================#
## Setup zinit                                                ##
#==============================================================#
: ${ZPLG_HOME:="$ZDATADIR/zinit"}

# Pin v3.14.0 in its own checkout while sharing the existing plugin cache.
zinit_commit=5c0c0454deeb9eac95e08ef214b5d7ba6859db14
typeset -gAH ZINIT
ZINIT[HOME_DIR]="$ZPLG_HOME"
ZINIT[BIN_DIR]="$ZPLG_HOME/bin-$zinit_commit"
if [[ ! -f ${ZINIT[BIN_DIR]}/zinit.zsh ]]; then
  mkdir -p -m 700 "$ZPLG_HOME" || return 1
  git init -q "${ZINIT[BIN_DIR]}" || return 1
  git -C "${ZINIT[BIN_DIR]}" fetch -q --depth 1 --no-tags \
    https://github.com/zdharma-continuum/zinit.git "$zinit_commit" || return 1
  git -C "${ZINIT[BIN_DIR]}" checkout -q --detach "$zinit_commit" || return 1
fi
if [[ $(git -C "${ZINIT[BIN_DIR]}" rev-parse HEAD) != "$zinit_commit" ]] ||
   ! git -C "${ZINIT[BIN_DIR]}" diff --quiet HEAD --; then
  print -u2 "Refusing to load unverified zinit in ${ZINIT[BIN_DIR]}"
  return 1
fi
unset zinit_commit
source "${ZINIT[BIN_DIR]}/zinit.zsh" || return 1
autoload -Uz "${ZINIT[BIN_DIR]}/_zinit"
(( ${+_comps} )) && _comps[zinit]=_zinit

#==============================================================#
## Plugin load                                                ##
#==============================================================#


#--------------------------------#
# history
#--------------------------------#
# Supply-chain hardening: pin each plugin to a specific commit via ver"<hash>"
zinit wait'1' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"14c8d2e0ffaee98f2df9850b19944f32546fdea5" \
  light-mode for @zsh-users/zsh-history-substring-search

zinit wait'1' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"9bc52fed2900460fc4bef0a77c9382d6175eb63a" \
  light-mode for @zdharma/history-search-multi-word

zinit wait'1' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"598675303044df8e9d04722f3adff4f63a238922" \
  light-mode for @mollifier/anyframe
  autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
  add-zsh-hook chpwd chpwd_recent_dirs

#--------------------------------#
# vim mode
#--------------------------------#
# zsh-history-substring-search script path

# zinit ice lucid wait
# zinit light jeffreytse/zsh-vi-mode
# HIST_SEARCH_SCRIPT="${ZINIT_PLUGINS_DIR}/zsh-users---zsh-history-substring-search/zsh-history-substring-search.zsh"
# zvm_after_init_commands+=('[ -f ${HIST_SEARCH_SCRIPT} ] && source ${HIST_SEARCH_SCRIPT}')
# zvm_after_init_commands+=('bindkey "^P" history-substring-search-up')
# zvm_after_init_commands+=('bindkey "^N" history-substring-search-down')

#--------------------------------#
# completion
#--------------------------------#
zinit wait'0' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"85919cd1ffa7d2d5412f6d3fe437ebdbeeec4fc5" \
  light-mode for @zsh-users/zsh-autosuggestions

zinit wait'1' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"adad765241061b9b63485991f268b2771524ed42" \
  light-mode for @zsh-users/zsh-completions

#--------------------------------#
# syntax highlight
# --------------------------------#
zinit wait'1' lucid \
  if"(( ${ZSH_VERSION%%.*} > 4.4))" \
  ver"1d85c692615a25fe2293bdd44b34c217d5d2bf04" \
  light-mode for @zsh-users/zsh-syntax-highlighting

#--------------------------------#
# move directory
#--------------------------------#
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

#--------------------------------#
# gwq completion
#--------------------------------#
if (( ${+functions[compdef]} )) && command -v gwq &>/dev/null; then
  source <(gwq completion zsh)
fi
