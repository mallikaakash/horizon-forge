# Playbook: refactor

**Goal:** Structure or rename without behavior change unless the story says otherwise.

1. State the invariant (tests, API contracts) that must hold.
2. One verifiable unit at a time; run targeted tests after each unit.
3. `./scripts/verify.sh` must stay green throughout — if red, revert the unit.
4. No drive-by features.

Same completion gates as `feature.md`.