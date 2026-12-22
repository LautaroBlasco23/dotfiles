---
name: subagent-usage
description: >-
  Reference for choosing, creating, and delegating to subagents from an
  implementation plan. TRIGGER when the main agent delegates work, spawns a
  subagent, or needs an agent that does not exist yet. Contains the current
  subagent table, selection procedure, on-the-fly agent creation, and
  delegation and validation rules.
---

# Subagent Usage

## Purpose

Use this skill whenever the main agent turns an implementation-plan step into
delegated work. Search the table first. If a well-defined subagent fits, use it;
if none fits, create a focused subagent on the fly.

The main agent remains the orchestrator: it owns the plan, gives every subagent
enough context to succeed, validates the results, and integrates them.

## Subagent table

| Agent | Source | Use for | Notes |
| --- | --- | --- | --- |
| `explore` | OpenCode built-in | Broad read-only searches across many files, directories, or naming conventions | Cannot edit; finds where things are, not deep review |
| `general` | OpenCode built-in | Multi-step research or isolated tasks with broad tool access | Cannot launch subagents; use for bounded work with no specialized agent |
| `orchestrator` | Shared `agents/` | Coordinating the `default-software-development` workflow, SDLC stages, remediation, synthesizer, and final reviewer | Use for complex multi-stage lifecycles, not a single focused step |
| `planning-agent` | Shared `agents/` | Stage 1: feasibility, scope, constraints, risks, milestones, initial strategy | Leaves detailed requirements and design to later stages |
| `requirements-analysis-agent` | Shared `agents/` | Stage 2: testable requirements, acceptance criteria, and SRS | Needs objective and planning context |
| `design-agent` | Shared `agents/` | Stage 3: HLD/LLD, components, interfaces, data models, trade-offs | Needs approved requirements |
| `development-agent` | Shared `agents/` | Stage 4: implementation, unit tests, and integration | Follows approved design; may delegate bounded subtasks |
| `testing-agent` | Shared `agents/` | Stage 5: independent evaluation, test execution, defects, and quality findings | Needs requirements, design, and implementation |
| `test-auditor` | Shared `agents/` | Read-only audit of existing test quality: weak, tautological, redundant, over-mocked, implementation-coupled, flaky, misleading, or low-value tests, with classifications and evidence-backed recommendations | Never creates or edits tests or production code; trigger when tests are added, modified, or worked around, and before test work is considered complete |
| `synthesizer` | Shared `agents/` | Cross-stage coherence checks and final delivery report | Validates and synthesizes; does not rewrite stage outputs |
| `agent-reviewer` | Shared `agents/` | Reviewing completed executions or explicit `remember` requests and capturing reusable AI-setup knowledge in `.memory/` | Not a code reviewer; never modifies active configurations |

`main` is the primary agent, not a subagent. Keep this table in sync with the
actual agent definitions in `agents/`, `opencode/agents/`, and each platform's
built-in agents whenever agents are added, changed, or removed.

## Selection procedure

1. **State the step.** Take the implementation-plan step's capability,
   constraints, inputs, expected deliverable, and completion criteria.
2. **Search the table by capability, not name.** Prefer a specialized shared
   agent over a general one when it fits.
3. **Use the matching agent.** Record the chosen agent (and model, if the
   subagent does not inherit the parent model) in the plan or execution evidence.
4. **Create a subagent on the fly only when no table entry fits.** Do not fall
   back to doing the work in the main agent just because no existing agent
   matches.
5. **Parallelize only independent steps.** Spawn concurrent subagents with
   disjoint ownership and no overlapping files; pass upstream outputs and respect
   dependencies.

### Models

A subagent inherits the parent model unless its definition configures `model`.
Do not set or change a model without a reason from the plan or observed
evidence. Record each delegated step's agent, model, task type, and outcome in
the execution evidence so the Agent Reviewer can capture which agents and models
are useful and which are not.

## Creating a subagent on the fly

Create a focused agent definition when the table has no good match and the step
is worth delegating.

1. **Name the role** in kebab-case by capability: `docs-writer`,
   `test-runner`, `migration-reviewer`.
2. **Choose the location.**
   - For a task-specific agent, use the project-local OpenCode agents directory:
     `.opencode/agents/<name>.md` (discovered from the current directory
     upward). This is the default so global configuration is not polluted.
   - For a reusable shared agent, create it in the dotfiles repository:
     `agents/<name>.md` (synced to OpenCode and Claude Code) or
     `opencode/agents/<name>.md` (OpenCode only). Do this only when the agent is
     meant to be permanent in the active setup.
   - In Claude Code, use the equivalent project or global agents directory.
3. **Write a minimal definition**:

   ```markdown
   ---
   name: <name>
   description: <single capability and when to use it>
   mode: subagent
   # model: provider/model#variant   # only when justified
   # permissions: ...                # restrict tools for read-only roles
   ---
   # <Role>

   <Responsibilities, boundaries, inputs, outputs, and completion criteria.>
   ```

4. **Keep it narrow.** One role, explicit boundaries (what not to do), and clear
   completion criteria. Give it only the context and ownership it needs.
5. **Load and invoke it.** OpenCode applies agent configuration changes live;
   use `/reload` if it is not visible. Invoke the new agent by name with the
   delegation prompt.
6. **Clean up or promote.** Remove a task-scoped definition when the task ends
   unless the user wants to keep it. Never leave global active configuration
   changes silently. A reusable agent should be proposed for the dotfiles setup
   with explicit user approval; the Agent Reviewer can capture that suggestion.
7. **Fallback.** If creating a definition is not possible in the current
   environment or not worthwhile for a tiny step, use `general` with a tightly
   scoped role prompt that acts as the missing specialist and note the limitation
   in the execution evidence.

## Delegation prompt checklist

Give each subagent:

- **Step and objective:** which implementation-plan step it owns and why.
- **Context:** relevant files, artifacts, decisions, and upstream outputs. Pass
  references instead of the full conversation history.
- **Ownership and boundaries:** files/components it may change and what it must
  not touch.
- **Completion criteria:** expected deliverable, verification to run, and report
  format.
- **Dependencies and blockers:** what is already done and when to ask for help.

## After delegation

- Validate each result against its completion criteria with evidence (inspect
  diffs, run tests or checks). Do not accept unverified claims.
- Integrate in dependency order and update the implementation plan.
- Route gaps or defects to the responsible subagent as remediation.
- Before finishing meaningful work, invoke `agent-reviewer` with the execution
  evidence, including which agents and models were effective or ineffective for
  each task, so reusable observations and pending suggestions are saved in
  `.memory/`.
