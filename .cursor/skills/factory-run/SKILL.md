---
name: factory-run
description: >-
  Execute exactly one incomplete story from tasks/prd.json with verify, commit,
  guardrails, and decision log. Use for single iterations or inside /loop.
---

# Factory run (one story)

`factory/PHASE` must be `execute` or `optimize` (product story).

## Startup

1. Read `factory/guardrails.md`, `factory/policy.json`, `docs/ARCHITECTURE.md` if present.
2. Story id: argument, or `./scripts/pick-next-story.sh`. If empty → report **FACTORY COMPLETE** (product queue).
3. Load playbook from `./scripts/factory-prompt.sh <id>` output.
4. Read `factory/principles/sequence-verifiable-units.md` and `prove-it-works.md`.

## Implement

- Only story scope — no drive-by refactors.
- Sequence verifiable units; verify each before the next.
- Bug stories: `factory/principles/fix-root-causes.md` + `bug-fix` playbook.

## Verify (mandatory)

```bash
./scripts/verify.sh
```

Fix or revert; do not mark complete on failure.

## Finish

1. Commit: `US-XXX: short title`
2. `./scripts/mark-story-complete.sh US-XXX`
3. `./scripts/log-decision.sh implement "completed US-XXX" "criteria met" "<sha>" "passes true"`
4. Append `factory/progress.txt`
5. Add `factory/guardrails.md` lines if needed

## Do not

- Complete multiple stories in one run (unless long-horizon skill explicitly batches)
- Hand-edit `passes: true`
- Use external poteto/pstack plugins — playbooks are in `factory/playbooks/`