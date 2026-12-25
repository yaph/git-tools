#!/bin/bash
# Finds git repos under the current directory and runs git gc on each.
while IFS= read -r -d '' gitdir; do
    repo=$(dirname "$gitdir")
    echo "$repo"
    git -C "$repo" gc
done < <(find . -type d -name '.git' -print0)
