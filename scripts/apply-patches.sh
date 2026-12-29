#!/bin/bash
# Applies the platform patches of this port to a synced source tree.
#
#   scripts/apply-patches.sh ~/android/lineage
#
# Every patched repository gets the branch "xz2c". The script checks that all of them are clean
# before it changes anything, and stops at the first patch that does not apply.
set -euo pipefail

tree=$(realpath "${1:?usage: apply-patches.sh SOURCE_TREE}")
patches=$(realpath "$(dirname "$0")/../patches")
branch=xz2c

[ -d "$tree/.repo" ] || { echo "$tree is not a repo source tree"; exit 1; }
mapfile -t repos < <(cd "$patches" && find . -name '*.patch' -printf '%h\n' | sort -u | sed 's#^\./##')

for r in "${repos[@]}"; do
    [ -d "$tree/$r" ] || { echo "missing repository: $r (run repo sync)"; exit 1; }
    if git -C "$tree/$r" show-ref -q --verify "refs/heads/$branch"; then
        echo "$r already has a branch named $branch. Remove it with: repo abandon $branch"; exit 1
    fi
    [ -z "$(git -C "$tree/$r" status --porcelain)" ] || { echo "$r has local changes"; exit 1; }
done

for r in "${repos[@]}"; do
    echo "== $r"
    git -C "$tree/$r" checkout -q -b "$branch"
    if ! git -C "$tree/$r" am -q --3way "$patches/$r"/*.patch; then
        git -C "$tree/$r" am --abort
        echo "FAILED in $r. The source has moved: use the pinned manifest, see BUILDING.md"; exit 1
    fi
done
echo "All patches applied to ${#repos[@]} repositories."
