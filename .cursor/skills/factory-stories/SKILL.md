---
name: factory-stories
description: >-
  Convert approved docs/PRD.md into tasks/prd.json with atomic, machine-verifiable
  acceptance criteria and dependencies. Use after PRD approval, before execute phase.
---

# Factory story generation

## Input

- `docs/PRD.md` (user-approved)
- `docs/ARCHITECTURE.md`
- `AGENTS.md`

## Output

- `tasks/prd.json` conforming to `tasks/prd.schema.json`
- Optional: `tasks/metrics.json` if PRD includes quality/RAG/eval milestones

## Story rules

1. **One story = one vertical slice** completable in one agent context window.
2. **Priority:** lower integer = sooner. Order: foundation → core workflows → polish.
3. **acceptanceCriteria** — only objectively checkable items, e.g.:
   - `./scripts/verify.sh exits 0`
   - `curl -f ...` / integration test name
   - `pytest tests/foo.py -k bar` exits 0
4. **Ban:** "looks good", "responsive", "clean code" without a check.
5. **dependsOn** when stories share migrations or blocking APIs.
6. **kind** / **playbook** when not default `feature` (see `factory/policy.json`).
7. **allocation** default `sequential`. Use `parallel-ok` + `parallelGroup` + disjoint **filesHint** only for truly independent stories.
8. Cap **12–20** stories for first MVP; defer rest to `backlog` array.

## Clarify before writing

If PRD still has `BLOCKING` open questions, return to **factory-spec** — do not invent product decisions.

## Finish

1. Show story count and dependency summary in chat.
2. After user confirms, write JSON.
3. Set `factory/PHASE` to `execute`.
4. Append one line to `factory/progress.txt`.
5. `./scripts/log-decision.sh stories "generated prd.json" "PRD approved" "tasks/prd.json" "N stories"`

See `tasks/prd.json.example` for shape.