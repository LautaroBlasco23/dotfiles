# Workflows

Reusable multi-agent execution architectures. Workflows live in this directory
at the root of dotfiles, separate from task-specific `skills/`, and are synced to
the agent environments (`~/.config/opencode/workflows` and `~/.claude/workflows`).

## Skills vs. Workflows

- **Skills** describe a specific capability, task, or procedure: create E2E tests,
  review code, investigate a bug, implement a feature, capture execution
  knowledge, review accumulated knowledge. A skill tells an agent what to
  accomplish and how to approach one type of task.
- **Workflows** describe a reusable architecture for how agents collaborate to
  solve problems: phases, agent responsibilities, topology, delegation, task
  decomposition, context transfer, parallelization, dependency management,
  completion criteria, error handling/retries, and synthesis/validation. A
  workflow is generic and reusable across different task types.

Keep workflows out of the task-specific skills directory. A skill may compose or
reference a generic workflow instead of defining its own orchestration (for
example, an E2E testing skill can use a generic parallel execution workflow).

## Directory structure

Each workflow is a directory named in kebab-case with a `WORKFLOW.md` definition:

```text
workflows/
├── README.md
└── <workflow-name>/
    ├── WORKFLOW.md
    └── assets or references, when needed
```

`WORKFLOW.md` uses YAML frontmatter, compatible with the skill metadata style
supported by the existing agent tooling:

```markdown
---
name: <workflow-name>
description: >-
  What the workflow does and when to use it.
type: workflow
version: 1
agents:
  - <orchestrator-agent-name>
  - <specialized-agent-name>
skills: []
---

# <Workflow Name>
...
```

Active agent definitions live in the dotfiles `agents/` directory (shared agents
installed into OpenCode and Claude Code agent directories) and
`opencode/agents/` (platform-specific OpenCode agents). Reference agent
definitions by their registered agent name and point to the relevant definition.

## How agents discover and invoke workflows

Agent tools in use do not auto-discover workflows the way they discover skills.
Make workflows discoverable and usable as follows:

- The definitions are synced to `~/.config/opencode/workflows/` and
  `~/.claude/workflows/`, and remain in the dotfiles repository itself.
- Global instructions (`AGENTS.md` / `CLAUDE.md`) tell agents that reusable
  multi-agent execution architectures live in the workflows directory and that a
  workflow is invoked by reading its `WORKFLOW.md` and following its phases,
  delegation, context-transfer, synthesis, and validation rules.
- A user or skill can reference a workflow by name (`default-software-development`)
  or ask for its architecture. The agent loads the matching `WORKFLOW.md` first;
  the workflow's process replaces improvisation.
- In environments that support subagents, the workflow's orchestrator spawns the
  defined specialized agents. In environments that cannot discover a workflow or
  agent automatically, pass the workflow/agent definition path explicitly in the
  prompt and follow the same phases and responsibilities.

## How workflows compose skills and specialized agents

- Workflows define execution phases and delegate each phase to a specialized
  agent with clear boundaries and inputs/outputs.
- Skills are task procedures an agent loads while performing its phase; a workflow
  may list applicable skills, but phase behavior and orchestration stay in the
  workflow.
- Agents receive only the context relevant to their responsibilities. Pass
  explicit artifact references and upstream outputs rather than full conversation
  history.
- When a workflow spawns parallel workers, define explicit file/component
  ownership, task boundaries, completion criteria, and dependency order; validate
  individual contributions before integration.

## Context transfer and synthesis

Every phase should produce structured outputs that subsequent agents can consume.
Prefer explicit artifact references in the task working location over conversation
history, keeping traceability from objectives to requirements, design,
implementation, tests, and final validation. These execution artifacts are local
to the task; never commit project-specific artifacts into the global `.memory/`
repository.

A workflow's synthesizer consolidates stage outputs, checks cross-phase coherence
and completeness, and validates the result against the original objective. It
must independently evaluate consistency rather than concatenate reports, and must
not declare completion without sufficient evidence. It coordinates final
remediation with the orchestrator when gaps remain.

## Agent Reviewer integration

Complex workflows must include the **Agent Reviewer** as an explicit final phase
after synthesis/validation. Provide concrete execution evidence, not only a vague
success summary: objective, strategy, skills/workflows/agents used, decomposition
and delegation decisions, worker instructions/outputs, problems and rework,
orchestration and synthesizer effectiveness, validation results, outcome, and
explicit user feedback. The Reviewer evaluates the workflow/agents themselves,
saves reusable observations in `.memory/observations/`, and may create pending
suggestions in `.memory/suggestions/`. It never modifies active workflows or
agents.

Ordinary tasks may invoke the Agent Reviewer as a subagent when appropriate, but
knowledge capture must not become an unconditional noisy step.

## Compatibility notes

- Both OpenCode and Claude Code receive the skills, shared agents, workflows, and
  root `AGENTS.md` (installed as `~/.config/opencode/AGENTS.md` and
  `~/.claude/CLAUDE.md`) through `sync.sh`.
- Platform-specific OpenCode agents remain in `opencode/agents/`; shared
  workflow/reviewer agent definitions live in `agents/` and are synced into both
  agent directories. Avoid duplicating the same agent filename in both sources.
- Workflows are documentation-driven architectures, not a runtime plugin format.
  If a platform lacks native subagent support, invoke agents sequentially with the
  workflow and role definitions passed explicitly.
