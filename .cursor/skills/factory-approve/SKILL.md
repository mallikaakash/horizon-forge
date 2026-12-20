---
name: factory-approve
description: >-
  User approved the PRD after factory-spec. Generate tasks/prd.json, flip factory to
  execute, log the decision, and immediately start the factory (first story or long-horizon
  if user asked). Triggers on Approved, PRD approved, approve and start, ship it.
---

# Factory approve → execute

**Trigger:** user clearly approves the spec (`Approved`, `PRD approved`, `approve and start`, `ship it`).

## Preconditions

- `docs/PRD.md` exists and matches what the user approved  
- If anything material is still `BLOCKING` in the PRD, clarify first — do not approve  

## Steps (same session, no new chat)

### 1. Stories — read **factory-stories**

Write `tasks/prd.json` per schema. Show story count + dependency summary in chat.

### 2. Gate — run script

```bash
./scripts/factory-approve.sh
```

Fix failures before continuing.

### 3. Log

```bash
./scripts/log-decision.sh approve "PRD approved in chat" "user Approved" "docs/PRD.md tasks/prd.json" "PHASE=execute"
```

Append `factory/progress.txt`.

### 4. Start execution (default: yes)

Unless the user said approve **without** starting:

1. Run **factory-conductor**: `./scripts/factory-conductor-step.sh` → dispatch per manifest (implement → isolated review → `mark-story-complete`).  
2. If they asked for overnight / until done, **`/loop`** + `factory/LONG_HORIZON_PROMPT.md` + **factory-long-horizon** (each iteration = conductor tick).

**Reply format:** “Approved → execute” with next story id, branch from `prd.json`, and what you’re implementing first.

## Re-open spec

Only if user asks to change scope: set `factory/PHASE` to `architect`, resume **factory-spec**, regenerate stories on next `Approved`.