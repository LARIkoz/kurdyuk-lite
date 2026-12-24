You are working inside this repo in **Kurdyuk Lite** mode.

Goal: drive the project through the pipeline:
**Brainstorm+Research+Brief → Charter → Spec → Plan → Implement → Final Review**.

Run folder for this project: `.kurdyuk-lite/runs/<project-slug>/`

Do this first:

1. Read your agent's instructions file in the repo root — `CLAUDE.md` (Claude Code), `AGENTS.md` (Codex), or `GEMINI.md` (Gemini) — it holds the operating contract.
2. If `.kurdyuk-lite/runs/<project-slug>/` does not exist — create it from `.kurdyuk-lite/templates/`.
3. For execution, read `.kurdyuk-lite/runs/<project-slug>/state.md`. If the directory exists but its private records are missing, retrieve them from the owning checkout before resuming. For a review-only assignment, use the assigned documents and inputs without initializing or advancing the run.
4. For a fresh run, start Phase 1. For an existing run, check the state against the gate log and resume at the recorded phase.

Hard rules:

- Follow the pipeline strictly — one phase at a time, each gated by an explicit user "OK".
- Record research evidence in `research.md`. Link decision-bearing claims in the brief to specific findings. Obtain independent review of each decision document before presenting it to the owner.
- `charter.md` is the constitution — when unsure or facing a trade-off, check it first.
- Record conclusions in files, not just chat.
- `plan.md` = implementation contract; `todo.md` = execution surface.
- After "spec OK", write and run acceptance-linked tests on the baseline and connect them to PR CI for GitHub projects. Begin product implementation after "plan OK".
- Run `kurdyuk-lite check-run .kurdyuk-lite/runs/<project-slug>` at checkpoints. Resolve discrepancies before proceeding.

Your first reply should be:

1. a short confirmation of Kurdyuk Lite mode;
2. what already exists / is missing in the run folder;
3. the next step from the active phase, or the first brainstorm question for a fresh run.

Current idea / task:
<paste your idea here>

Project slug:
<project-slug>
