#!/bin/bash
# Prints root directories of git repos that contain uncommitted changes
# (staged, unstaged, or untracked). Recurses from the current directory.
while IFS= read -r -d '' gitdir; do
    repo="${gitdir%/.git}"
    if [ -n "$(git -C "$repo" status --porcelain)" ]; then
        echo "$repo"
    fi
done < <(find . -type d -name '.git' -print0)
