# Kurdyuk Lite

**Spec-driven development for AI coding agents, with independent review and tests before implementation.**

The project owner sets priorities in the Charter and approves the behavior described in the Spec. A separate reviewer looks for gaps. The implementing agent turns acceptance criteria into tests, runs them against the original code, then uses them to verify the change.

```
Brainstorm+Research+Brief → Charter → Spec → Plan → Implement → Final Review
                                           ↑
                       acceptance tests · PR CI · delivery (CD) target
```

[![CI](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml/badge.svg)](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) [![Version](https://img.shields.io/github/v/tag/LARIkoz/kurdyuk-lite?label=version&color=blue)](CHANGELOG.md) [![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md) [![Agents: Claude · Codex · Gemini](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20Gemini-8A63D2.svg)](#works-with-any-agent)

**🇬🇧 English** · [🇷🇺 Русский](README.ru.md) · [🇯🇵 日本語](README.ja.md) · [🇨🇳 中文](README.zh-CN.md)

_Markdown contract · local CLI_

---

## What each phase is for

Imagine a water tracker for someone who drinks a glass on the go and wants to see the day's total that evening. Here is how the first version takes shape.

1. **Research and Brief.** In `research.md`, investigate how people keep track of water today and when they forget to log a glass. Where feasible, try logging a glass offline in competing trackers and compare that experience with keeping a note. To check the stack, save one entry in the proposed local store and read it after an offline restart. If that test is unavailable, carry offline support into the Brief as an assumption. In `brief.md`, the owner chooses the scope: log a drink when it happens and see today's total. Reminders can wait.
2. **Charter.** In `charter.md`, the owner sets a priority: people can log a glass even without a connection or an account. This guides the decision about when to offer sign-in for syncing.
3. **Spec.** In `spec.md`, define an acceptance criterion: with 500 ml logged today and the phone offline, tapping “+250 ml” brings the total to 750 ml. Closing and reopening the app that day still shows 750 ml. After approval, the agent writes tests and runs them against the original behavior.
4. **Plan.** In `plan.md`, pair each task with its check: save a drink offline, sum entries for the selected day, and restore the displayed total on launch.
5. **Implement.** The agent builds those behaviors and links completed tasks in `todo.md` to their checks. A passing sum test leaves the relaunch check open until it has evidence of its own.
6. **Final Review.** The reviewer repeats the approved scenario on the finished build. If the screen shows 750 ml after the tap but reverts to 500 ml on launch, the reviewer records the discrepancy in `final-review.md` so the owner can send the change back.

## Tests, CI and delivery (CI/CD)

This step sits between the approved Spec and the Plan. It is part of Phase 4, not a phase of its own.

1. **Tests.** Right after "spec OK", the agent writes tests from the acceptance criteria and runs them on the original code. Each must fail because the behavior is missing. A criterion that already passes is recorded and kept as a regression check.
2. **CI.** For a GitHub project, the new tests join the existing pull-request workflow, or the agent adds one for the project's stack. Merge requires green CI for the current PR commit.
3. **Delivery (CD).** When delivery is in scope, the Plan names what is published, where, what triggers it and how the result is checked after release. Final Review records the evidence.

Before owner approval, a separate subagent or model reviews the research, brief, charter, spec, plan and final review.

Every phase updates `state.md` (the project's truth) and appends to `gate-log.md` (the approval trail). Resume any time by reading those two files.

## The Charter, specifically

A principle for the water tracker might read, “People can log a drink even without a connection or an account.” If the team adds sync, sign-in can follow the first entry. Requiring sign-in at launch would violate the principle.

[charter-for-charter.md](charter-for-charter.md) · [reference/example-charter.md](reference/example-charter.md)

## Install

### One line — let the agent install it

Paste this into any AI coding agent (Claude Code, Codex, Gemini CLI, …) open in your project:

> **Install Kurdyuk Lite in this repo: follow `https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/BOOTSTRAP.md` — pick the `--agent` that matches you, then run `check` and report the Status line.**

The agent clones the framework, injects the contract into its _own_ instructions file (`CLAUDE.md` / `AGENTS.md` / `GEMINI.md`), verifies the install, and reports a health verdict — zero manual steps, any agent. The runbook it follows is [`BOOTSTRAP.md`](BOOTSTRAP.md).

### By hand

```bash
git clone https://github.com/LARIkoz/kurdyuk-lite.git ~/.kurdyuk-lite
~/.kurdyuk-lite/bin/kurdyuk-lite init .      # injects the contract into ./CLAUDE.md + copies templates
~/.kurdyuk-lite/bin/kurdyuk-lite check .     # → Status: UP TO DATE
```

Or clone + init + verify in one command, choosing which agent file to write:

```bash
curl -fsSL https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/bin/kurdyuk-install | bash -s -- --agent claude .
```

`init` is idempotent and non-destructive: it injects a marked block into your project's instructions file (backing up any existing one), drops the templates into `.kurdyuk-lite/`, and updates `.gitignore`. Re-run it to upgrade.

## Works with any agent

The contract is plain Markdown — any coding agent that loads a project instructions file can run it. `init` writes that file for the agent you choose:

```bash
kurdyuk-lite init .                 # Claude Code  → CLAUDE.md   (default)
kurdyuk-lite init . --agent codex   # Codex / others → AGENTS.md
kurdyuk-lite init . --agent gemini  # Gemini CLI   → GEMINI.md
kurdyuk-lite init . --agent all     # all three at once
```

`AGENTS.md` is the cross-tool standard, so `--agent codex` also covers other AGENTS.md-aware agents. Using something else (Cursor, Aider, …)? Point it at `CLAUDE-contract.md`, or copy the injected block into that tool's own instructions file. `check` works the same regardless of which file holds the contract.

## Quick start

Open Claude in your repo and either paste `.kurdyuk-lite/STARTER-PROMPT.md` or just say what you want to build. The agent confirms Kurdyuk Lite mode, creates the run folder, and starts Phase 1.

## When to use it

- **3–7 tasks, 1–2 sessions** → Kurdyuk Lite is the sweet spot.
- **8+ tasks, multi-session, design-validation gates** → you've outgrown Lite; split the work or use a heavier process.
- **A one-line fix or quick refactor** → no framework needed. Don't bring a constitution to a typo.

## What's in the box

```
kurdyuk-lite/
├── CLAUDE.md              # thin wrapper → points at the contract
├── CLAUDE-contract.md     # the canonical operating contract (injected into your project)
├── concept.md             # full methodology + charter deep dive
├── charter-for-charter.md # the 4 rules for writing a charter
├── BOOTSTRAP.md           # one-paste installer · MIGRATION.md — upgrade notes
├── bin/                   # kurdyuk-lite (init/check/check-run) · kurdyuk-install (bootstrap)
├── reference/             # worked charter examples + optional discovery toolkit (not copied into your project)
└── templates/             # the 9 run templates init copies into .kurdyuk-lite/templates/
```

## Requirements

Use an agent that reads project instructions and a separate subagent or model for document review. Test and CI commands use the target project’s toolchain.

## Acknowledgements

The optional [discovery toolkit](reference/discovery-toolkit.md) draws on Jobs-to-be-Done, AJTBD and the Four Forces of switching. Use it when the Brief needs a clearer account of who the product serves and why they would switch. The toolkit credits the sources.

**Annotation cycle** — the plan-reviewed-in-passes loop (and several Claude Code working patterns) come from **Boris Tane**, ["How I use Claude Code"](https://boristane.com/blog/how-i-use-claude-code/).

## FAQ

**What is Kurdyuk Lite?**
Spec-driven development for AI coding agents, with independent review and tests before implementation.

**How is it different from just using Claude Code normally?**
Plain chat is open-ended: the agent can skip ahead, drift, and forget. Kurdyuk Lite adds gates (each phase needs your "OK"), a Charter (every decision is checked against written principles), and file-based state (work survives a `/compact` or a new session).

**Does it work with Cursor, Codex, Gemini, or other AI agents?**
Yes. The contract is plain Markdown. `init --agent codex` writes `AGENTS.md`, `--agent gemini` writes `GEMINI.md`, `--agent all` does every file. For anything else, point your agent at `CLAUDE-contract.md`. Claude Code is the default and the most-tested target.

**Won't the process slow me down?**
The review steps take time. Use Lite where a wrong assumption or missed acceptance criterion would cause rework.

**Can I add it to an existing project?**
Yes. `init` is non-destructive: it injects a marked block into your existing `CLAUDE.md` (backing it up first) and adds a `.kurdyuk-lite/` folder. Re-run it any time to upgrade.

**Is my code or data sent anywhere?**
The local CLI works on the filesystem. The agents and model providers you select for implementation and independent review receive the material you give them. GitHub Actions runs in your configured CI environment.

**What's a Charter, in one line?**
A short, numbered constitution for your product — order = priority — that turns "should we do X?" into a checkable answer ("violates P2") instead of a debate.

## Contributing

Issues and PRs are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md), the [Code of Conduct](CODE_OF_CONDUCT.md), and the [security policy](SECURITY.md). Version history is in [CHANGELOG.md](CHANGELOG.md).

## License

MIT — see [LICENSE](LICENSE). Use it, fork it, ship with it.
