---
name: architect
description: "Sketch types, signatures and file placement before code, then stay in the loop while implementation fills in. Useful when a design choice affects who owns state or how callers use it."
---

# Architect

Trace the callers and layers affected by the decision. Sketch the parts that distinguish the viable designs:

- the types: `@Model` classes, `@Observable` view models, enums and value types;
- the signatures of each new or changed method, including where `ModelContext` is passed in;
- the files each piece lives in, following the layer rules in AGENTS.md.

Pick the shape where each piece of state has one owner, each task has one way to do it, and callers need to know least. Explain the tradeoff that decided it.

If you keep adding workarounds while implementing, stop and redesign rather than patch.

Write the chosen sketch as Swift signatures with empty bodies in your reply, or in the PR's `## Technical Changes` for large work. Then implement against it. If the implementation forces a change to the sketch, say so.

Adapted from [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT).
