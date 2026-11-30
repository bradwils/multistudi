---
name: self-correction
description: Find a small, in-scope safeguard when the same mistake keeps recurring and a local fix would leave the cause in place.
---

# Prevent a recurring mistake

Start with the recurring mistake. Inspect the relevant code and a past occurrence. An ordinary review correction belongs in the current diff.

1. Identify what allowed the mistake. If an existing type or API can rule it out, use it. Otherwise consider a focused SwiftLint rule or Swift Testing case. Use project guidance for decisions that require judgment.
2. Apply the smallest safeguard within the requested scope. For a lint, name the fix in its diagnostic. For a test, assert the observable behaviour.
3. Check the safeguard against the past example using the verification allowed for this task. Report the affected files and what the check established. If you add an enforceable repo rule, update the rule table in AGENTS.md.

Adapted from [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT).
