# Prove it works

Verify against the **real artifact**, not a proxy.

- Run the feature, read the stored value, inspect the diff, paste command output.
- "It compiles", file mtimes, or model self-report **do not** satisfy acceptance criteria unless the criterion explicitly says so.
- When a check fails, suspect the observation method before declaring the system broken.
- Prefer scripted checks in `scripts/` that anyone can rerun.

UI or CLI stories must name the surface (URL, command, API call) in acceptance criteria and verify on that surface before `mark-story-complete`.