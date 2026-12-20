# Playbook: autonomous-run

**Goal:** Drive to a checkable exit predicate without stopping early.

## Exit predicate (default)

```text
jq '[.userStories[].passes] | all' tasks/prd.json  →  true
AND ./scripts/verify.sh exits 0
```

Compound missions may add `tasks/metrics.json` — see `factory/LONG_HORIZON_PROMPT.md`.

## Rules

1. State the predicate before iteration 1; **never relax** it to declare victory.
2. Wake: Cursor `/loop` at interval in `factory/policy.json.loopInterval`.
3. Each iteration: at most **one** new `passes: true` unless the story documents batched verification.
4. Smallest change justified by evidence; revert changes that did not advance the predicate.
5. Sequence verifiable units; checkpoint every iteration in `factory/decisions.tsv` via `./scripts/log-decision.sh`.
6. Read `factory/guardrails.md` every iteration.
7. **No `AskQuestion`** for reversible engineering choices (`factory/policy.json`). Surface only: irreversible ops, genuine product preference with no experiment, or **dead end** with evidence.
8. Stop when predicate met → reply `FACTORY COMPLETE` with jq + verify output.

Mid-run: fix broken verifiers, flaky tests, and harness typos — log as separate commits; return to predicate.