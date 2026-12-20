# Long-horizon software factory

A **native** harness for AFK task completion: PRD → verifiable stories → loop until the predicate is true. Embeds verification discipline, guardrails, spec clarification, and playbooks **in this repo** (no pstack or other factory plugins required).

- **Concept:** [`docs/CONCEPTUAL_ARCHITECTURE.md`](docs/CONCEPTUAL_ARCHITECTURE.md)
- **Runbook:** [`docs/FACTORY.md`](docs/FACTORY.md)
- **Agent entry:** [`AGENTS.md`](AGENTS.md)

**Start a mission:** open `factory/START.md` — clarify in chat, then reply `Approved` to begin execution.

## Install into another project

```bash
npx github:mallikaakash/horizon-forge init
# or: horizon-forge skills install   # Cursor skills only
```

See [`docs/INSTALL.md`](docs/INSTALL.md).

```bash
chmod +x scripts/*.sh bin/horizon-forge
./scripts/factory-status.sh
```