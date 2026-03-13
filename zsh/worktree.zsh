#!/usr/bin/env zsh
# Worktree helpers

# Git Worktree Add
# Adds a new git worktree for the given branch name, using the current directory name as the base repo name.
#
# Usage: gwa feature-branch
# Creates ../<repo>--<branch> and checks it out.
gwa() {
    # See above for function description
  if [[ -z $1 ]]; then
    echo "Usage: gwa <branch-name>"
    return 1
  fi

  local branch="$1"
  local base="$(basename "$(git rev-parse --show-toplevel)")"
  local worktree_path="../${base}--${branch}"

  git worktree add "$worktree_path" "$branch" 2>/dev/null  || git worktree add -b "$branch" "$worktree_path" || return
  cd "$worktree_path"
}

# Git Worktree Switch
# Fuzzy-select and switch to an existing git worktree directory using fzf.
#
# Usage: gws
# Prompts for a worktree directory and cd's into it.
gws() {
  git rev-parse --show-toplevel >/dev/null 2>&1 || return

  local dir
  dir=$(git worktree list | awk '{print $1}' | fzf)

  [[ -z "$dir" ]] && return
  cd "$dir"
}

# Git Worktree Delete
# Deletes the current git worktree and navigates back to the base repo directory.
#
# Usage: gwd
# Prompts for confirmation, then removes the worktree and returns to the main repo.
gwd() {
  local current_path="$(pwd)"
  local dir_name="$(basename "$current_path")"

  if [[ "$dir_name" != *--* ]]; then
    echo "This does not look like a worktree directory."
    return 1
  fi

  local base="${dir_name%%--*}"
  local parent="$(dirname "$current_path")"
  local base_repo="${parent}/${base}"

  echo "Delete worktree $current_path ? [y/N]"
  read -r reply
  [[ "$reply" != [yY] ]] && echo "Aborted." && return 1

  cd "$base_repo" || return

  git worktree remove "$current_path" --force
  git worktree prune
}
