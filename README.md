# Long-horizon software factory

A **native** harness for AFK task completion: PRD → verifiable stories → loop until the predicate is true. Embeds verification discipline, guardrails, spec clarification, and playbooks **in this repo** (no pstack or other factory plugins required).

- **Concept:** [`docs/CONCEPTUAL_ARCHITECTURE.md`](docs/CONCEPTUAL_ARCHITECTURE.md)
- **Runbook:** [`docs/FACTORY.md`](docs/FACTORY.md)
- **Agent entry:** [`AGENTS.md`](AGENTS.md)

```bash
chmod +x scripts/*.sh
./scripts/factory-status.sh
```