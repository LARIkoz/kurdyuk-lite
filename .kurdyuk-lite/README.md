# Kurdyuk Lite — in your project

This folder is what Kurdyuk Lite looks like **inside a target repo** after `kurdyuk-lite init`. A practical,
Claude-first process with one implementation agent and independent document reviews.

## Good for

- running an idea / feature / internal tool through a real thinking flow before coding;
- not losing context in a long chat;
- making Claude think → charter → spec → plan → then code.

## Not for

- heavy multi-model review cycles, or many-task multi-session work;
- complex multi-agent orchestration.

## Structure in the target repo

```text
<your-repo>/
├── CLAUDE.md                  # contract injected as a marked block
└── .kurdyuk-lite/
    ├── README.md
    ├── STARTER-PROMPT.md
    ├── templates/
    │   ├── state.md
    │   ├── gate-log.md
    │   ├── research.md
    │   ├── brief.md
    │   ├── charter.md
    │   ├── spec.md
    │   ├── plan.md
    │   ├── todo.md
    │   └── final-review.md
    └── runs/
        └── <project-slug>/
```

## Install

```bash
git clone https://github.com/LARIkoz/kurdyuk-lite.git ~/.kurdyuk-lite
~/.kurdyuk-lite/bin/kurdyuk-lite init .
~/.kurdyuk-lite/bin/kurdyuk-lite check .      # expect: Status: UP TO DATE
```

Then open Claude in this repo and paste `.kurdyuk-lite/STARTER-PROMPT.md`, or just describe your idea.

## The flow

1. **Brief** — record evidence and uncertainty in `research.md`. Cite individual findings in `brief.md`.
2. **Charter** — the constitution (numbered principles) → `charter.md`. The key artifact.
3. **Spec** — define acceptance criteria. After approval, write and run their tests on the original implementation. For GitHub projects, wire those tests into pull-request CI.
4. **Plan** — tasks + dependencies → `plan.md` / `todo.md`.
5. **Implement** — execute from `todo.md`, verify each task.
6. **Final review** — verdict `go | revise | no-go` → `final-review.md`.

## Hard rules

- Use `kurdyuk-lite check-run .kurdyuk-lite/runs/<project-slug>` to check bookkeeping when resuming and at gates.
- Give the research, brief, charter, spec, plan and final review to an independent reviewer before the owner makes a decision.
- Require green checks on the current PR commit before merging. Define a deployment target, trigger and post-release check when delivery is in scope.
- `charter.md` is the constitution — check it first when unsure, not last.
- `plan.md` = contract. `todo.md` = execution surface.
- No silent scope changes — surface a material change back into the base files.
- Pass every gate explicitly. Don't pretend a gate passed.
