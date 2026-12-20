# Architecture — factory harness (meta)

This document describes **the factory harness**, not a product built by it.

## Components

| Component | Location | Responsibility |
|-----------|----------|----------------|
| Orchestrator hints | `factory/LONG_HORIZON_PROMPT.md`, `/loop` | Predicate-driven wake |
| Planner | `pick-next-task.sh`, `pick-next-story.sh` | Next story/milestone |
| Policy | `factory/policy.json` | Playbooks, autonomous rules |
| Gates | `scripts/verify.sh`, `mark-story-complete.sh` | Deterministic done |
| Evidence | `factory/evidence/`, `decisions.tsv` | Metrics + audit |
| Agent skills | `.cursor/skills/factory-*` | Spec, stories, run, verify |

## Phase machine

`architect` → `execute` → optional `optimize` (eval/metrics queue).

Products add their own sections below this harness when this repo hosts app code.