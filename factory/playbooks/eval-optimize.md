# Playbook: eval-optimize

**Goal:** Improve a metric on a **frozen** golden set without contaminating eval.

1. Confirm `eval/golden/<version>/manifest.json` seal unchanged (story `goldenRef`).
2. Run `./scripts/eval.sh` — writes `factory/evidence/eval-<sha>.json`. **Do not edit** `eval/run.*` in this playbook unless story id owns harness maintenance.
3. One hypothesis per iteration (config, prompt, retrieval params). Measure with same golden version.
4. **Ratchet:** keep iff primary metric improves; else `git revert` the hypothesis commit.
5. Log each attempt in `factory/decisions.tsv` (hypothesis, before, after, kept/reverted).
6. Stop at milestone predicate in `tasks/metrics.json` or `maxOptimizeIterations` in policy → surface plateau.

Failure taxonomy in evidence → spawn **implement** stories (`kind: bug` or `feature`), not silent prompt tweaks only.