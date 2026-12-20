# Start a mission (all in-agent)

One chat. No separate console.

## 1. Clarify (back-and-forth)

`factory/PHASE` is `architect`. Say something like:

```text
Start a factory mission: <what you're building in one sentence>
```

The agent follows **factory-spec** — asks questions, updates `docs/PRD.md` each turn.

## 2. Approve once → execution starts

When the summary matches your intent, reply:

```text
Approved
```

The agent follows **factory-approve**: writes `tasks/prd.json`, runs `./scripts/factory-approve.sh`, then **factory-run** on the first story in the **same thread**.

## 3. Long horizon (optional)

After `Approved`, add:

```text
Run until all stories pass — use /loop
```

Paste `factory/LONG_HORIZON_PROMPT.md` when setting up the loop (**factory-long-horizon**).

## Reset spec

Ask the agent to set `factory/PHASE` back to `architect` and clarify again; re-`Approved` when ready.