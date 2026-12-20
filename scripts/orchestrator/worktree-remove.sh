#!/usr/bin/env bash
# Remove implement worktree for a story.
# Usage: worktree-remove.sh US-XXX
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
POLICY="$ROOT/factory/policy.json"
ID="${1:?story id}"

WT_BASE="$(jq -r '.orchestrator.worktreeBase // ".factory/worktrees"' "$POLICY")"
DIR="$ROOT/$WT_BASE/$ID"

[[ -d "$DIR" ]] || exit 0
git -C "$ROOT" worktree remove --force "$DIR" 2>/dev/null || rm -rf "$DIR"
git -C "$ROOT" branch -D "factory/$ID" 2>/dev/null || true
echo "removed worktree $ID"