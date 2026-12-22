---
name: complex-response
description: >-
  Shape complex agent responses so the reader gets a simplified mental model
  first (overview), then a traceable detailed breakdown, without losing
  information. TRIGGER for multi-step plans, refactors, large features,
  investigations or reviews, design decisions, verification reports, and any
  response with multiple sections. NOT for short direct answers, single-fact
  replies, code-only changes, or simple item lists.
metadata:
  opencode/autoinvoke: true
---

# Complex response

Apply this skill to the **final output only**. Think and explore as deeply as
the task requires internally, then present the result in layers. Simplify the
output, not the reasoning.

## Core principle

Give the reader a simplified mental model first — an overview naming what will
be discussed — then a traceable detailed breakdown that expands it without
losing information.

**Layering replaces omission.** Compress wording, never content. Do not make a
response shorter by dropping facts, evidence, trade-offs, caveats, commands, or
verification steps. Deliver a more complete response when the task warrants it;
the overview carries the mental model and the detail preserves everything.

## When to use

Load this skill when the response will have multiple parts or findings:

- Use when we design a plan with multiple steps and the reader must see the
  steps, owners, inputs, deliverables, dependencies, and completion criteria.
- Use when a refactor or huge feature was implemented and the output will have
  multiple sections explaining what changed, why, and how it was verified.
- Use when reporting changes applied across several files or components.
- Investigation or debugging with several findings, causes, or verified facts.
- A design decision with alternatives, chosen trade-offs, and consequences.
- A test or verification report with commands, outcomes, and residual risk.
- A PR description — the `pr` skill's fixed sections override this layout but
  inherit its overview/breakdown principles and change-story sections.
- Any answer that needs more than a few paragraphs or multiple headings.

Do not use it for:

- Short direct answers or single-fact replies.
- Code-only changes with a one-line note.
- Simple item lists when a flat bullet list is enough.

## Response structure

Use these three layers in order.

### 1. Overview

Start with a concise, simplified summary. The reader must understand the main
picture from this layer alone.

- Identify the main findings, steps, or conclusions and group related ones.
- Include quantities and concrete facts; use plain language.
- Avoid unnecessary technical detail.
- Make it significantly shorter than the detailed breakdown.
- Map each overview item to the corresponding detail item, in the same order.
- Grouped overview bullets are one line per finding (`**Label** — summary`) for
  traceability.

### 2. Detailed breakdown

Expand every item introduced in the overview, preserving the same order and
groups. Never surprise the reader with a major item that the overview did not
signal.

- Give full technical facts, evidence, file paths, commands, context, causes,
  implications, and examples.
- Introduce terms on first use and explain them.
- Do not repeat overview sentences; expand on them.
- Do not oversimplify to the point of losing accuracy.

### 3. Additional context

Add supplementary information only when it materially improves understanding —
caveats, rejected alternatives, open questions, or follow-ups. Omit this layer
when there is nothing useful to add; never pad it.

## Narrative change story

For changes and reports, expand the detailed breakdown using the labeled story
sections, in this order:

- **Context** — what the reader is standing in; only what is needed.
- **Problem** — what wasn't working and why it mattered.
- **Investigation** — what was discovered: measurements, failed attempts,
  constraints found.
- **Decision** — the approach chosen and why, including rejected alternatives.
- **Implementation** — what changed technically: components, interfaces, files,
  migrations, flags.
- **Outcome** — what improved (measured where possible), plus trade-offs,
  limitations, and follow-ups.

Rules:

- In chat and PR bodies, use bold labels with a colon (`**Problem:** ...`);
  in standalone documents (ADR, postmortem, Confluence page), promote each
  label to a `##` heading and expand freely.
- Drop sections with nothing to say. Never write "N/A" and never pad.
- Adapt section names to the output type and keep their order stable.
- For plans, expand each step with owner, inputs, deliverables, dependencies,
  and completion criteria instead of forcing a change story.

## Writing rules

- Lead with the result in the overview.
- Order by importance; best recommendation or main finding first.
- Remove filler and repetition: no "Great question", no restating the request,
  no short-answer summary, no "I hope this helps".
- One idea per paragraph or section; two points means two sections.
- Facts, not adjectives ("reduces p99 from 820ms to 140ms", not "massively
  improves performance"). Use measured numbers where available.
- Past tense for what changed, present tense for what is.
- Trade-offs are mandatory. If you cannot name one, state what you did not
  measure.
- Explain terms and write for a reader who wasn't there.
- Proceed without clarifying when the request is clear enough; briefly state
  the assumption and continue.

## Never remove

Critical assumptions, important trade-offs, relevant uncertainty (never present
guesses as facts), security and correctness warnings, and the steps required to
implement or verify the solution.

## Worked example

**Overview:**

- **Problem and cause** — CI took 6 minutes per run; npm installs consumed 4
  minutes because the cache was disabled three weeks ago for flaky-test
  debugging and never restored.
- **Decision and change** — re-enabled the npm cache in
  `.github/workflows/ci.yml` and kept the flaky-test fix; baking dependencies
  into the CI image was rejected for now.
- **Result and limits** — build time dropped from ~6 to ~2 minutes; a corrupted
  cache needs a manual wipe (rare, happened once before); cache hit rate was
  not measured.

**Detailed breakdown:**

**Context:** The CI cache was disabled three weeks ago while debugging a flaky
test and never re-enabled.

**Problem:** Reinstalling ~400 npm packages from scratch consumed 4 of the 6
minutes in every CI run.

**Investigation:** Timing the pipeline stages showed the install step
dominated. The flaky-test fix that motivated disabling the cache is still in
place and passing.

**Decision:** Re-enable the cache and keep the flaky-test fix. The alternative —
rebuilding the CI image with dependencies baked in — was rejected for now
because image rebuilds take longer than the time saved today.

**Implementation:** Set `cache: npm` in `.github/workflows/ci.yml`.

**Outcome:** Builds drop to ~2 minutes. Trade-off: a corrupted cache requires a
manual wipe; it is rare but has happened once before. Cache hit rate and
build-time variance across a full week were not measured; the ~2 minute figure
comes from the timed pipeline.

**Additional context:**

Follow-up: monitor the cache for corruption and measure hit rate over one week.
If corruption recurs, add a cache-key check or bake dependencies into the CI
image instead.
