#!/usr/bin/env bash
# Isolated review verdict artifact (required before mark-story-complete when policy enabled).
# Usage: record-review.sh US-XXX APPROVE|REWORK <sha> "summary one line"
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
POLICY="$ROOT/factory/policy.json"
ID="${1:?}"
VERDICT="${2:?}"
SHA="${3:?}"
SUMMARY="${4:?}"

DIR="$(jq -r '.review.artifactsDir // "factory/orchestrator/reviews"' "$POLICY")"
mkdir -p "$ROOT/$DIR"

ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
out="$ROOT/$DIR/$ID.json"

jq -n \
  --arg id "$ID" \
  --arg verdict "$VERDICT" \
  --arg sha "$SHA" \
  --arg summary "$SUMMARY" \
  --arg ts "$ts" \
  '{
    storyId: $id,
    verdict: $verdict,
    commitSha: $sha,
    summary: $summary,
    recordedAt: $ts,
    reviewerIsolated: true,
    readOnlyArtifact: true
  }' >"$out"

echo "review recorded: $out ($VERDICT)"
"$ROOT/scripts/log-decision.sh" review "$VERDICT $ID" "$SUMMARY" "$SHA" "$VERDICT"