#!/usr/bin/env bash
# Create isolated implement worktree for a story.
# Usage: worktree-create.sh US-XXX [base-branch]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
POLICY="$ROOT/factory/policy.json"
ID="${1:?story id}"
BASE="${2:-}"

command -v git >/dev/null || { echo "git required" >&2; exit 1; }

WT_BASE="$(jq -r '.orchestrator.worktreeBase // ".factory/worktrees"' "$POLICY")"
DIR="$ROOT/$WT_BASE/$ID"
BRANCH="factory/$ID"

if [[ -f "$ROOT/tasks/prd.json" ]]; then
  main_branch="$(jq -r '.branchName // empty' "$ROOT/tasks/prd.json")"
  [[ -n "$main_branch" ]] && BASE="${BASE:-$main_branch}"
fi
BASE="${BASE:-main}"

mkdir -p "$(dirname "$DIR")"
if [[ -d "$DIR" ]]; then
  echo "worktree exists: $DIR"
  exit 0
fi

git -C "$ROOT" fetch origin 2>/dev/null || true
if ! git -C "$ROOT" show-ref --verify --quiet "refs/heads/$BRANCH"; then
  if git -C "$ROOT" show-ref --verify --quiet "refs/heads/$BASE"; then
    git -C "$ROOT" branch "$BRANCH" "$BASE" 2>/dev/null || git -C "$ROOT" branch -f "$BRANCH" HEAD
  else
    git -C "$ROOT" branch "$BRANCH" HEAD
  fi
fi

git -C "$ROOT" worktree add "$DIR" "$BRANCH"
echo "$DIR"