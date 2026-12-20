# Sequence verifiable units

Order work as small units that each end in a state you can check. Do not advance until the current unit is green.

- **Bracket:** known-good → one change → run the check → proceed or revert.
- **Delivery order proves intent:** failing test first, then fix; baseline before treatment; migration before code that depends on it.
- **One commit per unit** when the story spans multiple units.
- Do not batch all checks at the end of a large edit.

Per-story checks include story acceptance criteria and `./scripts/verify.sh` at the end.