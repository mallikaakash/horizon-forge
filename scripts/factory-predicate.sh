#!/usr/bin/env bash
# Exit 0 when long-horizon exit predicate is satisfied.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

[[ -f tasks/prd.json ]] || exit 1
jq -e '[.userStories[].passes] | all' tasks/prd.json >/dev/null

"$ROOT/scripts/verify.sh" >/dev/null

if [[ -f tasks/metrics.json ]]; then
  jq -e '[.milestones[].passes] | all' tasks/metrics.json >/dev/null
fi

exit 0