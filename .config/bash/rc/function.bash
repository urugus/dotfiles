# Functions

### Git ###
# Select and switch Git branches
fzf_git_switch_branch() {
  local selected_branch
  selected_branch=$(git for-each-ref --sort=-committerdate refs/heads/ --format='%(committerdate:short) %(refname:short)' | fzf --reverse | awk '{print $2}')
  if [[ -n "$selected_branch" ]]; then
    git switch -- "$selected_branch"
  fi
}

# short hand 'git'
git_command(){
  case "$1" in
        ad) git add "${@:2}" ;;
        br) git branch "${@:2}" ;;
        cm) git commit "${@:2}" ;;
        co) git checkout "${@:2}" ;;
        pl) git pull;;
        pr) gh pr create -a @me -w ;;
        ps) git push "${@:2}" ;;
        rb) git rebase "${@:2}" ;;
        ri) git rebase -i HEAD~"${@:2}" ;;
        st) git status "${@:2}" ;;
        sw) git switch "${@:2}" ;;
        swc) git switch -c "${@:2}" ;;
        *)  git "$@" ;;
    esac
}

### Bash ###
# backup skk user dictionary
backup_skk_dictionary() {
  local backup_file="${BACKUP_DIR}/skk/skk-jisyo.utf8"
  local local_file="${AQUA_SKK_DIR}/skk-jisyo.utf8"
  cat "$backup_file" >> "$local_file"
  sort -u -o "$backup_file" "$backup_file"
}

# fzf history
fzf_history() {
  local l=$(history  | awk '!a[$0]++{print $0}' | awk '{$1=""; print $0}' | fzf --reverse)
  if [ -n "$l" ]; then
    local selected_command=$(echo "$l" | sed -E "s/\ *[0-9]*\ *([0-9]{2}\/[0-9]{2}\/[0-9]{2}\ [0-9]{2}:[0-9]{2}:[0-9]{2}\:\ )(.*)/\2/")
    READLINE_LINE="$selected_command" READLINE_POINT=${#selected_command}
  fi
}

# fzf directory
fzf_directory() {
  local dir=$(find . -follow | fzf --reverse)
  if [ -n "$dir" ]; then
    READLINE_LINE="${READLINE_LINE} $dir"
    READLINE_POINT=${#READLINE_LINE}
  fi
}


### Rails ###
# Keep filenames intact through selection, execution and history recall.
_run_selected_rspec() {
  local selected_file
  IFS= read -r -d '' selected_file < <("$@" | fzf --reverse --read0 --print0) || return
  printf 'bundle exec rspec -- %q\n' "$selected_file"
  history -s "be rs -- $(printf '%q' "$selected_file")"
  bundle exec rspec -- "$selected_file"
}

fzf_select_and_run_rspec() {
  _run_selected_rspec find . -follow -path '*/spec/*_spec.rb' -print0
}

# Run rspec for all changed files
run_rspec_for_all_changed_specs() {
  local file
  local -a files=()
  while IFS= read -r -d '' file; do
    files+=("$file")
  done < <(git diff --name-only -z --diff-filter=ACM HEAD -- '*_spec.rb')
  if (( ${#files[@]} )); then
    printf '%q\n' "${files[@]}"
    bundle exec rspec -- "${files[@]}"
  fi
}

# Select changed spec
run_selected_changed_spec(){
  _run_selected_rspec git ls-files -z --others --exclude-standard --modified -- '*_spec.rb'
}

# short hand 'bundle exec'
bundle_exec_command(){
  case "$1" in
        rs) bundle exec rspec "${@:2}" ;;
        rb) bundle exec rubocop "${@:2}" ;;
        *)  bundle exec "$@" ;;
    esac
}

# custom rspec command
bers(){
  function run_rspec_for_git_diff(){
    if [[ "$1" ]]; then
      if [[ "$1" = "-a" ]]; then
        run_rspec_for_all_changed_specs
      else
        echo "No such option commands"
      fi
    else
      run_selected_changed_spec
    fi
  }

  if [[ "$1" ]]; then
    case "$1" in
      diff) run_rspec_for_git_diff $2 ;;
      *) echo "No such option commands" ;;
    esac
  else
    fzf_select_and_run_rspec
  fi
}

