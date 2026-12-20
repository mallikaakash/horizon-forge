#!/usr/bin/env bash
# Emit agent instructions for one prd.json story (no external plugins).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PRD="$ROOT/tasks/prd.json"
CFG="$ROOT/factory/policy.json"
ID="${1:-}"

command -v jq >/dev/null || { echo "jq required" >&2; exit 1; }
[[ -f "$PRD" ]] || { echo "missing $PRD" >&2; exit 1; }

if [[ -z "$ID" ]]; then
  ID="$("$ROOT/scripts/pick-next-story.sh")"
fi
[[ -n "$ID" ]] || { echo "no eligible story" >&2; exit 1; }

DEFAULT_PB="feature"
if [[ -f "$CFG" ]]; then
  DEFAULT_PB="$(jq -r '.storyPlaybookDefault // "feature"' "$CFG")"
fi

STORY="$(jq -c --arg id "$ID" '.userStories[] | select(.id == $id)' "$PRD")"
[[ -n "$STORY" ]] || { echo "story not found: $ID" >&2; exit 1; }

TITLE="$(echo "$STORY" | jq -r '.title')"
DESC="$(echo "$STORY" | jq -r '.description // ""')"
KIND="$(echo "$STORY" | jq -r '.kind // empty')"
PB="$(echo "$STORY" | jq -r '.playbook // empty')"
if [[ -z "$PB" ]] && [[ -n "$KIND" ]] && [[ -f "$CFG" ]]; then
  PB="$(jq -r --arg k "$KIND" '.playbookByStoryKind[$k] // empty' "$CFG")"
fi
[[ -z "$PB" ]] && PB="$DEFAULT_PB"

PLAYBOOK_PATH="factory/playbooks/${PB}.md"
[[ -f "$ROOT/$PLAYBOOK_PATH" ]] || PLAYBOOK_PATH="factory/playbooks/feature.md"

CRITERIA="$(echo "$STORY" | jq -r '.acceptanceCriteria[] | "- " + .')"

cat <<EOF
# Factory run — story ${ID}

Read skill **factory-run** and playbook **${PLAYBOOK_PATH}**.

**Title:** ${TITLE}

${DESC}

## Acceptance criteria (all required)

${CRITERIA}

## Principles (read before coding)

- factory/principles/sequence-verifiable-units.md
- factory/principles/prove-it-works.md
$([[ "$PB" == "bug-fix" ]] && echo "- factory/principles/fix-root-causes.md")

## Mandatory gates

1. \`factory/guardrails.md\` — follow and append if you hit a recurring pitfall
2. \`./scripts/verify.sh\` exits 0
3. \`./scripts/mark-story-complete.sh ${ID}\`
4. \`./scripts/log-decision.sh implement "completed ${ID}" "story acceptance met" "<commit-sha>" "passes true"\`
5. Append \`factory/progress.txt\`

Implement **only** this story. No scope creep.
EOF