# Guardrails

Recurring mistakes fresh context windows must not repeat. **Append one bullet per pitfall** (with story id or file pointer when possible).

- Factory harness: never mark `passes: true` without green `./scripts/verify.sh`.
- Factory harness: acceptance criteria must be machine-checkable — ban "looks good" without a command or test.