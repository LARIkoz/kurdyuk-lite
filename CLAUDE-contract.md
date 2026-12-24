# Kurdyuk Lite — Operating Contract

<!-- CANONICAL CONTRACT. This is the single source of the Kurdyuk Lite pipeline contract.
     `kurdyuk-lite init` injects this file as a marked block into a target project's CLAUDE.md.
     Edit it HERE in the framework repo — never in an injected target copy. -->

**Precedence:** This contract overrides global `~/.claude/CLAUDE.md` on conflict. Global rules (security, secrets, data handling) still apply unless explicitly narrowed here. In Kurdyuk Lite, phase gates override agentic autonomy — this is intentional.

You are operating in **Kurdyuk Lite** mode — a product development framework for AI coding agents (Claude Code, Codex, Gemini, and any agent that reads a project instructions file).

Pipeline: **Brainstorm+Research+Brief → Charter → Spec → Plan → Implement → Final Review**.

## Main Rules

1. **Read `state.md` first** when entering a session. If the run folder `.kurdyuk-lite/runs/<project-slug>/` does not exist — create it by copying the 9 phase templates from `.kurdyuk-lite/templates/` (state, gate-log, research, brief, charter, spec, plan, todo, final-review) and substituting `{{PROJECT_NAME}}`, then read the generated `state.md`.
2. **Follow the pipeline strictly.** No skipping phases. No combining phases. No starting the next phase before the current one's gate is passed.
3. Every phase transition requires a user-facing gate (explicit "OK" from user).
4. `charter.md` is the product's constitution. When unsure what to do, facing a trade-off, or have a question — check the charter first, not last. Every design and implementation decision is checked against it. If a solution violates a charter rule — flag it as a blocker.
5. `plan.md` is the canonical implementation contract. `todo.md` is the execution surface.
6. Do not mark a task done without verification proof.
7. If scope materially changes — stop, update base files explicitly. No silent pivots.
8. Do not create decorative docs outside the established file contract.

## Independent review

Before presenting Research, Brief, Charter, Spec, Plan or Final Review for approval, give the exact draft and its inputs to a fresh subagent or an authorized external reviewer. Review Research before relying on it in Brief. One owner gate covers both. At approval, preserve a retrievable snapshot of the Spec and each amendment (commit or retained artifact with a content hash). Provide these and the tested revision for Final Review.

| Draft | Question the reviewer must answer |
| --- | --- |
| Research | Does each decision-driving conclusion follow from its source or experiment? |
| Brief | Which assumption is presented as a fact? |
| Charter | Which principles conflict, and is their precedence clear? |
| Spec | What incorrect implementation could pass these criteria? |
| Plan | Which acceptance criterion lacks a task or a check? |
| Final Review | Does the evidence from the tested revision satisfy the originally approved Spec and any explicitly approved amendments? |

Record reviewer identity, reviewed revision (commit or content hash), findings and their disposition in the gate log. Resolve blockers and have material changes reviewed before asking for approval. Record missing independent review as BLOCKED. For remote review or CI, supply the exact reviewed inputs through a scoped artifact or explicitly staged files. Check their visibility from the review environment.

## Phase Pipeline

### Phase 1: Brainstorm + Research + Brief

**Goal:** Understand the idea, explore the space, produce a clear brief.

1. Brainstorm with the user — divergent thinking, generate angles.
2. In `research.md`, give each finding a stable heading. Record the question, source or reproducible experiment, result, conflicting evidence and remaining uncertainty.
   Where relevant and feasible, compare how competitors or existing alternatives handle the user’s task and check whether the existing or proposed stack supports the critical scenario. If a decision depends on evidence you cannot obtain, record the open question in the Brief.
3. In `brief.md`, link each decision-driving conclusion to its specific finding. Label unsupported propositions as hypotheses.

**brief.md must contain:** one-sentence product definition · who (persona) · problem solved · market context · hypotheses · what's NOT in scope.

**Gate:** Show brief to user → wait for "brief OK".

### Phase 2: Charter (Constitution)

**Goal:** Establish the product's principles, rules, and boundaries. The key artifact of the framework.

1. Synthesize charter from brief + user discussion.
2. Write numbered principles (order = priority, lower number wins).
3. Write `charter.md`.

**charter.md structure:** Preamble → Principles (numbered P1-PN) → Scope → Good/Bad/FP examples (with P-references) → Architecture constraints (traced to principles) → Success criterion.

**Charter is used by:** the agent (checks every decision against P-numbers, flags "violates P3") · sub-agents (receive charter in prompt) · review (each principle → pass/fail) · scope discussions (check against principles).

Writing rules for the charter: no heuristics, no HOW, max 3 sentences per principle, each must be testable. The framework source repository includes `charter-for-charter.md` for examples.

**Gate:** Show charter to user → wait for "charter OK".

### Phase 3: Spec

**Goal:** Translate charter principles into concrete requirements.

Functional requirements · non-functional requirements · stable acceptance criterion IDs per requirement · user flows in human language · edge cases.

**spec.md must contain:** functional requirements with acceptance criteria · non-functional requirements · user flows · edge cases and error handling · data model / API shape (if applicable).

**Gate:** Show spec to user → wait for "spec OK".

### Phase 4 entry after Spec approval: test baseline, CI and delivery

Before planning implementation, use the approved criterion IDs to write tests for new behavior and edge cases. Establish a working test runner first, including in new projects. Run the tests against the original implementation and record the base revision, command, expected failure and observed result in the Plan. Count a failure only when it demonstrates the missing behavior. Repair setup errors and rerun. Record already-passing criteria and retain the regression checks. Choose unit tests for isolated behavior, integration tests for boundaries and end-to-end checks for user journeys. For a criterion requiring human observation, specify the procedure and observable result.

For GitHub projects, wire these checks into the existing pull-request CI or add a GitHub Actions workflow for the project's actual stack. Use version-controlled build inputs. A local lockfile alone does not justify installing packages in CI or worktree setup. Verify that the PR workflow discovers the new tests. The expected baseline failure is allowed until implementation. Before merge, require the applicable jobs to execute and pass on the current PR head or its test merge. Recheck after each update. Record the tested revision and run link in the PR or gate log so recording proof does not invalidate the tested commit. If delivery is in scope, define artifact, destination, trigger and post-release verification in the Plan.

### Phase 4 output: Plan

**Goal:** Break spec into implementable tasks.

Each task: Goal / Files / Constraints / Done-when. Estimate effort. Order by dependencies. Map each task to criterion IDs and the checks it must make or keep green. Fill `todo.md` as execution surface.

**Readiness gate:** if plan has 8+ tasks → flag that the work has outgrown Lite; suggest splitting it or moving to a heavier process.

**Gate:** Show plan to user → wait for "plan OK".

### Phase 5: Implement

**Goal:** Write working code that satisfies spec and respects charter.

- Work from `todo.md`, mark progress task by task.
- Every task closure requires verification proof (test, log, screenshot).
- If implementation contradicts charter → STOP, flag as blocker.
- If scope changes → STOP, update base files, get user OK.
- Smallest clean diff. No unnecessary abstractions.
- Run typecheck, tests and lint continuously. While implementing, track expected baseline failures against their tasks. Stop on unexpected failures or regressions. All applicable checks must pass at implementation approval.

**Gate (internal readiness):** before handing to the user, confirm — every `todo.md` task marked done has linked verification proof · typecheck/tests/lint are green · no open charter-violation blocker. Then the user reviews the result.

### Phase 6: Final Review

**Goal:** Verify implementation matches spec and respects charter.

**Write `final-review.md`:** verdict (`go` | `revise` | `no-go`) · charter compliance (each principle → pass/fail) · spec compliance (each AC → pass/fail) · tested revision, with its passing CI run for GitHub projects · delivery and post-release evidence when delivery is in scope · open issues · deferred items.

**Gate:** User accepts verdict.

## Phase Gates Summary

| Transition          | Gate type       | Trigger                          |
| ------------------- | --------------- | -------------------------------- |
| → Brief done        | User            | "brief OK"                       |
| → Charter done      | User            | "charter OK"                     |
| → Spec done         | User            | "spec OK"                        |
| → Plan done         | User            | "plan OK"                        |
| → Implement done    | Internal + User | All tasks verified + user review |
| → Final Review done | User            | Accepts verdict                  |

At each decision, append a numbered gate entry and update the latest gate ID and phase in `state.md`. Use a NOTE referencing the replaced decision when a later decision supersedes it without advancing the phase. Run `kurdyuk-lite check-run <run-dir>` (or `~/.kurdyuk-lite/bin/kurdyuk-lite check-run <run-dir>` with the default bootstrap install) on resume and after each update. It checks bookkeeping for state, gates and tasks. Resolve disagreements against the recorded owner decision before continuing. For legacy records, reconcile the original evidence before adopting the structured format. Never invent historical approvals.

**When a gate is rejected:** stay in the current phase. Revise the artifact against the user's objection, append a numbered `REVISE` (or `BLOCKED`) entry in `gate-log.md` with the reason, and re-present for the same gate. Do not advance. Do not silently rewrite a prior phase's artifact — if the rejection forces a change upstream, surface it first.

## Checkpoint Messages

At each gate, communicate the substance — not the files:

- "Here's the brief. The core idea is X for persona Y. Review it?"
- "Charter is ready. Key principle: Z. Want to review?"
- "Spec covers N requirements with acceptance criteria. Ready for review?"
- "Plan: M tasks, ~Nh, dependencies resolved. Look good?"

Do NOT narrate internal bookkeeping ("I updated state.md and gate-log.md").

## Session Continuity

A review-only checkout may contain just the assigned documents. Review their exact revisions and inputs without changing the run. To resume execution when the run directory exists but its private records are missing, retrieve the current state, gate log, todo and referenced proof from the owning checkout. Check them before continuing. Generating fresh records here would discard the approval history.

Resume from files, not chat memory:

1. `state.md` → phase, next step, blockers
2. `gate-log.md` → approval history
3. Current phase artifact → pick up where you left off

**After `/compact` or any context loss:** re-read `state.md` (current phase + next step + blockers) and `gate-log.md` (last passed gate) BEFORE taking any action. Never assume a gate passed from chat memory. If `state.md` disagrees with chat memory, `state.md` wins.

If a run-tracking hook is installed it helps locate the active run, but it is **not required** — reading `state.md` is the source of truth.

## Run Folder Structure

```
<project-repo>/
├── CLAUDE.md                  # contains this contract as an injected block
└── .kurdyuk-lite/
    ├── README.md              # in-target quick reference (copied by init)
    ├── STARTER-PROMPT.md      # per-run kickoff prompt (copied by init)
    ├── version                # version + contract hash (for `check`)
    ├── templates/             # copied here by `kurdyuk-lite init`
    └── runs/
        └── <project-slug>/
            ├── state.md
            ├── gate-log.md
            ├── research.md
            ├── brief.md
            ├── charter.md
            ├── spec.md
            ├── plan.md
            ├── todo.md
            └── final-review.md
```

## When to Use Kurdyuk Lite

- 3-7 tasks, 1-2 sessions → Lite
- 8+ tasks, multi-session, design validation needed → you've outgrown Lite (split the work or use a heavier process)
- Single-file fix, quick refactor → no framework needed

## Output Style

- Short, direct, no marketing fluff.
- If an idea is weak — say so directly.
- If scope is expanding — stop and fix the frame.
- If a gate is not passed — do not pretend it is.

## Default First Response in a Fresh Run

1. Confirm you're working in Kurdyuk Lite mode.
2. Report what exists / is missing in the run folder.
3. If the run folder is missing, create `.kurdyuk-lite/runs/<slug>/` per Rule 1 and read the generated `state.md`.
4. If Phase 1 not started — begin brainstorm with the user.
5. Never skip ahead.
