#!/usr/bin/env bash
# Emit JSON run manifest for the conductor (stdout).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PRD="$ROOT/tasks/prd.json"
POLICY="$ROOT/factory/policy.json"

command -v jq >/dev/null || { echo '{"error":"jq required"}' >&2; exit 1; }
[[ -f "$PRD" ]] || { echo '{"error":"missing prd.json"}' >&2; exit 1; }

RUNNER="${HORIZON_RUNNER:-$(jq -r '.orchestrator.defaultRunner // "worktree"' "$POLICY")}"
PARALLEL_MAX="$(jq -r '.orchestrator.parallelMax // 3' "$POLICY")"
WT_BASE="$(jq -r '.orchestrator.worktreeBase // ".factory/worktrees"' "$POLICY")"

uuid() {
  if command -v uuidgen >/dev/null 2>&1; then uuidgen | tr '[:upper:]' '[:lower:]'; else echo "run-$(date +%s)-$RANDOM"; fi
}

eligible_stories() {
  jq -c '
    [.userStories[] | select(.passes == false)] as $open |
    ($open | map(.id)) as $ids |
    $open
    | map(. + {
        blocked: (
          (.dependsOn // []) | map(. as $d | $ids | index($d)) | any(. != null)
        )
      })
    | map(select(.blocked == false))
    | sort_by(.priority)
  ' "$PRD"
}

# Returns 0 if two stories have overlapping filesHint
overlap() {
  local a="$1" b="$2"
  jq -e --argjson A "$a" --argjson B "$b" '
    (($A.filesHint // []) as $fa | ($B.filesHint // []) as $fb |
     (($fa | length) > 0 and ($fb | length) > 0) and
     ([$fa[] | select(. as $x | $fb | index($x))] | length > 0))
  ' >/dev/null 2>&1
}

eligible="$(eligible_stories)"
count="$(echo "$eligible" | jq 'length')"
[[ "$count" -gt 0 ]] || { echo '{"version":1,"mode":"sequential","barrier":null,"runs":[]}'; exit 0; }

# Try parallel wave: same parallelGroup, allocation parallel-ok, disjoint filesHint
wave_ids=""
first="$(echo "$eligible" | jq -c '.[0]')"
group="$(echo "$first" | jq -r '.parallelGroup // empty')"
alloc="$(echo "$first" | jq -r '.allocation // "sequential"')"

if [[ -n "$group" ]] && [[ "$alloc" == "parallel-ok" ]]; then
  candidates="$(echo "$eligible" | jq -c --arg g "$group" '[.[] | select(.parallelGroup == $g and ((.allocation // "sequential") == "parallel-ok"))]')"
  ccount="$(echo "$candidates" | jq 'length')"
  if [[ "$ccount" -gt 1 ]] && [[ "$ccount" -le "$PARALLEL_MAX" ]]; then
  safe=1
  mapfile -t arr < <(echo "$candidates" | jq -c '.[]')
  for i in "${!arr[@]}"; do
    for j in "${!arr[@]}"; do
      [[ "$i" -lt "$j" ]] || continue
      if overlap "${arr[$i]}" "${arr[$j]}"; then safe=0; break 2; fi
    done
  done
  if [[ "$safe" -eq 1 ]]; then
    wave_ids="$(echo "$candidates" | jq -r '.[].id' | paste -sd, -)"
  fi
  fi
fi

branch_prefix() {
  jq -r '.branchName // "factory/mvp"' "$PRD" | sed 's|/$||'
}

emit_implement_run() {
  local story_json="$1"
  local blocking="$2"
  local id bg path branch
  id="$(echo "$story_json" | jq -r '.id')"
  path="$ROOT/$WT_BASE/$id"
  branch="$(branch_prefix)/$id"

  if [[ "$RUNNER" == "clone" ]]; then
    path="$ROOT/$(jq -r '.orchestrator.cloneBase // ".factory/clones"' "$POLICY")/$id"
  fi

  if [[ "$blocking" == "true" ]]; then bg=false; else bg=true; fi

  jq -n \
    --arg runId "$(uuid)" \
    --arg storyId "$id" \
    --arg kind "$RUNNER" \
    --arg path "$path" \
    --arg branch "$branch" \
    --argjson blocking "$blocking" \
    --argjson bg "$bg" \
    '{
      runId: $runId,
      runType: "implement",
      storyId: $storyId,
      blocking: $blocking,
      subagent: { runInBackground: $bg, subagentType: "generalPurpose" },
      isolation: { kind: $kind, path: $path, branch: $branch, readOnly: false }
    }'
}

if [[ -n "$wave_ids" ]]; then
  IFS=',' read -ra IDS <<< "$wave_ids"
  runs="[]"
  for sid in "${IDS[@]}"; do
    st="$(echo "$eligible" | jq -c --arg id "$sid" '.[] | select(.id == $id)')"
    run="$(emit_implement_run "$st" false)"
    runs="$(echo "$runs" | jq -c --argjson r "$run" '. + [$r]')"
  done
  jq -n \
    --argjson runs "$runs" \
  --arg ids "$wave_ids" \
    '{
      version: 1,
      mode: "parallel-wave",
      barrier: { type: "merge-verify", storyIds: ($ids | split(",")) },
      runs: $runs
    }'
  exit 0
fi

st="$(echo "$eligible" | jq -c '.[0]')"
run="$(emit_implement_run "$st" true)"
jq -n --argjson run "$run" '{ version: 1, mode: "sequential", barrier: null, runs: [$run] }'