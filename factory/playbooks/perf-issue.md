# Playbook: perf-issue

**Goal:** Measured improvement on a named metric or repro scenario.

1. Capture **before** numbers (command, load, env) in `decisions.tsv`.
2. One change per iteration; measure **after** on the same setup.
3. Keep only changes that improve the stated metric without breaking `verify.sh`.
4. If the story acceptance criterion is qualitative, replace with a number before implementation.

Same completion gates as `feature.md`.