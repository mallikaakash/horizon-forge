# Fix root causes

Fix the fault, not only where it surfaced.

1. **Reproduce first** on the matching surface.
2. Ask **why** until the answer is a wrong decision in code or config.
3. **Legitimate state?** If the state should exist, handle it correctly. If it should never exist, find what produced it — guards that hide bad state are not fixes.
4. **Fix the pattern**, not one instance, when the same bug class appears elsewhere.
5. Ship the **smallest change the evidence justifies**; revert hypotheses that evidence refutes.

Bug-fix playbook is mandatory for `kind: bug` stories.