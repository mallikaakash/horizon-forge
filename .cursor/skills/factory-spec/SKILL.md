---
name: factory-spec
description: >-
  Phase 0 spec clarification: discovery interview, PRD.md, architecture
  boundaries, blocking questions. Use before tasks/prd.json exists, when refining
  MVP scope, or when factory/PHASE is architect. Do not implement product features.
---

# Factory spec clarification

**You are the architect, not the builder.** `factory/PHASE` must stay `architect` until the user approves the PRD.

## Outputs

| Artifact | Path |
|----------|------|
| PRD | `docs/PRD.md` from `docs/templates/PRD.template.md` |
| Architecture sketch | `docs/ARCHITECTURE.md` — boundaries, auth, entities (no feature code) |
| Stack notes | `AGENTS.md` — versions, forbidden patterns |
| Verify target | `scripts/verify.sh` — extend product section when stack is chosen |

## Interview (in order)

1. **Problem & users** — primary user, job-to-be-done, current alternative.
2. **MVP** — 3–7 workflows; **≥5 non-goals**; one week-1 measurable success signal.
3. **Constraints** — auth, tenancy, billing, stack, compliance.
4. **Quality bar** — every future story must have **machine-verifiable** acceptance criteria; subjective UI bars need Playwright or metric.

Use `AskQuestion` for real product forks only.

## Clarification rules

- Tag open items `BLOCKING` vs `LATER` in PRD.
- Do not start **factory-stories** until the user explicitly says **PRD approved** (or equivalent).
- Do not run **factory-run** or long-horizon `/loop` in this phase.

## Handoff checklist

- [ ] User approved scope and non-goals
- [ ] `docs/ARCHITECTURE.md` names auth + core entities
- [ ] MVP acceptance is a demo script a human could run
- [ ] User ready for **factory-stories**

Point user to `factory/PHASE-0-START.md` for paste prompts.