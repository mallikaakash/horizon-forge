#!/usr/bin/env bash
# Emit isolated review instructions (spawn as NEW blocking subagent only).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SHA="${1:?commit sha}"
ID="${2:?story id}"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }
[[ -f "$ROOT/tasks/prd.json" ]] || exit 1

STORY="$(jq -c --arg id "$ID" '.userStories[] | select(.id == $id)' "$ROOT/tasks/prd.json")"
TITLE="$(echo "$STORY" | jq -r '.title')"
CRITERIA="$(echo "$STORY" | jq -r '.acceptanceCriteria[] | "- " + .')"
REVIEW_DIR="$("$ROOT/scripts/orchestrator/review-checkout.sh" "$SHA" "$ID")"
BASE="$(git -C "$ROOT" merge-base HEAD "$SHA" 2>/dev/null || echo "$SHA~1")"

cat <<EOF
# Isolated review — ${ID} @ ${SHA}

Read skill **factory-review** and playbook **factory/playbooks/review.md**.

**You are not the implementer.** Read-only on product code. Fresh subagent session only.

## Story: ${TITLE}

## Acceptance criteria
${CRITERIA}

## Frozen artifact

- Commit: \`${SHA}\`
- Read-only checkout: \`${REVIEW_DIR}\`
- Diff: \`git diff ${BASE}..${SHA}\` (from repo root)

## Allowed actions

- Inspect diff and read-only tree
- Run tests only to **verify** (do not fix)
- \`./scripts/orchestrator/record-review.sh ${ID} APPROVE|REWORK ${SHA} "one-line summary"\`

## Forbidden

- Editing source files to fix issues
- Same session that implemented this story
- \`mark-story-complete\` from this review session

Verdict REWORK → conductor spawns a **new** implement run with findings only.
EOF