# Long-horizon software factory (agent instructions)

This repository **is** the factory harness. Application code for products you build may live in the same repo or a worktree; these rules always apply during factory runs.

## Phases

| `factory/PHASE` | Meaning |
|-----------------|--------|
| `architect` | Spec clarification only — no feature implementation |
| `execute` | Implement `tasks/prd.json` stories one at a time |
| `optimize` | Metric / eval hillclimb (`tasks/metrics.json`) when present |

Read `factory/PHASE` at the start of every run.

## Mandatory reads (every implementation run)

1. `factory/guardrails.md`
2. `factory/policy.json`
3. `tasks/prd.json` (or the story prompt from `./scripts/factory-prompt.sh`)
4. `docs/ARCHITECTURE.md` when it exists for the product
5. Relevant rows in `factory/decisions.tsv` (last 10)

## Gates (non-negotiable)

- **`./scripts/verify.sh`** must exit 0 before `./scripts/mark-story-complete.sh`.
- Do not set `passes: true` by hand in `tasks/prd.json`.
- Do not edit `eval/run.*` or sealed `eval/golden/**/manifest.json` during optimize stories unless the story explicitly owns golden promotion.
- Append pitfalls to `factory/guardrails.md` when the same mistake could recur.

## Principles (in-repo, not external plugins)

Read before multi-step work:

- `factory/principles/sequence-verifiable-units.md`
- `factory/principles/prove-it-works.md`
- `factory/principles/fix-root-causes.md`

## Playbooks

Story field `playbook` or `kind` maps via `factory/policy.json`. Playbook bodies live in `factory/playbooks/*.md`.

## Skills (Cursor)

Use project skills under `.cursor/skills/`:

| Skill | When |
|-------|------|
| `factory-spec` | Mission start — in-chat PRD clarification |
| `factory-approve` | User says `Approved` → stories + execute + first run |
| `factory-stories` | Used inside factory-approve (or manual regen) |
| `factory-conductor` | Allocate, dispatch, barriers, isolated review |
| `factory-review` | Fresh subagent only — read-only review at SHA |
| `factory-run` | Single implement worker (usually spawned by conductor) |
| `factory-long-horizon` | Loop until predicate true |

Entry: `factory/START.md`. Orchestrator: `docs/ORCHESTRATOR.md`.

## Long horizon

Paste `factory/LONG_HORIZON_PROMPT.md` after Cursor **`/loop`** (interval per `factory/policy.json`). No external factory plugins required.