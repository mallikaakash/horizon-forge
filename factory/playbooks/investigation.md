# Playbook: investigation

**Goal:** Answer a question or classify a ticket with evidence — **no product code** unless the story says so.

1. State the question as a checkable conclusion (not "we looked around").
2. Gather evidence (logs, grep, run read-only commands, read docs).
3. Write findings to the story `notes` field or a short `docs/` section linked from `decisions.tsv`.
4. If implementation is required, **stop** and add new stories to `tasks/prd.json` — do not expand scope silently.

If the story requires `passes: true`, acceptance criteria must include documented outcome (e.g. "BLOCKING items in docs/PRD.md resolved").