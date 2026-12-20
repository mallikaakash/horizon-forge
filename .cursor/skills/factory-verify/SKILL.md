---
name: factory-verify
description: >-
  Verification contract for the factory: prove-it-works, verify.sh layers,
  mark-story-complete gate. Use when defining acceptance criteria or debugging
  false greens.
---

# Factory verification

## Layers

1. **Harness** — `scripts/verify.sh` always checks factory files and prd.json shape.
2. **Story** — each acceptance criterion must be runnable or test-named.
3. **Product** — extend `verify.sh` below harness block for stack tests.

## Principles (in-repo)

- `factory/principles/prove-it-works.md`
- `factory/principles/sequence-verifiable-units.md`

## Gates

- `./scripts/mark-story-complete.sh` **calls** `verify.sh` — agents cannot skip.
- Eval: `./scripts/eval.sh` — separate immutable lane (`eval/README.md`).

## Writing good criteria

| Good | Bad |
|------|-----|
| `pytest tests/rag/test_retrieval.py` exits 0 | Retrieval works well |
| `GET /health` returns 200 | API is stable |
| Playwright `e2e/login.spec.ts` passes | No console errors (vague) |

## False green debug

1. Re-run the criterion command verbatim.
2. Check wrong surface (API vs UI).
3. Suspect stale build — clean and rerun verify.
4. Log finding in `factory/decisions.tsv` and `guardrails.md`.