#!/usr/bin/env bash
# After agent wrote docs/PRD.md and tasks/prd.json — flip to execute.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

command -v jq >/dev/null || { echo "factory-approve: jq required" >&2; exit 1; }

[[ -f docs/PRD.md ]] || { echo "factory-approve: missing docs/PRD.md" >&2; exit 1; }
[[ -f tasks/prd.json ]] || { echo "factory-approve: missing tasks/prd.json (run factory-stories first)" >&2; exit 1; }

jq -e '.userStories | length > 0' tasks/prd.json >/dev/null
jq -e '[.userStories[].acceptanceCriteria | length > 0] | all' tasks/prd.json >/dev/null

printf 'execute\n' > factory/PHASE
"$ROOT/scripts/verify.sh"

echo "factory-approve: PHASE=execute, queue ready ($(jq '.userStories | length' tasks/prd.json) stories)"