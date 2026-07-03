# Grill-Me — optional pre-gate convergence

> **Optional.** A convergence technique for a phase **gate** — not a new phase, not a required step.
> Where the [discovery toolkit](discovery-toolkit.md) _opens_ Phase 1 up (divergent — generate angles),
> grill-me _closes a decision down_ (convergent — resolve every open branch before you commit the artifact).
> It produces **no artifact of its own** — it raises the quality of the "OK" you ask for at a gate.
>
> **Primary slot: before the Charter gate (Phase 2).** Optional secondary: before the Brief gate.
> Do **not** attach it to every gate — see [When to use / when to skip](#when-to-use--when-to-skip).
>
> `init` does **not** copy this into your project — it lives in `reference/`, like the discovery toolkit.
> Use it by reading it at the gate, or by invoking a `grill-me` skill if your agent has one.

## What it is

Interview the user one question at a time, walking the decision tree **depth-first** — finish a branch
before opening the next — until the design is genuinely shared, not just nodded through. For every
question, **state your own recommended answer**; the user corrects it rather than authoring from scratch.
If a question can be settled by reading the code (grep / Read), settle it there first — don't spend a turn
asking what the repo already answers.

## Why the Charter gate

The Charter is the soul: a wrong principle propagates down into spec, plan, and code, and is expensive to
unwind once built on. And a charter _is_ a decision tree — the principles, their priority order (lower
number wins), the scope in/out lines, and the conflicts between one principle and another. That is exactly
the shape grill-me walks.

It also makes an existing solo step dialogic. The **Murphy loophole** rule in
[`charter-for-charter.md`](../charter-for-charter.md) already asks, for every principle, "how will someone
misuse this to justify a bad decision?" — grill-me is that question asked _out loud, to the user_, one
principle at a time, instead of the agent guessing the answer alone.

## How to run it

- **One question per message.** Wait for the answer before the next.
- **Depth-first.** Resolve a branch and its dependencies fully before opening a sibling.
- **Recommend, don't just ask.** Each question carries your proposed answer + a one-line reason.
- **Code beats questions.** If grep / Read resolves it, do that and report the finding instead of asking.
- **Stop at shared understanding**, not at a fixed count. When the open branches are closed, present the gate.

The result feeds the artifact you were about to gate — usually `charter.md` (principles, scope, conflict
order), or `brief.md` if you run it in Phase 1.

## When to use / when to skip

- **Use** before the Charter gate when the principles, scope, or their priority are not yet obviously
  settled — i.e. most real charters.
- **Optional** before the Brief gate, as a convergent finish to the Phase-1 brainstorm (the discovery
  toolkit's laddering interview opens that phase; this closes it).
- **Skip** on Plan, Implement, and Final Review — those are mechanics and verification, not open decision
  trees, and grilling them just adds latency.
- **Never make it mandatory on every gate.** Kurdyuk Lite is _focused, not shallow_ (3–7 tasks, 1–2
  sessions). A relentless interview at all six gates is heavier than the process you'd escalate to — and it
  pushes users to skip gates, the one failure the framework exists to prevent.

## Credits

The interview technique — one question at a time, depth-first, recommend-then-ask, code-before-question —
is **grill-me** from [mattpocock/skills](https://github.com/mattpocock/skills) (`skills/productivity/grill-me`).
Rewritten here in Kurdyuk's own words; the companion `grill-with-docs` grills a plan against an existing
domain model.
