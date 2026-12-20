# Long-horizon factory (paste body after Cursor `/loop`)

Read and follow skill **`factory-long-horizon`**. Playbook: **`factory/playbooks/autonomous-run.md`**.

**Exit predicate (non-negotiable):**

- `jq '[.userStories[].passes] | all' tasks/prd.json` is `true`
- `./scripts/verify.sh` exits 0
- If `tasks/metrics.json` exists: `jq '[.milestones[].passes] | all' tasks/metrics.json` is `true`

**Scope:** `factory/PHASE` must be `execute` or `optimize`. Pick next work via `./scripts/pick-next-task.sh`. Respect `dependsOn`. Follow `AGENTS.md`, `factory/guardrails.md`, `docs/ARCHITECTURE.md` when present.

**Per iteration:** read assigned playbook from `factory/playbooks/`; sequence verifiable units; `./scripts/verify.sh`; at most one new story `passes: true` unless story documents batching; `./scripts/log-decision.sh`; append `factory/progress.txt`.

**Stop:** predicate met → reply `FACTORY COMPLETE` with jq output + verify tail. Dead end → evidence + what human must decide (do not fake completion).