#!/bin/bash
# Update (pull and push) all Git repositories found in the current directory and its subdirectories.
set -uo pipefail

gh_user=${1:-"yaph"}

update_repo() {
    local repo_dir="$1"
    echo "Updating $repo_dir"

    if ! git -C "$repo_dir" pull; then
        echo "Pull failed in $repo_dir. Skipping..."
        return
    fi

    local remote
    remote=$(git -C "$repo_dir" remote get-url origin 2>/dev/null) || {
        echo "No origin remote in $repo_dir. Skipping push..."
        return
    }

    if [[ "$remote" == "git@github.com:"* ]] && [[ "$remote" != "git@github.com:$gh_user/"* ]]; then
        echo "Won't push to $remote (not owned by $gh_user). Skipping..."
    else
        echo "Pushing $repo_dir"
        git -C "$repo_dir" push || echo "Push failed in $repo_dir."
    fi
}

# -prune prevents descending into .git internals; adjust -maxdepth to match your directory depth
while IFS= read -r git_dir; do
    update_repo "$(dirname "$git_dir")"
done < <(find "$(pwd)" -name .git -type d -prune)
