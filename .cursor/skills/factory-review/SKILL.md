---
name: factory-review
description: >-
  Isolated cold review of a story at a frozen commit. Read-only on product code.
  Use only in a fresh subagent after implement; never in the implementer session.
---

# Factory review (isolated)

## Hard rules

1. **Fresh session** — you did not implement this story in this chat.
2. **Read-only** — no edits to application source, `tasks/prd.json`, or harness gates.
3. **Frozen SHA** — judge only the commit named in the prompt.
4. Allowed writes: `factory/orchestrator/reviews/*.json`, `factory/decisions.tsv`.

Playbook: `factory/playbooks/review.md`.

## Procedure

1. Open read-only tree from prompt (`review-checkout.sh` path).
2. Read `git diff` vs merge-base.
3. Map each acceptance criterion to evidence.
4. Optional: run `./scripts/verify.sh` in read-only tree — **do not fix** failures.
5. Record verdict:

```bash
./scripts/orchestrator/record-review.sh <ID> APPROVE|REWORK <sha> "summary"
```

## REWORK

List specific findings. Exit. Conductor assigns a **new** implement subagent.

## APPROVE

Conductor may run `mark-story-complete.sh` on integration branch after root `verify.sh` passes.