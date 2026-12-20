# Playbook: bug-fix

**Goal:** Repro → root cause → minimal fix → same-surface verification.

1. Reproduce on the surface named in the story (or discover one and record it in `decisions.tsv`).
2. Narrow cause with runtime evidence — instrument if needed (`factory/principles/fix-root-causes.md`).
3. Prefer failing test first, then fix, when a cheap local test exists.
4. Verify original repro passes; `./scripts/verify.sh` green.
5. Complete story gates and logging.

**Reply:** broken behavior, root cause, fix, verbatim before/after repro output.