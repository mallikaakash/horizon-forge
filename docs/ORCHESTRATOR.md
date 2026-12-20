# In-house orchestrator

The conductor is **in-agent** (`factory-conductor` skill) plus **deterministic** scripts. No external pstack plugin.

## Architecture

```mermaid
flowchart TB
  A[allocate-next.sh] --> M[Run manifest JSON]
  M --> I[Implement runs]
  I --> W[worktree / clone / sandbox / cloud]
  I --> B{Barrier?}
  B -->|parallel-wave| V[merge + verify.sh]
  B -->|sequential| R
  V --> R[Isolated review subagent]
  R --> RC[record-review.sh APPROVE]
  RC --> MC[mark-story-complete.sh]
```

## Commands

| Script | Role |
|--------|------|
| `./scripts/allocate-next.sh` | JSON manifest: sequential or parallel-wave |
| `./scripts/factory-conductor-step.sh` | Allocate + create worktrees |
| `./scripts/orchestrator/worktree-create.sh` | Implement isolation |
| `./scripts/orchestrator/review-checkout.sh` | **Read-only** tree at SHA for review |
| `./scripts/factory-review-prompt.sh` | Brief for **new** review subagent |
| `./scripts/orchestrator/record-review.sh` | Verdict artifact (gate) |
| `./scripts/orchestrator/check-review-gate.sh` | Blocks `mark-story-complete` without APPROVE |

## Isolation tactics

| Kind | Env | Implement | Review |
|------|-----|-----------|--------|
| `worktree` | default | `.factory/worktrees/<storyId>` | `.factory/worktrees/.review-<id>-<sha>` detached |
| `clone` | `HORIZON_RUNNER=clone` | `.factory/clones/<storyId>` | detached checkout at SHA |
| `sandbox` | `HORIZON_RUNNER=sandbox` | container FS | read-only mount at SHA |
| `cloud` | `HORIZON_RUNNER=cloud` | remote VM subagent | **new** remote/blocking review subagent |

**Reviewer is always isolated:** fresh context, read-only artifact, separate subagent (`factory/policy.json` → `review`).

## Parallel waves

Stories may run in parallel only when **all** hold:

- `allocation: "parallel-ok"`
- same `parallelGroup`
- disjoint `filesHint` arrays
- count ≤ `orchestrator.parallelMax`

Allocator refuses overlapping `filesHint`. After workers finish → **merge-verify barrier** → **per-story isolated review**.

## Parallel metadata example

```json
{
  "id": "US-004",
  "allocation": "parallel-ok",
  "parallelGroup": "wave-docs",
  "filesHint": ["docs/guide-a.md"],
  "priority": 4,
  "passes": false
}
```

## Policy

`factory/policy.json` — `orchestrator`, `isolation`, `review` blocks. `requireApprovalBeforeComplete: true` enforces review artifacts.

## State

- `factory/orchestrator/state.json` — run log (`record-run.sh`)
- `factory/orchestrator/reviews/<US-XXX>.json` — latest verdict per story