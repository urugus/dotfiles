#!/usr/bin/env bash

# Shared helpers for the link and doctor steps.
#
# Link tracked top-level entries and config directories from this checkout.

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd -P)"

# Entries under $REPO that must never be linked to $HOME.
IGNORE=(".git" ".gitignore" ".gitmodules" ".github" ".DS_Store" ".claude")

is_ignored() {
  local entry="$1" x
  for x in "${IGNORE[@]}"; do
    [[ "$x" == "$entry" ]] && return 0
  done
  return 1
}

# Fail fast: git errors inside process substitutions do not trip `set -e`,
# so a missing repo would otherwise look like "nothing to link".
require_repo() {
  # rev-parse exits 0 and prints "false" inside a bare repo, so check output.
  if [[ "$(git -C "$REPO" rev-parse --is-inside-work-tree 2>/dev/null)" != "true" ]]; then
    print_error "repo not found at $REPO (or not a git worktree)"
    return 1
  fi
}

# Print the absolute, physical path a symlink points to, resolving relative
# targets against the link's directory. Components are walked one by one:
# existing directories are resolved physically, missing ones lexically, so
# dangling targets (even with missing parents) still get a comparable path.
resolve_link() {
  local link="$1" target part out=""
  target=$(readlink "$link")
  [[ "$target" == /* ]] || target="$(dirname "$link")/$target"
  local -a parts
  IFS=/ read -r -a parts <<< "$target"
  for part in "${parts[@]}"; do
    case "$part" in
      "" | .) continue ;;
      ..) out=$(dirname "${out:-/}") ;;
      *) out="${out%/}/$part" ;;
    esac
    [[ -d "$out" ]] && out=$(cd "$out" && pwd -P)
  done
  printf '%s\n' "${out:-/}"
}

# Print unique first path components of tracked files under $1 ("" = repo root).
tracked_children() {
  local prefix="$1"
  git -C "$REPO" -c core.quotePath=false ls-files -- "${prefix:-.}" \
    | sed "s|^${prefix:+$prefix/}||" | cut -d/ -f1 | sort -u
}

# Print "src<TAB>dest" for every link the repo should provide.
# Top-level dot entries map to $HOME/<name>; each child of .config maps to
# $HOME/.config/<name> so $HOME/.config stays a real directory.
link_targets() {
  local name file
  while IFS= read -r name; do
    [[ "$name" == .* ]] || continue
    is_ignored "$name" && continue
    [[ "$name" == ".config" ]] && continue
    printf '%s\t%s\n' "$REPO/$name" "$HOME/$name"
  done < <(tracked_children "")
  while IFS= read -r name; do
    is_ignored "$name" && continue
    case "$name" in
      gh|git)
        # Only tracked files belong here. Keep credentials and local state outside Git.
        while IFS= read -r file; do
          printf '%s\t%s\n' "$REPO/$file" "$HOME/$file"
        done < <(git -C "$REPO" ls-files -- ".config/$name/")
        ;;
      *) printf '%s\t%s\n' "$REPO/.config/$name" "$HOME/.config/$name" ;;
    esac
  done < <(tracked_children ".config")
}

# The old layout symlinked $HOME/.config to $REPO/.config as a whole, which
# puts every app's state inside the repo and breaks apps that reject
# non-canonical paths (e.g. AWS VPN Client >= 6.2).
check_legacy_config() {
  if [[ -L "$HOME/.config" && "$(resolve_link "$HOME/.config")" == "$REPO/.config" ]]; then
    print_error "$HOME/.config is a symlink to $REPO/.config (legacy layout)."
    print_error "Migrate: mv ~/.config ~/.config.bak-link && mkdir ~/.config,"
    print_error "move untracked entries of $REPO/.config into ~/.config, then re-run link."
    return 1
  fi
}

# Create a symlink $dest → $src, idempotent and non-destructive.
link_one() {
  local src="$1" dest="$2"
  if [[ -L "$dest" ]]; then
    local cur
    cur=$(readlink "$dest")
    if [[ "$cur" != "$src" ]]; then
      print_warning "skip $dest (symlink → $cur, expected $src)"
    fi
    return 0
  fi
  if [[ -e "$dest" ]]; then
    print_warning "skip $dest (exists; move it aside to link)"
    return 0
  fi
  if [[ -L "${dest%/*}" ]]; then
    print_warning "skip $dest (parent is a symlink)"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  print_success "link $dest → $src"
}
