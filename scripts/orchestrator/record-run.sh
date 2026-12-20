#!/usr/bin/env bash
# Append run metadata for conductor audit.
# Usage: record-run.sh <runType> <storyId> <isolationKind> [implementSessionHint]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STATE="$ROOT/factory/orchestrator/state.json"
RUN_TYPE="${1:?}"
STORY="${2:?}"
KIND="${3:?}"
HINT="${4:-}"

mkdir -p "$(dirname "$STATE")"
ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

if [[ ! -f "$STATE" ]]; then
  echo '{"version":1,"runs":[]}' >"$STATE"
fi

tmp="$(mktemp)"
jq -c \
  --arg ts "$ts" \
  --arg rt "$RUN_TYPE" \
  --arg sid "$STORY" \
  --arg kind "$KIND" \
  --arg hint "$HINT" \
  '.runs += [{
    ts: $ts,
    runType: $rt,
    storyId: $sid,
    isolationKind: $kind,
    implementSessionHint: ($hint | if . == "" then null else . end)
  }]' "$STATE" >"$tmp"
mv "$tmp" "$STATE"
echo "recorded run: $RUN_TYPE $STORY"