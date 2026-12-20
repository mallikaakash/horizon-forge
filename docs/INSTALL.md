# Install Horizon Forge

Two ways: **CLI** (scaffold files into a repo) or **skill** (agent runs the same steps).

## Requirements

- `bash`, `jq` (for story queue)
- [Cursor](https://cursor.com) with Agent / skills enabled

---

## Option A — Command line (recommended)

### One-shot into current directory

From npm (after publish):

```bash
npx horizon-forge init
```

From GitHub (no publish needed):

```bash
npx github:mallikaakash/horizon-forge init
```

### Into another project

```bash
cd ~/my-app
npx github:mallikaakash/horizon-forge init .
```

### Global CLI

```bash
npm install -g horizon-forge
horizon-forge init /path/to/repo
horizon-forge status
horizon-forge doctor
```

### CLI flags

| Flag | Effect |
|------|--------|
| `--force` | Re-copy harness even if `factory/policy.json` exists |
| `--skills` | Also copy factory skills to your user skills folder |

### Install skills globally (any machine)

```bash
npx github:mallikaakash/horizon-forge skills install
```

Uses `CURSOR_USER_SKILLS` if set; otherwise discovers Cursor Agent Store skills path or `~/.cursor/skills`.

---

## Option B — Cursor skill (in-agent)

### Project-local (after clone or init)

Skills ship in `.cursor/skills/` (`factory-spec`, `factory-approve`, `factory-run`, …). Cursor picks them up automatically in this repo.

### Bootstrap another repo via agent

1. Install the meta skill once (user skills):

```bash
npx github:mallikaakash/horizon-forge skills install
```

2. In any project chat:

```text
Install horizon-forge into this repo.
```

The agent follows skill **horizon-forge** (runs `horizon-forge init` + confirms `factory/START.md`).

---

## Option C — Git template

```bash
git clone https://github.com/mallikaakash/horizon-forge.git my-product
cd my-product
rm -rf .git && git init
```

You get the full harness repo; use when the product *is* the factory workspace.

---

## After install

1. Open **`factory/START.md`**
2. Say: **`Start a factory mission: <your product>`**
3. Clarify in chat → reply **`Approved`** → execution starts in-agent

```bash
./scripts/factory-status.sh
```