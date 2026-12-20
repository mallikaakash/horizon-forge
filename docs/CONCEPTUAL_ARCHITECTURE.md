# Long-Horizon Software Factory — Conceptual Architecture

A **hybrid factory**: **trigger-driven runs** (Matt Pocock / Sandcastle style) for reactive, parallel, AFK work, plus **predicate-driven loops** (Ralph / pstack) for long missions that must finish with a checkable exit condition. Both share the same **services**, **state**, **gates**, and **agent runners**—only the *wake mechanism* differs.

---

## 1. Design thesis

| Idea | Source | Role here |
|------|--------|-----------|
| Triggers start runs; humans at gates | Software factory skill | Cron, issues, CI, “run finished” → discrete **runs** |
| Fresh context + disk is memory | Ralph / claude-loop | Each **unit** gets a clean agent session |
| Exit predicate + no victory lap | pstack `autonomous-run` | Long missions refuse to relax “done” |
| Implementer ≠ reviewer ≠ QA | Sandcastle, HoH | Cold review + **frozen eval** |
| Artifact + evidence states | HoH | Code is \(A_t\); metrics/failures are \(\mathcal{E}_t\) |
| Immutable evaluator | AutoResearch / RAG ratchet | Agent may not edit `eval/` or the golden set seal |

**North star:** Ship features *and* hillclimb quality (e.g. RAG MRR, task success rate) with the same queue discipline—stories are not only “add endpoint” but also “freeze golden set v2”, “fix retrieval failure class R1”.

---

## 2. Services (stable slots, swappable products)

```mermaid
flowchart TB
  subgraph human["Human interface"]
    TT["Ticket tracker<br/>(GitHub Issues + labels)"]
  end

  subgraph factory["Factory control plane"]
    ORCH["Orchestrator<br/>(deterministic: scripts + CI + optional TS)"]
    POL["Policy / brakes<br/>(throttle, budgets, caps)"]
  end

  subgraph execution["Execution"]
    RUN["Run<br/>(one task, one runner, black box)"]
    RUNNER["Runner<br/>(disposable: sandbox / worktree / cloud VM)"]
  end

  subgraph truth["Sources of truth"]
    GIT["Git host<br/>(branches, PRs, merges)"]
    STATE["Factory state<br/>(prd.json, evidence/, decisions.tsv)"]
  end

  TT <-->|labels, comments| ORCH
  ORCH --> POL
  POL --> RUN
  RUN --> RUNNER
  RUN --> GIT
  RUN --> STATE
  ORCH --> GIT
  ORCH --> STATE
```

| Service | What it stores | Examples |
|---------|----------------|----------|
| **Ticket tracker** | Intent, priority, human thread | Issue `ready-for-agent`, `needs-eval`, `blocked-human` |
| **Git host** | Durable implementation | Feature branches, PRs, merge queue |
| **Orchestrator** | Run queue, wiring, receipts | `factory-orchestrator` CLI, GitHub Actions, local `while` loop |
| **Runner** | Ephemeral compute | Sandcastle sandbox, git worktree, Cursor cloud agent, Codex container |
| **Factory state** | Plans + evidence outside chat | `tasks/prd.json`, `factory/evidence/*.json`, `factory/progress.txt` |

**Agent products** (Cursor, Claude Code, Codex, Amp, …) are **plugins behind the runner**, not the architecture.

---

## 3. Two wake modes, one task catalog

```mermaid
flowchart LR
  subgraph triggers["Trigger mode (event-driven)"]
    T1[Issue labeled]
    T2[PR opened]
    T3[CI failed]
    T4[Cron]
    T5[Run completed]
  end

  subgraph loops["Loop mode (predicate-driven)"]
    L1["prd.json ∧ verify green"]
    L2["metric ≥ threshold ∧ eval frozen"]
    L3["/loop heartbeat"]
  end

  triggers --> ORCH2[Orchestrator: enqueue task]
  loops --> ORCH2
  ORCH2 --> EXEC[Execute one task on a runner]
```

### Trigger mode

- **One trigger → one run → one task type** (explore, implement, review, rework, ratchet, eval-regression, retro).
- **Throttled** at first (e.g. one explore per ten tickets, nightly ratchet).
- **Chains:** implement → automated review → rework (≤N) → human review → merge → retro (1/10 PRs).

### Loop mode

- Human or planner sets an **exit predicate** (checkable without opinion).
- Wake: Cursor `/loop`, cron, or orchestrator `while` until predicate true or **dead end** surfaced.
- Inside the loop, each iteration still **executes one task** (same catalog)—loops are schedulers, not mega-prompts.

**When to use which**

| Situation | Mode |
|-----------|------|
| Backlog, incidents, PR hygiene | Triggers |
| “Build MVP from prd.json overnight” | Loop on `∀ stories.passes ∧ verify.sh` |
| “Raise RAG MRR to 0.55 on frozen golden v3” | Loop on `eval_primary ≥ 0.55` |
| Parallel features | Triggers + multiple runners |
| Single-threaded dependency chain | Loop or sequential trigger chain |

---

## 4. Dual state: artifact and evidence (HoH)

Every meaningful iteration updates two coupled states:

| State | Symbol | Contents | Owned by |
|-------|--------|----------|----------|
| **Artifact** | \(A_t\) | Source, config, infra, prompts (mutable product) | Implementer runs |
| **Evidence** | \(\mathcal{E}_t\) | Test logs, eval metrics, failure taxonomy, review verdicts | Verify / QA / eval runs (read-only on \(A_t\) during scoring) |

```mermaid
sequenceDiagram
  participant P as Planner
  participant D as Developer run
  participant V as Verify run
  participant Q as QA / Eval run
  participant S as State store

  P->>S: Read S, E_t-1, A_t-1
  P->>S: Write plan slice D_t (one increment)
  D->>S: A_t (implement + embedded dev tests)
  V->>S: build/lint/unit evidence
  Q->>S: E_t (frozen A_t, immutable eval harness)
  Note over Q: Candidate frozen; no edits during eval
  P->>S: Next slice from E_t failures + spec gaps
```

**Planner** is not always an LLM: it can be `pick-next-story.sh`, dependency order in `prd.json`, or a dedicated planning run for eval milestones.

---

## 5. Task catalog (unified)

Tasks are **kinds of runs**. Each has: trigger(s), inputs, outputs, next triggers, max retries.

| Task | Trigger | Does | Next |
|------|---------|------|------|
| **Explore** | Issue created / `needs-triage` | Repro, classify, comment | `ready-for-agent` or human |
| **Decompose** | Spec issue labeled | Split into `prd.json` stories + eval milestones | Implement or loop |
| **Implement** | `ready-for-agent`, loop iteration | One story from `prd.json` | Verify |
| **Verify** | After implement | `verify.sh` (deterministic) | Review or rework |
| **Automated review** | PR opened / verify green | Cold diff + ticket + standards | Rework or human |
| **Rework** | Review fail | Fix only named findings | Automated review |
| **Eval** | Schedule, story `kind:eval`, regression | Run **immutable** `eval/` on frozen golden | Optimize or implement |
| **Optimize** | Eval complete, metric below target | Propose one hypothesis; ratchet keep/revert | Eval |
| **Ratchet** | Daily cron | One file/stricter rule OR one eval improvement | Review |
| **Retro** | PR merged (throttled) | Propose factory/guardrails/AGENTS.md PR | Human merge |
| **Fix factory** | Orchestrator run failed | Ticket + PR on harness scripts | Human only |

**Playbook routing (pstack):** each task maps to `feature`, `bug-fix`, `autonomous-run`, `hillclimb`, `investigation`, etc., via `tasks/prd.json` fields `kind` / `playbook`.

---

## 6. Work queues (product + quality)

Two lanes in one orchestrator—same runner contract:

```mermaid
flowchart TB
  subgraph product["Product queue"]
    PRD["tasks/prd.json<br/>userStories[]"]
  end

  subgraph quality["Quality queue"]
    MET["tasks/metrics.json<br/>milestones[]"]
    GOLD["eval/golden/<br/>versioned, sealed"]
    IMM["eval/run.*<br/>IMMUTABLE"]
  end

  PRD --> IMPL[Implement tasks]
  MET --> EVAL[Eval / Optimize tasks]
  GOLD --> EVAL
  IMM --> EVAL
  IMPL --> VERIFY[verify.sh]
  EVAL --> EVIDENCE["factory/evidence/eval-*.json"]
  EVIDENCE --> MET
```

### `tasks/prd.json` (Ralph-compatible)

- Vertical slices; machine-verifiable `acceptanceCriteria`.
- Optional `kind`: `feature` | `eval` | `infra` | `investigation`.
- Exit for MVP loop: all `passes: true` and `verify.sh == 0`.

### `tasks/metrics.json` (quality missions)

Example milestone shape:

```json
{
  "id": "MRR-003",
  "title": "Retrieval MRR on golden v3",
  "predicate": "evidence.primary.mrr >= 0.55",
  "goldenRef": "eval/golden/v3/manifest.json",
  "evalRef": "eval/run.py",
  "maxOptimizeIterations": 12,
  "passes": false
}
```

**Golden set rules:** versioned directory; manifest hashed; promotion = human or scripted seal; optimizers **cannot** regenerate golden mid-loop.

---

## 7. Agent abstraction (multi-vendor)

```mermaid
flowchart LR
  ORCH[Orchestrator]
  ORCH --> ADAPT[Runner adapter]
  ADAPT --> C[Cursor + pstack]
  ADAPT --> CC[Claude Code]
  ADAPT --> CX[Codex]
  ADAPT --> SC[Sandcastle.run]
  ADAPT --> CL[Cloud subagent VM]

  subgraph contract["Per-run contract"]
    CTX[Injected context pack]
    TOOLS[Sandboxed tools]
    DONE[Done signal + artifacts]
  end

  ADAPT --> contract
```

**Context pack** (re-injected every run—Ralph rule):

- Story or milestone id + acceptance criteria / predicate
- `factory/guardrails.md`, `AGENTS.md`, relevant `docs/`
- Links to latest \(\mathcal{E}_{t-1}\) (eval summary, not raw 10k rows)
- **Never** the full chat history

**Done signal:** orchestrator validates **filesystem + exit codes**, not model prose:

- Git commit sha(s)
- `passes: true` only via `mark-story-complete.sh` after gates
- `factory/decisions.tsv` row
- Eval receipt path

**Separation of roles (recommended defaults)**

| Role | Agent session | May edit code? | May edit eval/? |
|------|---------------|----------------|-----------------|
| Implementer | Fresh per story | Yes (scope) | No |
| Reviewer | Fresh, no prior impl chat | No (read-only checkout) | No |
| Evaluator | Fresh, frozen checkout | No | No (runs only) |
| Optimizer | Fresh per iteration | Config/prompts only | No |

---

## 8. Gates and brakes (shared by both modes)

```mermaid
flowchart TD
  IMPL[Implement / Optimize] --> G1["Gate 1: verify.sh<br/>(lint, types, unit, boundaries)"]
  G1 --> G2["Gate 2: automated review<br/>(diff vs ticket)"]
  G2 --> G3{"Story kind?"}
  G3 -->|product| G4[Human review optional tier]
  G3 -->|eval mission| G5["Gate 3: eval immutables<br/>(sealed golden + run.py)"]
  G5 --> G6{"Metric ratchet?"}
  G6 -->|improved| KEEP[Commit + update evidence]
  G6 -->|not improved| REVERT[Revert config change]
  G4 --> MERGE[Merge / mark passes]
  KEEP --> MERGE
```

| Brake | Purpose |
|-------|---------|
| **verify.sh** | Code correctness; agent cannot claim done without it (hooks across Cursor/Codex/Claude). |
| **Automated review** | Catches slop and spec drift; feeds rework. |
| **Human review** | Trust ramp; findings become new automated checks (retro). |
| **Throttle** | Cap triggers/day, max rework loops, max optimize iterations. |
| **Circuit breaker** | Stagnation on metric or repeated verify fail → stop + ticket. |
| **Dead end** | pstack rule: surface genuine blockers; never relax predicate. |
| **Agent-readiness-style seal** | Optional: CI-keyed digest that scripts/rubric/eval harness unchanged. |

---

## 9. RAG / agent benchmark loop (first-class citizen)

Treat “find golden data → benchmark → debug → recurse” as **standard tasks**, not a side process.

### Phase A — Golden truth (stories + optional trigger)

1. **Sample** from production index or corpus (scroll DB, not random files).
2. **Generate** candidate Q/A with trace to `relevant_id` / citations.
3. **Dual verify:** LLM + spot human or second model on a slice.
4. **Freeze** → `eval/golden/vN/` + manifest hash → milestone `goldenRef`.

### Phase B — Benchmark (Eval task, frozen \(A_t\))

- Run `eval/run.py` (or `scripts/eval.sh`) in isolated runner.
- Emit `factory/evidence/eval-<git-sha>.json`: primary metric, per-query failures, **error class** (retrieval | ranking | generation | tool | refusal).

### Phase C — Improve (Optimize + Implement)

- **Optimizer:** one change (weights, chunk size, reranker, prompt)—hillclimb playbook.
- **Ratchet:** keep iff primary metric improves on **same** golden version; else `git revert`.
- **Implementer stories** from failure taxonomy: “Fix class R1: empty retrieval for multi-hop queries” with acceptance = eval subset green.

### Phase D — Regression (trigger)

- Cron or post-merge: eval on main; if metric drops → issue `eval-regression` → implement/rework chain.

This is the **LangWatch flywheel** and **RAG-Critic** pattern expressed as factory tasks.

---

## 10. Long-horizon composition (your target nightly flow)

**Mission:** “Ship RAG agent MVP and reach MRR ≥ 0.55 on golden v3.”

**Compound predicate:**

```text
(∀ s ∈ prd.json: s.passes) ∧ verify.sh == 0 ∧ metrics[MRR-003].passes
```

**Session setup (Cursor example):**

1. `/poteto-mode` as Custom Mode (pstack).
2. `/loop 45m` + orchestrator prompt referencing `factory/LONG_HORIZON_PROMPT.md`.
3. Each wake: orchestrator picks **one** eligible task from product *or* quality queue (policy: no optimize until verify green on main branch stories).

**Parallel AFK (Sandcastle-style):**

- Triggers spawn **N runners** on independent stories (worktree per story).
- Merger run + reviewer when branches ready—human merge gate until trusted.

```mermaid
flowchart TB
  subgraph overnight["Overnight compound mission"]
    LOOP["Loop: compound predicate"]
    LOOP --> PICK{Next unit}
    PICK -->|product debt| S1[Implement story]
    PICK -->|metric debt| S2[Eval → Optimize]
    S1 --> V[verify.sh]
    S2 --> E[immutable eval]
    V --> LOOP
    E --> LOOP
  end

  subgraph daytime["Daytime reactive"]
    TR[Triggers] --> PAR[Parallel implementers]
    PAR --> REV[Review + merge]
  end

  REV --> overnight
```

---

## 11. Native harness (this repository)

The **long-horizon-software-factory** repo implements the concepts above without external factory plugins:

- **Skills:** `.cursor/skills/factory-{spec,stories,run,long-horizon,verify}`
- **Ceremony:** `factory/playbooks/`, `factory/principles/`, `factory/policy.json`
- **Gates:** `scripts/verify.sh`, `mark-story-complete.sh`, optional `eval.sh`
- **Audit:** `factory/guardrails.md`, `factory/decisions.tsv`

See `docs/FACTORY.md` for operations. Pstack-style ideas (verifiable units, decision trail, autonomous predicate) are **reimplemented in-tree**, not delegated to `/poteto-mode`.

**Orchestrator (implemented):** `docs/ORCHESTRATOR.md`, skill **factory-conductor**, `scripts/allocate-next.sh`, isolated **factory-review** with `requireApprovalBeforeComplete` gate on `mark-story-complete.sh`.

---

## 12. Repository layout (conceptual, not prescriptive)

```text
tasks/
  prd.json                 # product stories (Ralph)
  metrics.json             # quality milestones
factory/
  PHASE                    # architect | execute | optimize
  guardrails.md
  progress.txt
  decisions.tsv            # audit log (pstack show-me-your-work)
  evidence/                # eval receipts, review summaries
eval/
  golden/vN/                 # sealed datasets
  run.py                     # IMMUTABLE — orchestrator-owned
  README.md                  # metric definitions
scripts/
  verify.sh                  # code gate
  eval.sh                    # wrapper; refuses if golden seal broken
  pick-next-task.sh          # planner: product vs quality
  orchestrator/              # optional TS: triggers, queue, circuit breaker
docs/
  PRD.md
  ARCHITECTURE.md            # product architecture
  CONCEPTUAL_ARCHITECTURE.md # this document
```

---

## 13. Phases of adoption

| Phase | Focus | Mode |
|-------|-------|------|
| **0 – Architect** | PRD, ARCHITECTURE, story compiler | Human + skills; no AFK implement |
| **1 – Execute loop** | `prd.json` + `verify.sh` + factory-run / pstack | Loop |
| **2 – Triggers** | Label-driven implement + review chain | Trigger |
| **3 – Eval lane** | Golden v1, immutable runner, one metric | Loop + cron eval |
| **4 – Compound** | Product + metrics predicates; parallel runners | Both |
| **5 – Dark factory tier** | Reduce human review where brakes earned trust | Policy only |

---

## 14. What success looks like (observable)

- Every merged PR links to a **story id** and green **verify** receipt.
- Eval missions link to **golden version + evidence json**; metrics are reproducible without chat.
- `factory/decisions.tsv` explains *why* the orchestrator chose product vs optimize each iteration.
- Failures become **tickets or stories**, not forgotten eval noise.
- Harness improvements flow through **retro/fix-factory** with human merge.

---

## 15. Open design choices (for you to decide later)

1. **Single repo vs orchestrator monorepo** — Sandcastle-style `.sandcastle/` per product repo vs central factory CLI.
2. **Planner LLM vs deterministic** — `pick-next-task.sh` heuristics vs dedicated planning run each loop.
3. **Metric authority** — one primary metric per milestone vs Pareto (MRR + latency + cost).
4. **Golden promotion** — always human seal vs auto-promote when improve &gt; ε on holdout slice.

---

*This document is the conceptual contract. Implementation can start with Phase 1 (execute loop only) and add triggers and eval lanes without renaming the core services.*