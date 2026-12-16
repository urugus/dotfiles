#!/usr/bin/env zsh
set -eu

source "${0:A:h:h}/.config/zsh/rc/function.zsh"

# Test the removal decision without touching real worktrees or Docker.
removed=()
git() {
  case "$1" in
    rev-parse) [[ "$2" == --show-toplevel ]] && echo /current || echo base-sha ;;
    worktree)
      if [[ "$2" == list ]]; then
        printf 'worktree %s\0\0' /primary /current /detached /main /partial '/merged path'
      else
        [[ "$2" == remove ]] || return 1
        removed+=("$3")
      fi ;;
    -C)
      case "$2" in
        /detached) return 1 ;;
        /main) echo main ;;
        /partial) echo feature/pay ;;
        *) echo feature/payment-v2 ;;
      esac ;;
    merge-base) [[ "$*" == 'merge-base --is-ancestor refs/heads/feature/payment-v2 base-sha' ]] ;;
    *) return 1 ;;
  esac
}
docker() { exit 1; }

gwclean
[[ ${#removed} == 1 && $removed[1] == '/merged path' ]]
