#!/usr/bin/env bash
# One conductor tick: allocate manifest + prepare isolation paths.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

manifest="$("$ROOT/scripts/allocate-next.sh")"
echo "$manifest" | jq .

mode="$(echo "$manifest" | jq -r '.mode')"
count="$(echo "$manifest" | jq '.runs | length')"

if [[ "$count" -eq 0 ]]; then
  echo "conductor: queue empty"
  exit 0
fi

echo "$manifest" | jq -c '.runs[]' | while read -r run; do
  rt="$(echo "$run" | jq -r '.runType')"
  sid="$(echo "$run" | jq -r '.storyId')"
  kind="$(echo "$run" | jq -r '.isolation.kind')"
  if [[ "$rt" == "implement" ]] && [[ "$kind" == "worktree" ]]; then
    "$ROOT/scripts/orchestrator/worktree-create.sh" "$sid" || true
  fi
done

echo "---"
echo "Conductor: read skill factory-conductor. Dispatch each run in manifest."
echo "After implement commits: isolated blocking review via ./scripts/factory-review-prompt.sh <sha> <storyId>"
if [[ "$mode" == "parallel-wave" ]]; then
  echo "Barrier: merge worktree branches → integration branch → ./scripts/verify.sh before reviews."
fi