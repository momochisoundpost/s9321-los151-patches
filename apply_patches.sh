#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOS_ROOT="${1:-$(pwd)}"
PATCH_ROOT="$SCRIPT_DIR/patches"

if [ ! -d "$LOS_ROOT/.repo" ] && [ ! -d "$LOS_ROOT/frameworks/base" ]; then
    echo "Usage: $0 <path-to-lineageos-15.1-tree>" >&2
    echo "Error: '$LOS_ROOT' does not look like a LineageOS 15.1 source tree." >&2
    exit 1
fi

PATCH_REPOS=(
    "frameworks/av"
    "frameworks/base"
    "frameworks/native"
    "hardware/broadcom/wlan"
    "hardware/interfaces"
    "hardware/ril"
    "lineage-sdk"
    "packages/apps/Dialer"
    "packages/apps/LineageParts"
    "packages/apps/Trebuchet"
    "system/ca-certificates"
    "system/connectivity/wificond"
    "system/core"
    "system/netd"
    "vendor/lineage"
)

applied=0
for repo in "${PATCH_REPOS[@]}"; do
    target="$LOS_ROOT/$repo"
    pdir="$PATCH_ROOT/$repo"
    if [ ! -d "$target" ]; then
        echo "ERROR: Missing target repo: $target" >&2
        exit 1
    fi
    if [ ! -d "$pdir" ]; then
        echo "WARNING: No patches directory for $repo, skipping."
        continue
    fi
    echo "==> Applying patches to $repo"
    for p in "$pdir"/*.patch; do
        [ -e "$p" ] || continue
        subj="$(grep -m1 '^Subject: ' "$p" | sed 's/^Subject: \[PATCH[^]]*\] //')"
        if git -C "$target" log --oneline -n 50 | grep -Fq "$subj"; then
            echo "    [skip] Already applied: $subj"
            continue
        fi
        git -C "$target" am --3way "$p"
        applied=$((applied + 1))
    done
done

echo "Done! Applied $applied new patch(es) across ${#PATCH_REPOS[@]} repositories."
