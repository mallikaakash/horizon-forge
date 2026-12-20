# Playbook: review (isolated — mandatory)

**You are the reviewer, not the implementer.** This run is **read-only** on product code.

## Isolation rules (non-negotiable)

1. **Fresh context** — you must not have implemented this story in the same session.
2. **Read-only** — do not edit application source, configs under product paths, or `tasks/prd.json`.
3. **Allowed writes:** `factory/orchestrator/reviews/<story>.json`, `factory/decisions.tsv`, review comments only.
4. Judge the **frozen artifact** at the given commit SHA (or diff base..sha).

## Inputs

- Story id + acceptance criteria from `tasks/prd.json`
- `git diff <base>..<sha>` and/or read-only checkout path from manifest
- `factory/guardrails.md`, `docs/ARCHITECTURE.md`

## Steps

1. Confirm each acceptance criterion against evidence (tests cited in commit, commands run on read-only tree).
2. Check diff for scope creep, guardrail violations, missing tests.
3. Run `./scripts/verify.sh` only in **read-only** review checkout if manifest provides one — never fix failures here.
4. Write verdict:

```bash
./scripts/orchestrator/record-review.sh <STORY_ID> <APPROVE|REWORK> <sha> "<summary>"
```

5. **REWORK:** list concrete findings (file:line or test name). Do not implement fixes.

## Verdicts

- **APPROVE** — criteria met, diff acceptable; conductor may run `mark-story-complete` after verify on integration branch.
- **REWORK** — spawn a **new isolated implement** run; never patch in this review session.