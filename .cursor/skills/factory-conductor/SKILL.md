---
name: factory-conductor
description: >-
  In-house orchestrator: allocate work from prd.json, dispatch blocking or
  background implement subagents with isolation (worktree, clone, sandbox, cloud),
  enforce isolated review before story complete. Use for factory runs, long horizon,
  or when user asks to conduct or orchestrate agents.
---

# Factory conductor

**You are the conductor.** You do not implement product code. You allocate, dispatch, merge at barriers, and enforce gates.

Read `factory/policy.json` and `docs/ORCHESTRATOR.md` every session.

## Tick start

```bash
./scripts/factory-conductor-step.sh
```

Parse the JSON **manifest**. For each entry in `runs`, dispatch as below.

## Isolation for **implement** runs

| `isolation.kind` | Setup |
|------------------|--------|
| `worktree` | `./scripts/orchestrator/worktree-create.sh <storyId>` → work in that path |
| `clone` | Fresh clone under `.factory/clones/<storyId>` (manual or script); branch `factory/<storyId>` |
| `sandbox` | `HORIZON_RUNNER=sandbox` — Sandcastle/Docker runner; no host writes |
| `cloud` | **Blocking or background** Cursor cloud subagent (`/in-cloud`); separate VM |

Record each dispatch:

```bash
./scripts/orchestrator/record-run.sh implement <storyId> <kind> "<optional-session-note>"
```

### Dispatch implement

- **blocking** (`subagent.runInBackground: false`): spawn **one** `generalPurpose` subagent with `./scripts/factory-prompt.sh <storyId>` + manifest isolation path. Wait for result before next implement in sequential mode.
- **non-blocking** (`runInBackground: true`): spawn parallel workers; **do not** start barrier until all return or fail.

Implement subagents may commit on their branch/worktree only.

## Parallel wave **barrier**

When `manifest.mode == "parallel-wave"`:

1. Merge each `factory/<storyId>` into `branchName` from `prd.json` (resolve conflicts in a **new** blocking implement run if needed).
2. `./scripts/verify.sh` on integration branch at repo root.
3. Then **isolated review** per story (below).

## Isolated **review** (mandatory)

After implement commits at SHA `S` for story `US-XXX`:

1. **Never** review in the same subagent/session that implemented.
2. Spawn a **new blocking** subagent (`generalPurpose` or `bug-fix` reviewer mindset):

```bash
./scripts/factory-review-prompt.sh S US-XXX
```

3. Reviewer follows **factory-review** skill — read-only artifact only.
4. Verdict via `record-review.sh`. **REWORK** → new isolated implement run; do not `mark-story-complete`.

Policy flags in `factory/policy.json` → `review.*` are hard requirements.

## Complete story

Only after **APPROVE** review artifact + green verify:

```bash
./scripts/mark-story-complete.sh US-XXX
```

## Eval / optimize

`runType: eval` — blocking, frozen checkout, playbook `eval-optimize`. No parallel with product edits on same paths.

## Failure

- Worker `BLOCKED` → log `decisions.tsv`, skip or escalate human.
- Circuit: after `maxReworkPerStory` REWORK cycles, stop and report.