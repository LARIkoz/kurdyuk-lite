# Kurdyuk Lite

**Kurdyuk Lite 是面向 AI 编程代理的规格驱动开发框架，将独立评审和测试放在实现之前。**

项目负责人在 Charter 中确定优先级，并在 Spec 中确认预期行为。独立评审者检查需求中的遗漏。负责实现的代理根据验收条件编写测试，先在现有代码上运行，再用同一组测试验证改动。

```
Brainstorm+Research+Brief → Charter → Spec → Plan → Implement → Final Review
                                           ↑
                       acceptance tests · PR CI · delivery (CD) target
```

[![CI](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml/badge.svg)](https://github.com/LARIkoz/kurdyuk-lite/actions/workflows/test.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE) [![Version](https://img.shields.io/github/v/tag/LARIkoz/kurdyuk-lite?label=version&color=blue)](CHANGELOG.md) [![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md) [![Agents: Claude · Codex · Gemini](https://img.shields.io/badge/agents-Claude%20%C2%B7%20Codex%20%C2%B7%20Gemini-8A63D2.svg)](#works-with-any-agent)

[🇬🇧 English](README.md) · [🇷🇺 Русский](README.ru.md) · [🇯🇵 日本語](README.ja.md) · **🇨🇳 中文**

_本翻译由社区维护，可能落后于[英文原文](README.md)。_

_Markdown 合约 · 本地 CLI_

---

## 每个阶段解决什么问题

以饮水记录应用为例。用户出门时喝了一杯水，想随手记下来，晚上查看当天的总量。第一版可以这样做：

1. **调研与 Brief。** 在 `research.md` 中调查用户现在如何记录饮水，以及什么时候容易漏记。条件允许时，在同类应用中离线记录一杯水，并与记在备忘录里的方式比较。验证技术栈时，可以用拟采用的本地存储保存一条记录，再离线重启并读取。如果暂时无法验证，就在 Brief 中将离线支持列为假设。负责人在 `brief.md` 中划定范围：喝完就能记录，并能查看当天总量。提醒功能留到以后。
2. **Charter。** 在 `charter.md` 中明确优先原则：即使没有网络或账号，用户也能记录一杯水。这有助于决定何时提示用户登录以同步数据。
3. **Spec。** 在 `spec.md` 中写明验收条件：今天已记录500毫升，手机处于离线状态。点击“+250毫升”后总量为750毫升，当天关闭并重新打开应用后仍为750毫升。规格获批后，代理编写测试并在原版本上运行。
4. **Plan。** 在 `plan.md` 中为每项任务配上检查：验证能否离线保存、能否按日期求和，以及启动时能否恢复显示。
5. **实现。** 代理实现记录、求和和显示，并在 `todo.md` 中为完成的任务附上验证结果。求和测试通过后，仍需单独验证重启的场景。
6. **最终评审。** 评审者在完成的版本上重走已批准的场景。如果点击后显示750毫升，重新打开却变回500毫升，就在 `final-review.md` 中记录差异，供负责人决定返工。

## 测试、CI 与交付（CI/CD）

这一步位于已批准的规格与计划之间，属于第 4 阶段，不是单独的阶段。

1. **测试。** “spec OK” 之后，代理立即根据验收标准编写测试，并在原始代码上运行。每个测试都应因缺少所需行为而失败。已经满足的标准会记录下来，并保留为回归检查。
2. **CI。** 对于 GitHub 项目，新测试接入现有的 PR 工作流；如果没有，代理会按项目技术栈创建一个。合并前，PR 当前提交的 CI 必须通过。
3. **交付（CD）。** 如果交付属于工作范围，计划中要写明发布什么、发布到哪里、由什么触发，以及发布后如何验证。相关证据记录在最终评审中。

在负责人批准之前，由独立的子代理或模型审查研究、简报、章程、规格、计划和最终评审。

每个阶段都会更新 `state.md`（项目的真实状态）并追加到 `gate-log.md`（审批记录）。随时通过读取这两个文件来恢复工作。

## 关于 Charter

饮水记录应用可以采用这样的原则：“即使没有网络或账号，用户也能记录饮水。”团队可以在用户记下第一杯水后再提示登录以同步数据。启动时强制登录会违反这项原则。

[charter-for-charter.md](charter-for-charter.md) · [reference/example-charter.md](reference/example-charter.md)

## 安装

### 一行命令——让代理来安装

将以下内容粘贴到你项目中打开的任何 AI 编程代理（Claude Code、Codex、Gemini CLI 等）中：

> **Install Kurdyuk Lite in this repo: follow `https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/BOOTSTRAP.md` — pick the `--agent` that matches you, then run `check` and report the Status line.**

代理会克隆框架、将合约注入其*自身*的指令文件（`CLAUDE.md` / `AGENTS.md` / `GEMINI.md`）、验证安装并报告健康状态——零手动操作，适用于任何代理。它遵循的操作手册是 [`BOOTSTRAP.md`](BOOTSTRAP.md)。

### 手动安装

```bash
git clone https://github.com/LARIkoz/kurdyuk-lite.git ~/.kurdyuk-lite
~/.kurdyuk-lite/bin/kurdyuk-lite init .      # injects the contract into ./CLAUDE.md + copies templates
~/.kurdyuk-lite/bin/kurdyuk-lite check .     # → Status: UP TO DATE
```

或者用一条命令完成克隆 + 初始化 + 验证，同时选择写入哪个代理文件：

```bash
curl -fsSL https://raw.githubusercontent.com/LARIkoz/kurdyuk-lite/main/bin/kurdyuk-install | bash -s -- --agent claude .
```

`init` 是幂等且无破坏的：它向你项目的指令文件中注入一个标记块（会先备份已有文件），将模板放入 `.kurdyuk-lite/`，并更新 `.gitignore`。再次运行即可升级。

<a id="works-with-any-agent"></a>

## 适用于任何代理

合约是纯 Markdown——任何能加载项目指令文件的编程代理都能运行它。`init` 会为你选择的代理写入对应文件：

```bash
kurdyuk-lite init .                 # Claude Code  → CLAUDE.md   (default)
kurdyuk-lite init . --agent codex   # Codex / others → AGENTS.md
kurdyuk-lite init . --agent gemini  # Gemini CLI   → GEMINI.md
kurdyuk-lite init . --agent all     # all three at once
```

`AGENTS.md` 是跨工具标准，因此 `--agent codex` 也涵盖其他支持 AGENTS.md 的代理。使用其他工具（Cursor、Aider 等）？将其指向 `CLAUDE-contract.md`，或者将注入的块复制到该工具自己的指令文件中。`check` 无论合约存在于哪个文件中都一样工作。

## 快速开始

在你的仓库中打开 Claude，粘贴 `.kurdyuk-lite/STARTER-PROMPT.md` 或者直接说出你想构建什么。代理会确认进入 Kurdyuk Lite 模式，创建运行文件夹，并开始第一阶段。

## 何时使用

- **3-7 个任务，1-2 个会话** → Kurdyuk Lite 的最佳适用场景。
- **8 个以上任务、多会话、需要设计验证门禁** → 你已经超出了 Lite 的范围；拆分工作或使用更重量级的流程。
- **一行修复或快速重构** → 不需要框架。别把章程搬来改个错别字。

## 包含什么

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

## 环境要求

需要能读取项目指令的代理，以及独立审查文档的子代理或模型。测试与 CI 使用目标项目的工具链。

## 致谢

编写 Brief 时，可以选用[产品调研工具包](reference/discovery-toolkit.md)。其中的 JTBD、AJTBD 和转换四力模型有助于明确目标用户、用户要解决的问题及更换现有方案的原因。各方法的出处见工具包。

**标注循环（Annotation cycle）** — 分轮次评审计划的循环（以及若干 Claude Code 工作模式）来自 **Boris Tane**，["How I use Claude Code"](https://boristane.com/blog/how-i-use-claude-code/)。

## 常见问题

**Kurdyuk Lite 是什么？**
Kurdyuk Lite 是面向 AI 编程代理的规格驱动开发框架，将独立评审和测试放在实现之前。

**它和直接使用 Claude Code 有什么不同？**
纯聊天是开放式的：代理可能跳过步骤、跑偏、遗忘。Kurdyuk Lite 增加了门禁（每个阶段需要你的"OK"）、Charter（每个决策都对照书面原则检查）和基于文件的状态（工作在 `/compact` 或新会话后依然存在）。

**它能和 Cursor、Codex、Gemini 或其他 AI 代理一起用吗？**
可以。合约是纯 Markdown。`init --agent codex` 写入 `AGENTS.md`，`--agent gemini` 写入 `GEMINI.md`，`--agent all` 写入所有文件。其他工具可以直接指向 `CLAUDE-contract.md`。Claude Code 是默认且测试最充分的目标。

**这个流程会不会拖慢我？**
审查需要时间。当错误假设或遗漏验收条件会造成返工时，适合使用 Lite。

**能加到已有项目中吗？**
可以。`init` 是无破坏性的：它向已有的 `CLAUDE.md` 注入一个标记块（先备份），并添加 `.kurdyuk-lite/` 文件夹。随时重新运行即可升级。

**我的代码或数据会被发送到任何地方吗？**
本地 CLI 操作文件。你选择的实现代理、独立审查代理及模型提供方会收到提交给它们的材料。GitHub Actions 在你配置的 CI 环境中运行。

**用一句话说，Charter 是什么？**
一份简短的、编号的产品章程——编号顺序即优先级——将"我们该不该做 X？"变成可检验的答案（"违反 P2"），而不是一场讨论。

## 参与贡献

欢迎提交 Issue 和 PR——请参阅 [CONTRIBUTING.md](CONTRIBUTING.md)、[行为准则](CODE_OF_CONDUCT.md) 和[安全政策](SECURITY.md)。版本历史见 [CHANGELOG.md](CHANGELOG.md)。

## 许可证

MIT——见 [LICENSE](LICENSE)。随意使用、fork、随项目发布。
