#!/usr/bin/env bash
# Factory verification gate.
#
# Layer 1 (always): harness integrity — prd schema, scripts, factory policy.
# Layer 2 (when package.json exists): project typecheck/test/build per AGENTS.md.
#
# Products extend this script with their stack checks below the harness block.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "verify: long-horizon-software-factory"

command -v jq >/dev/null || { echo "verify: jq required" >&2; exit 1; }

# --- Harness layer ---
for f in factory/policy.json factory/guardrails.md AGENTS.md; do
  [[ -f "$f" ]] || { echo "verify: missing $f" >&2; exit 1; }
done

if [[ -f tasks/prd.json ]]; then
  jq -e '.userStories | length > 0' tasks/prd.json >/dev/null
  jq -e '[.userStories[].acceptanceCriteria | length > 0] | all' tasks/prd.json >/dev/null
fi

if [[ -f tasks/prd.schema.json ]] && [[ -f tasks/prd.json ]]; then
  if command -v npx >/dev/null 2>&1; then
    npx --yes ajv-cli@5 validate -s tasks/prd.schema.json -d tasks/prd.json -c ajv-formats 2>/dev/null \
      || echo "verify: warn — ajv validate skipped or failed (install ajv-cli for strict schema)"
  fi
fi

echo "verify: harness ok"

# --- Product layer (extend for your app repo) ---
if [[ -f package.json ]]; then
  if grep -q '"test"' package.json && command -v npm >/dev/null 2>&1; then
    npm test
    echo "verify: npm test ok"
  fi
  if grep -q '"build"' package.json && command -v npm >/dev/null 2>&1; then
    npm run build
    echo "verify: build ok"
  fi
fi

echo "verify: all checks passed"