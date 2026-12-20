---
name: horizon-forge
description: >-
  Install or bootstrap the Horizon Forge long-horizon factory harness into the
  current project. Use when the user asks to install horizon-forge, add the
  software factory, init factory harness, or npx horizon-forge.
---

# Horizon Forge — install & bootstrap

## When to use

- User wants the factory harness in **this** repo (or a path they name)
- User mentions `npx horizon-forge`, `horizon-forge init`, or "software factory setup"

## Install (preferred)

From the project root (or target path):

```bash
npx github:mallikaakash/horizon-forge init .
```

If the CLI is already on PATH (global install or dev clone):

```bash
horizon-forge init .
chmod +x scripts/*.sh
```

Options:

- `--force` if `factory/policy.json` already exists and user wants refresh
- `--skills` to also run `horizon-forge skills install` for global Cursor skills

## Verify

```bash
horizon-forge doctor .
```

## Hand off to mission flow

Point the user to **`factory/START.md`**:

1. **factory-spec** — `Start a factory mission: …`
2. **factory-approve** — user says `Approved` → execution starts

## Dev install (this monorepo)

When working inside the `horizon-forge` git repo itself, do not re-init over the harness. Run `horizon-forge doctor .` only.

To test init elsewhere:

```bash
horizon-forge init /tmp/hf-test-$(date +%s)
```

## Do not

- Add a separate web console — everything is in-agent per `factory/START.md`
- Require pstack or external factory plugins