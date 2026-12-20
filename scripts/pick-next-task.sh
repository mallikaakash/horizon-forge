#!/usr/bin/env bash
# Pick next factory unit: product story first, then metric milestone if in optimize phase.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PHASE_FILE="$ROOT/factory/PHASE"
PHASE="execute"
[[ -f "$PHASE_FILE" ]] && PHASE="$(tr -d '[:space:]' <"$PHASE_FILE")"

if [[ "$PHASE" == "architect" ]]; then
  echo "BLOCKED: factory/PHASE is architect — finish factory-spec and factory-stories first" >&2
  exit 2
fi

STORY="$("$ROOT/scripts/pick-next-story.sh" 2>/dev/null || true)"
if [[ -n "$STORY" ]]; then
  echo "story:$STORY"
  exit 0
fi

METRICS="$ROOT/tasks/metrics.json"
if [[ -f "$METRICS" ]] && [[ "$PHASE" == "optimize" || "$PHASE" == "execute" ]]; then
  MID="$(jq -r '
    [.milestones[] | select(.passes == false)] | sort_by(.priority) | .[0].id // empty
  ' "$METRICS" 2>/dev/null || true)"
  if [[ -n "$MID" ]]; then
    echo "milestone:$MID"
    exit 0
  fi
fi

exit 1