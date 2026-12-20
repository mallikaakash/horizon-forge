---
name: factory-run
description: >-
  Execute exactly one incomplete story from tasks/prd.json with verify, commit,
  guardrails, and decision log. Use for single iterations or inside /loop.
---

# Factory run (one story)

Prefer **factory-conductor** for full allocate → implement → **isolated review** → complete.

Use this skill for a **single implement subagent** (worktree path in brief when conductor assigned one).

`factory/PHASE` must be `execute` or `optimize` (product story).

## Startup

1. Read `factory/guardrails.md`, `factory/policy.json`, `docs/ARCHITECTURE.md` if present.
2. Story id: argument, or `./scripts/pick-next-story.sh`. If empty → report **FACTORY COMPLETE** (product queue).
3. If no worktree yet and policy default runner is worktree: `./scripts/orchestrator/worktree-create.sh <id>` and implement **inside** that directory.
4. Load playbook from `./scripts/factory-prompt.sh <id>` output.
5. Read `factory/principles/sequence-verifiable-units.md` and `prove-it-works.md`.

## Implement

- Only story scope — no drive-by refactors.
- Sequence verifiable units; verify each before the next.
- Bug stories: `factory/principles/fix-root-causes.md` + `bug-fix` playbook.

## Verify (mandatory)

```bash
./scripts/verify.sh
```

Fix or revert; do not mark complete on failure.

## Finish (implement subagent only)

1. Commit: `US-XXX: short title` — note SHA for conductor.
2. **Do not** `mark-story-complete` from implement session — conductor runs **factory-review** in a **new** subagent, then marks complete.
3. `./scripts/log-decision.sh implement "completed US-XXX" "criteria met" "<sha>" "passes true"`
4. Append `factory/progress.txt`
5. Add `factory/guardrails.md` lines if needed

## Do not

- Complete multiple stories in one run (unless long-horizon skill explicitly batches)
- Hand-edit `passes: true`
- Use external poteto/pstack plugins — playbooks are in `factory/playbooks/`