# Eval lane (immutable)

- **`run.py`** — orchestrator-owned; agents must not edit unless story id explicitly maintains eval harness.
- **`golden/vN/manifest.json`** — versioned, frozen dataset pointer for benchmarks.
- **`./scripts/eval.sh`** — writes `factory/evidence/eval-<sha>.json`.

Optimize stories use playbook `factory/playbooks/eval-optimize.md`.