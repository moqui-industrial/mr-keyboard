#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/android"
base=$(cat ../upstream.rev)
[[ $(git rev-parse HEAD) == "$base" ]] || { echo "Checkout differs from upstream.rev" >&2; exit 1; }
if [[ $# == 0 ]]; then
    git fetch --no-tags origin master
    target=$(git rev-parse FETCH_HEAD)
else
    target=$1
    [[ $# == 1 && $target =~ ^[0-9a-f]{40}$ ]] || { echo "Supply one reviewed commit SHA" >&2; exit 1; }
    git merge-base --is-ancestor "$target" origin/master
fi
git merge-base --is-ancestor "$base" "$target" || { echo "Upstream history diverged" >&2; exit 1; }
if [[ $base == "$target" ]]; then echo "FUTO is current at $base"; exit 0; fi
git log --format='%H %s' "$base..$target"
git diff --stat "$base" "$target"
# Test the patch against upstream without disturbing the edited source or index.
tmp=$(mktemp -d)
trap 'rm -f "$tmp/index" "$tmp/index.lock" && rmdir "$tmp"' EXIT
GIT_INDEX_FILE="$tmp/index" git read-tree "$target"
GIT_INDEX_FILE="$tmp/index" git apply --cached --check ../android.patch
if [[ $# == 0 ]]; then
    echo "Review git -C android diff HEAD $target before running ./upstream.sh $target"
    exit 0
fi
git diff --binary --ignore-submodules=dirty HEAD | cmp - ../android.patch
git checkout --quiet --detach "$target"
printf '%s\n' "$target" > ../upstream.rev
git apply --reverse --check ../android.patch
