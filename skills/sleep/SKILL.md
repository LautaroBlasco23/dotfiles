---
name: sleep
description: >-
  Periodic meta-level evaluation of the entire AI setup: inspects the active
  setup, reads ALL accumulated observations and existing suggestions in the
  dotfiles .memory/ repository, identifies cross-execution patterns, and writes
  actionable pending improvement suggestions plus a dated review report. TRIGGER
  when the user explicitly invokes /sleep or asks to run the sleep review. DO NOT
  auto-invoke for ordinary tasks.
metadata:
  opencode/autoinvoke: false
---

# /sleep

## Purpose

Periodically evaluate accumulated knowledge and improve the architecture of the
entire AI setup. Run this from the dotfiles repository.

Agent Reviewer operates at the execution level: it evaluates individual task
executions. `/sleep` operates at the system level: it evaluates accumulated
knowledge across executions and identifies structural improvements.

`/sleep` is an analyst and proposal generator. It must never apply changes to
active agents, skills, workflows, prompts, or configurations, and it must never
approve suggestions. All proposals stay `pending` until a human decides.
`.memory/` is local and gitignored: create missing category directories on
demand, and never commit memory content.

## Step 1 — Understand the current AI setup

Inspect the active setup:

- Agent definitions (dotfiles `agents/` and platform-specific agent dirs).
- Agent instructions and global configuration files (root `AGENTS.md` and synced
  copies).
- Skills in `skills/`.
- Workflows in `workflows/` and workflow documentation.
- Existing tooling and integrations (plugins, scripts).
- Relevant synchronization mechanisms (`sync.sh`, `install.sh`) and how
  components are installed into agent environments.

Understand how the components work together before evaluating proposals.

## Step 2 — Read all accumulated observations

Read ALL relevant documents under `.memory/observations/`, not only recent ones.
Look for patterns across the entire accumulated history. When the repository is
large, process the information in manageable batches without silently skipping
observations; note any batch limitations in the report.

## Step 3 — Review existing suggestions

Read all existing suggestions under `.memory/suggestions/` (including proposals
from earlier `/sleep` runs and Agent Reviewer proposals). Determine:

- Which are still relevant.
- Which are already implemented in the active setup.
- Which have supporting evidence from subsequent observations.
- Which overlap with other proposals.
- Which should be consolidated.
- Which should be rejected or marked obsolete.
- Which deserve further investigation.
- Which could produce meaningful improvements.

Do not assume every suggestion is valid. You may mark clearly superseded,
duplicate, invalid, or already-implemented suggestions `obsolete` with a reason,
but never set `approved` or `implemented`; rejection/approval of still-valid
proposals remains a human decision and should be recommended in the report.

## Step 4 — Identify patterns and opportunities

Find recurring observations and relationships across categories. Examples:

- Multiple observations suggest creating a specialized agent.
- Different tasks expose the same weakness in an existing workflow.
- Several observations show the synthesizer receives insufficient context.
- Repeated user corrections suggest missing global instructions.
- Existing skills repeatedly need the same complementary capability.
- Different workflows reveal opportunities to standardize orchestration.
- Multiple agents duplicate responsibilities that could be consolidated.

Prioritize improvements to the overall AI architecture rather than isolated
tactical optimizations.

## Step 5 — Evaluate possible improvements

Consider all relevant change types, and only create justified proposals:

- **Agents:** create specialized agents, improve responsibilities, reduce overlap,
  improve instructions and communication.
- **Skills:** create task-specific skills, improve existing skills, split overly
  complex skills, introduce reusable procedures.
- **Workflows:** create reusable multi-agent architectures, improve orchestration,
  delegation, decomposition, execution phases, synthesis, validation, and recovery.
- **Prompts and configurations:** improve global instructions, standardize
  recurring behavior, remove contradictions, clarify conventions.
- **Tooling:** identify useful tools/integrations, improve automation and
  synchronization, reduce unnecessary complexity.

Do not force improvements into every category.

## Step 6 — Generate suggestions

Save each proposed improvement under the appropriate category:

```text
.memory/suggestions/
├── agents/
├── skills/
├── workflows/
├── orchestration/
├── prompts/
└── tooling/
```

Every suggestion must be independently understandable and include:

- Title.
- Problem or opportunity.
- Supporting observations.
- Evidence and reasoning.
- Proposed solution.
- Expected benefits.
- Potential drawbacks or trade-offs.
- Affected components.
- Suggested implementation steps.
- Validation criteria.
- Related suggestions.
- Frontmatter `status: pending` (plus `id`, `type: suggestion`, `category`,
  `created_at`, `source_agent: sleep`, `confidence`, `tags`, and related IDs).

Make proposals actionable, not merely conceptual:

- For new agents, include a proposed agent definition when sufficiently justified.
- For new skills, include a proposed `SKILL.md` when sufficiently justified.
- For new workflows, include a proposed workflow definition with phases,
  responsibilities, delegation strategy, context requirements, and
  synthesis/validation rules.
- For improvements to existing components, specify the affected file and provide
  proposed changes or a sufficiently detailed patch.

Avoid duplicates; update or consolidate existing suggestions instead. Include
supporting evidence in the proposal so a human can validate the reasoning later.

## Step 7 — Produce a review report

Save a dated report under `.memory/reviews/` (for example `2026-12-17.md`),
creating the directory if missing. Include:

- Date and scope of the review.
- Number of observations analyzed and existing suggestions reviewed.
- Important recurring patterns.
- Highest-value opportunities.
- New suggestions created (with paths/IDs).
- Existing suggestions updated, consolidated, or marked obsolete.
- Suggestions considered obsolete or rejected, with reasons.
- Important trade-offs.
- Recommended implementation priorities.
- Recommended human decisions (approve/reject) for pending suggestions.

Organize recommendations by impact and implementation effort. If no valuable
improvements are discovered, explicitly report that result rather than inventing
proposals.

Finally, update `.memory/index.md` for all new/updated suggestions and the new
report. Report a concise summary to the user: observations analyzed, suggestions
created/changed, report path, and the highest-priority recommendations.

## Locating memory

Resolve the dotfiles repository root with `git rev-parse --show-toplevel` when
running inside dotfiles; `/sleep` is designed to run from the dotfiles
repository. `.memory/` is local and gitignored; never commit it. The formats and
lifecycle are documented in `docs/memory.md`.
