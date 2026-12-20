#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

PHASE="$(cat factory/PHASE 2>/dev/null || echo unknown)"
echo "PHASE=$PHASE"

if [[ -f tasks/prd.json ]]; then
  jq -r '
    .userStories
    | "stories: \(map(select(.passes)) | length)/\(length) complete"
  ' tasks/prd.json
  NEXT="$("$ROOT/scripts/pick-next-story.sh" 2>/dev/null || true)"
  [[ -n "$NEXT" ]] && echo "next story: $NEXT"
fi

if [[ -f tasks/metrics.json ]]; then
  jq -r '
    .milestones
    | "milestones: \(map(select(.passes)) | length)/\(length) complete"
  ' tasks/metrics.json 2>/dev/null || true
fi

"$ROOT/scripts/factory-predicate.sh" && echo "predicate: MET" || echo "predicate: not met"