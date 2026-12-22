---
name: remember
description: >-
  Save reusable knowledge from the current or a recent conversation into the
  dotfiles .memory/ repository so it can be processed later by /sleep. TRIGGER
  when the user asks the agent to remember something from the conversation
  ("remember this", "remember what we discussed", "save this to memory",
  "@remember", "/remember"). Uses the agent-reviewer subagent or the main agent
  directly to write observations. Does not store transcripts or project-specific
  details and never modifies active configurations.
---

# Remember

## Purpose

Turn an explicit user request ("remember this conversation", "remember what we
discussed") into reusable AI-setup knowledge saved in the dotfiles `.memory/`
repository for later processing such as `/sleep`.

Runs only on explicit user request. It is not automatic capture of every finished
task; normal Agent Reviewer capture at the end of meaningful work is separate.

## What to Capture

Convert the conversation into reusable AI-setup knowledge:

- User feedback, preferences, and corrections (what the user liked, rejected, or changed).
- Decisions and their rationale, including rejected options.
- Reusable methods, steps, prompts, styles, presentation rules, and conventions
  (for example how diagrams were made, which information matters, how to organize
  and present it, what looked good).
- Pitfalls, failure modes, and things that had to be reworked.
- Important generalizable constraints discovered along the way.

Distinguish observed facts from hypotheses. Abstract away project-specific names
and details: keep the transferable lesson, not the instance.

## What Not to Capture

- Full conversation transcripts, raw logs, or message dumps.
- Secrets, credentials, tokens, or private configuration values.
- Proprietary code or private project content.
- Project architectures, repository details, or implementation specifics.

If the user asks to remember something project-specific, store only the
generalized reusable lesson and tell the user what was excluded and why.

## Procedure

1. **Scope the request.** Determine what the user wants remembered from the
   current or prior conversation: use their pointer plus directly related
   context. Ask one short clarification only if the reference is genuinely
   unclear. Stay within what was actually discussed; do not invent evidence.
2. **Distill and deduplicate.** Extract candidate reusable findings and drop
   task-specific or incidental details. Read existing `.memory/observations/`
   and `.memory/suggestions/` (scan filenames, titles, tags) and update or
   reference existing entries instead of duplicating them.
3. **Choose the capture route.**
   - Delegate to the `agent-reviewer` subagent for substantive conversations
     (multiple decisions, preferences, or lessons; long sessions; design or
     diagram work) or when subagent support exists. Give it a concise structured
     evidence brief: topic/objective, what was done, user changes/feedback,
     decisions and conventions, methods/tools/steps, outcomes and what worked,
     candidate reusable lessons, and scope boundaries/exclusions. Pass artifact
     references instead of raw transcript content. The reviewer saves via the
     `memory-capture` skill.
   - Use the main agent directly, following `memory-capture`, when the capture is
     small or single-finding, subagents are unavailable, or speed matters.
   Either route is acceptable; both must follow the same boundaries.
4. **Resolve the memory root.** Locate the dotfiles repository root with
   `git rev-parse --show-toplevel` when inside dotfiles; otherwise use the global
   checkout (`~/dotfiles/.memory`, or `~/dotfiles/main/.memory` in the worktree
   container layout). Never create a project-local `.memory/` directory.
5. **Save observations.** Write under `.memory/observations/<category>/` using
   the `memory-capture` format: kebab-case filename, YAML frontmatter with `id`,
   `type: observation`, `category`, `created_at`, `source_agent` set to the actual
   capturer (`agent-reviewer` or `main`), optional `source_workflow`,
   `confidence`, and `tags`; body sections Observation, Context, Evidence,
   Potential Impact, Related Components. Pick the matching category (`agents`,
   `skills`, `workflows`, `orchestration`, `prompts`, `tooling`, `general`) and
   create directories on demand.
6. **Suggestions are opt-in.** Do not create suggestions by default. Only when
   the conversation contains a clear, concrete proposed improvement, write a
   `pending` suggestion per `memory-capture` under `.memory/suggestions/`.
   Never apply an improvement; never approve or implement suggestions; never
   modify active agents, skills, workflows, prompts, or global configs; never
   commit `.memory/` (it is gitignored).
7. **Update the index.** Add or update entries in `.memory/index.md` for every
   created or changed observation or suggestion.
8. **Validate.** Confirm the saved files exist with valid frontmatter and all
   required sections, that no duplicates were introduced, and that no active
   configuration was touched. The main agent validates the result even when
   capture was delegated.
9. **Report concisely.** State the memory root, files created or updated, key
   saved lessons, anything intentionally excluded and why, and that `/sleep` can
   process the accumulated memory later.

## Example

Conversation: diagrams were generated and iterated with the user; the user
gave feedback on which information mattered, how it was organized, and what
looked good.

Good observation (abstracted, reusable):

- Observation: Lead with a compact overview diagram before detail diagrams, and
  keep each diagram to one concern; present entities with explicit labels and
  verify rendered output visually before delivering.
- Evidence: user approved the organized layout after an earlier dense single
  diagram was rejected as hard to read.
- Excluded: the project's component names, file paths, schema fields, the exact
  SVG script, and the conversation transcript. Replace them with the general
  method ("generate, render, inspect, iterate") and the user's presentation
  preference.

## Guardrails

- Explicit user request only; never auto-capture every task.
- Only reusable AI-setup knowledge; no transcripts, logs, secrets, or project
  details.
- Never modify active agents, skills, workflows, prompts, or global configs.
- Never approve or implement suggestions; suggestions stay `pending`.
- Never commit `.memory/`; never create a project-local `.memory/`.
- Preserve provenance (`source_agent`) and keep evidence concise and factual.
- See `docs/memory.md` and the `memory-capture` skill for canonical formats.
