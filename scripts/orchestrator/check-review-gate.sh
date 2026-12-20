#!/usr/bin/env bash
# Exit 0 if isolated review APPROVE exists for story at current HEAD (or given sha).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
POLICY="$ROOT/factory/policy.json"
ID="${1:?}"
WANT_SHA="${2:-$(git -C "$ROOT" rev-parse HEAD)}"

if [[ "$(jq -r '.review.requireApprovalBeforeComplete // false' "$POLICY")" != "true" ]]; then
  exit 0
fi

DIR="$(jq -r '.review.artifactsDir // "factory/orchestrator/reviews"' "$POLICY")"
FILE="$ROOT/$DIR/$ID.json"

[[ -f "$FILE" ]] || { echo "review gate: missing $FILE" >&2; exit 1; }
jq -e --arg sha "$WANT_SHA" 'select(.verdict == "APPROVE" and .reviewerIsolated == true and .commitSha == $sha)' "$FILE" >/dev/null \
  || { echo "review gate: no isolated APPROVE for $ID at $WANT_SHA" >&2; exit 1; }
echo "review gate: ok"