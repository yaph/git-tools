#!/bin/bash
# Lists Git repositories under the current directory, sorted by last commit date (newest first).

mapfile -d '' git_dirs < <(find . -type d -name ".git" -print0)

if [ ${#git_dirs[@]} -eq 0 ]; then
    echo "No Git repositories found." >&2
    exit 1
fi

for git_dir in "${git_dirs[@]}"; do
    repo_path=$(dirname "$git_dir")
    date=$(git -C "$repo_path" log -1 --format="%cd" --date=format:"%Y-%m-%d %H:%M:%S" 2>/dev/null)
    [ -n "$date" ] && printf '%s %s\n' "$date" "$repo_path"
done | sort -rk1,2
