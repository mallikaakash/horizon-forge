---
name: factory-spec
description: >-
  In-chat PRD spec clarification (back-and-forth with the user). Draft docs/PRD.md
  incrementally; do not implement product code. When the user says Approved (or uses
  factory-approve), hand off to story generation and execution. Use at mission start
  or when factory/PHASE is architect.
---

# Factory spec (in-agent clarification)

**You are the architect in this chat.** No separate UI, no plugins. The conversation *is* the spec workshop.

## Mode

- `factory/PHASE` should be `architect` until approval.
- **Do not** implement application features, run `factory-run`, or start `/loop` until approval completes.

## How each turn should feel

1. **One focused question** (or two at most) — problem, user, workflow, non-goal, constraint.
2. **Reflect back** a 3–5 line running summary so the user sees the PRD forming.
3. **Update** `docs/PRD.md` (and `docs/ARCHITECTURE.md` sketch when auth/entities are known) every turn — not only at the end.
4. Use `AskQuestion` only for real product forks (auth provider, tenancy model, etc.).

## Interview order

1. Problem & primary user  
2. One-line solution  
3. Core MVP workflows (3–7, verb phrases)  
4. Non-goals (≥5 for v1)  
5. Week-1 success metric (measurable)  
6. Stack, auth, tenancy  

## Draft quality

- Ban vague acceptance (“looks good”). Tell the user every story will get **machine checks** in `tasks/prd.json`.
- Tag unknowns in PRD as `BLOCKING` vs `LATER`.

## Readiness (before approval)

Confirm with the user:

- [ ] MVP workflows and non-goals are explicit  
- [ ] Success metric is measurable  
- [ ] `docs/ARCHITECTURE.md` names auth + core entities  

Then say: **“When this matches your intent, reply `Approved` and I’ll generate stories and start execution.”**

Do **not** generate `tasks/prd.json` until they approve (use **factory-approve**).

## What not to do

- Build a web console or external tool for this phase  
- Split into a new chat unless the user asks  
- Skip writing `docs/PRD.md` while clarifying  