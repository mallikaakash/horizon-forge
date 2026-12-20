# Playbook: feature

**Goal:** Ship one story’s behavior with evidence.

1. Read the story acceptance criteria and trace affected code paths.
2. Plan the smallest sequence of **verifiable units** (`factory/principles/sequence-verifiable-units.md`).
3. Implement unit by unit; after each unit, run the criterion that applies (test, curl, typecheck slice) before continuing.
4. **Prove it works** on the real surface (`factory/principles/prove-it-works.md`).
5. `./scripts/verify.sh` → `./scripts/mark-story-complete.sh <id>` → log decision row → append `factory/progress.txt`.

**Reply:** what shipped, how verified (commands/output), open risks.