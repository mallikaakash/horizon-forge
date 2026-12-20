---
name: factory-long-horizon
description: >-
  Run until the compound exit predicate is true using factory/playbooks/autonomous-run.md
  and Cursor /loop. Use for overnight or minimal-interaction completion.
---

# Factory long horizon

## Before starting

- User already said **Approved** (factory-approve) unless they only want the loop without a fresh approve
- `factory/PHASE` is `execute` or `optimize`
- `tasks/prd.json` exists with incomplete stories **or** metrics milestones
- User opted in ("run until done", "long horizon", overnight)

## Exit predicate

All must hold:

```bash
jq '[.userStories[].passes] | all' tasks/prd.json
./scripts/verify.sh
# if tasks/metrics.json exists:
jq '[.milestones[].passes] | all' tasks/metrics.json
```

Or `./scripts/factory-predicate.sh` exits 0.

## Setup

1. Paste `factory/LONG_HORIZON_PROMPT.md` after `/loop` (interval from `factory/policy.json`, default `45m`).
2. Read `factory/playbooks/autonomous-run.md` each session.

## Each iteration

1. Run **factory-conductor** tick: `./scripts/factory-conductor-step.sh` → manifest.
2. Dispatch implement (blocking or background per manifest) → barrier if wave → **isolated review** each story → `mark-story-complete` when APPROVE + verify.
3. Milestones: eval-optimize playbook (blocking, frozen eval).
4. `./scripts/log-decision.sh` with phase `loop` and whether predicate moved.
5. At most **one** new story `passes: true` per iteration unless story documents batching.

## Autonomous policy (`factory/policy.json`)

- No `AskQuestion` for reversible engineering choices.
- Never relax the predicate.
- Surface **dead ends** with evidence — do not fake `FACTORY COMPLETE`.

## Stop

- Predicate met → `FACTORY COMPLETE` + jq + verify output.
- Blocked → what failed, what human must decide.