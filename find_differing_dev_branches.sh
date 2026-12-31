#!/usr/bin/env bash
set -euo pipefail

resolve_main_ref() {
    local repo="$1"
    for ref in refs/heads/main refs/heads/master refs/remotes/origin/main refs/remotes/origin/master; do
        if git -C "$repo" show-ref --verify --quiet "$ref"; then
            printf '%s\n' "$ref"
            return 0
        fi
    done
    return 1
}

while IFS= read -r -d '' gitdir; do
    repo="${gitdir%/.git}"

    git -C "$repo" show-ref --verify --quiet refs/heads/dev || continue
    main_ref="$(resolve_main_ref "$repo")" || continue

    # 1) Commit divergence (behind<TAB>ahead)
    counts="$(git -C "$repo" rev-list --left-right --count "${main_ref}...refs/heads/dev")"
    behind="${counts%%$'\t'*}"
    ahead="${counts##*$'\t'}"

    # 2) Content/tree difference
    content_diff="same"
    if ! git -C "$repo" diff --quiet "$main_ref" refs/heads/dev; then
        content_diff="diff"
    fi

    if [ "$behind" -gt 0 ] || [ "$ahead" -gt 0 ] || [ "$content_diff" = "diff" ]; then
        printf '%s  (%s vs dev: -%s/+%s, tree: %s)\n' \
            "$repo" "${main_ref#refs/}" "$behind" "$ahead" "$content_diff"
    fi
done < <(find . -name '.git' -prune -print0)