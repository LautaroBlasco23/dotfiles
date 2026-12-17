---
name: memory-capture
description: >-
  Extract reusable AI-setup knowledge from a completed task execution and store
  it in the dotfiles .memory/ repository. TRIGGER when the Agent Reviewer or a
  workflow needs a consistent procedure for saving observations or pending
  improvement suggestions. Does not capture project-specific details or modify
  active configurations.
---

# Memory Capture

## Purpose

Provide a lightweight, consistent procedure for turning completed execution
evidence into reusable knowledge about the AI setup: agents, instructions,
skills, workflows, orchestration, prompts, and tooling.

The Agent Reviewer owns the analytical judgment. This skill owns the repeatable
capture procedure. If invoked directly without an execution review, apply the
same boundaries: capture only reusable AI-setup knowledge.

## Boundaries

- Never store project architectures, repository details, implementation details,
  transcripts, raw logs, credentials, secrets, or proprietary code.
- Never capture something merely because a task finished. Only plausible
  long-term value for the AI setup belongs in memory.
- Never modify active agents, skills, workflows, prompts, or global configs.
- Never approve or implement a suggestion.
- Never create a project-local memory directory. `.memory/` at the dotfiles root
  is global. It is local and gitignored: never commit memory content; create
  missing category directories on demand.

## Procedure

1. **Analyze the execution information.** Read the objective, strategy, agents,
   skills/workflows used, delegation, which agents and models handled which
   tasks and whether they were effective, orchestration, synthesis, validation,
   problems, rework, outcome, and explicit user feedback. Note evidence gaps
   instead of inventing facts.
2. **Identify reusable findings.** Keep findings about how the AI setup worked
   or could work better. Drop task-specific and incidental details.
3. **Separate facts from hypotheses.** Put observed behavior in the observation
   and mark inferences as hypotheses in the impact/context sections.
4. **Check for duplication.** Read related files in `.memory/observations/` and
   `.memory/suggestions/` (scan filenames, tags, and titles). Update or reference
   an existing document rather than creating a duplicate.
5. **Create or update observations.** Choose the matching category under
   `.memory/observations/` (`agents`, `skills`, `workflows`, `orchestration`,
   `prompts`, `tooling`, or `general`), creating the directory if missing. Use a
   descriptive kebab-case filename and
   Markdown with YAML frontmatter: `id`, `type: observation`, `category`,
   `created_at`, `source_agent`, optional `source_workflow`, `confidence`
   (`low`/`medium`/`high`), and `tags`. Include sections: Observation, Context,
   Evidence, Potential Impact, Related Components. For agent or model
   effectiveness, include the agent, model (configured or inherited), task
   type, and outcome in the Evidence section.
6. **Create pending suggestions when justified.** For a concrete improvement,
   choose the matching category under `.memory/suggestions/` (`agents`, `skills`,
   `workflows`, `orchestration`, `prompts`, or `tooling`) and write an
   independently understandable proposal with `type: suggestion`,
   `status: pending`, supporting observations, evidence and reasoning, proposed
   solution, expected benefits, trade-offs, affected components, implementation
   steps, validation criteria, and related suggestions. Include a proposed
   definition (agent/skill/workflow) or a detailed change/patch when justified.
7. **Preserve provenance and evidence.** Reference the executing agent, source
   workflow, related observations, and affected components. Keep evidence concise.
8. **Update the index.** Add or update the entry in `.memory/index.md`.
9. **Report concise results.** List files created or updated and any finding you
   intentionally did not save because it lacked reusable value.

## Locating memory

Resolve the dotfiles repository root: use `git rev-parse --show-toplevel` when
working inside dotfiles; otherwise use the existing global checkout
(`~/dotfiles/.memory/`, or `~/dotfiles/main/.memory/` in the worktree container
layout). `.memory/` is local and gitignored; never commit it. The formats and
lifecycle are documented in `docs/memory.md`.
