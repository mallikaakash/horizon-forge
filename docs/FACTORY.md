# Operating the factory

This repo ships a **self-contained** long-horizon harness. Verification, guardrails, spec clarification, story generation, playbooks, and decision logging live **in-tree** — not in external plugins.

## Quick start

| Step | Action |
|------|--------|
| 1 | `factory/PHASE` = `architect` → skill **factory-spec** → `docs/PRD.md` |
| 2 | User says **PRD approved** → skill **factory-stories** → `tasks/prd.json` |
| 3 | Set `factory/PHASE` to `execute` |
| 4 | One story: `./scripts/factory-prompt.sh` + skill **factory-run** |
| 5 | Overnight: `/loop 45m` + paste `factory/LONG_HORIZON_PROMPT.md` + **factory-long-horizon** |

## Commands

```bash
./scripts/factory-status.sh      # phase, queue, predicate
./scripts/pick-next-task.sh      # story:US-00N or milestone:...
./scripts/factory-prompt.sh      # print instructions for next story
./scripts/verify.sh              # gate (harness + product)
./scripts/factory-predicate.sh   # exit 0 if mission complete
```

## Layout

| Path | Role |
|------|------|
| `factory/policy.json` | Playbook defaults, loop interval, autonomous rules |
| `factory/playbooks/` | Implementation ceremonies (feature, bug-fix, autonomous-run, …) |
| `factory/principles/` | Verification discipline |
| `factory/guardrails.md` | Pitfalls — append-only culture |
| `factory/decisions.tsv` | Audit trail |
| `.cursor/skills/factory-*` | Agent skills |

## Extending verify

Edit `scripts/verify.sh` **below** the harness block for your stack (pnpm, pytest, etc.). Stories should cite `./scripts/verify.sh exits 0` in acceptance criteria.

## Eval lane

Add `eval/run.py`, golden manifests, and `tasks/metrics.json`. Use `kind: eval` stories and `eval-optimize` playbook.

See `docs/CONCEPTUAL_ARCHITECTURE.md` for hybrid trigger + loop design.