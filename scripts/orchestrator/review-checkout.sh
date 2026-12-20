#!/usr/bin/env bash
# Read-only detached worktree at commit SHA for isolated review.
# Usage: review-checkout.sh <sha> [story-id]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SHA="${1:?commit sha}"
SID="${2:-review}"

WT_BASE="$(jq -r '.orchestrator.worktreeBase // ".factory/worktrees"' "$ROOT/factory/policy.json")"
DIR="$ROOT/$WT_BASE/.review-$SID-$SHA"

if [[ -d "$DIR" ]]; then
  echo "$DIR"
  exit 0
fi

mkdir -p "$(dirname "$DIR")"
git -C "$ROOT" worktree add --detach "$DIR" "$SHA"
echo "$DIR"