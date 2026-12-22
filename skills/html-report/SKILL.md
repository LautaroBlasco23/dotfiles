---
name: html-report
description: >-
  Present investigations, implementation ideas, plans, workflows, comparisons,
  or evidence summaries as one self-contained offline editorial HTML report,
  then open the verified report in the default browser. TRIGGER only when the
  user explicitly invokes /html-report or explicitly asks for an HTML report.
  DO NOT auto-invoke for ordinary explanations, plans, or multi-section
  responses.
metadata:
  opencode/autoinvoke: false
---

# HTML Report

## Purpose

`/html-report` is an explicit-only **presentation skill**, not a new analysis,
research, or orchestration workflow. It takes material the agent already
produced and renders it as one rich, self-contained offline HTML file, opened
in the default browser after verification.

The report is supplementary to Markdown. It never replaces canonical repository
docs, PR descriptions (`pr`), or editable plans (`plan-file`). Thinking happens
first; the HTML file is a dated, verifiable presentation snapshot.

## Invoking

- Trigger only on `/html-report` or an explicit request for an HTML report.
  Never auto-invoke.
- If invoked alongside a planning or investigation task, finish the thinking
  first, then render the report. The report presents the analysis; it does not
  substitute for it.
- If no analysis exists in the conversation, derive the report from the current
  task context. Never deliver a placeholder or lorem-ipsum file.
- On update requests, regenerate the report from fresh source material and
  re-verify. Never hand-patch generated HTML.
- If the request is really a PR description, editable plan, or canonical repo
  doc, say so and use that medium instead (or in addition); build an HTML
  report only if the user still wants one.

## Output rules

Write exactly one file:
`/tmp/opencode/reports/<slug>/report.html`

- `<slug>` is a content-based kebab-case name (e.g.
  `auth-cache-investigation`, not `report1`). If the name is taken by a
  different report, pick a distinct slug; reuse a directory only when updating
  that same report.
- Create no files in the repository, `.memory/`, or synced config. Temporary
  verification artifacts live under `/tmp/opencode/` and are removed before
  finishing.
- No external assets or network access: inline CSS, inline SVG, and tiny inline
  JS only. No CDN, web fonts, remote images, external scripts, iframes,
  telemetry, or runtime fetches. The single file must render offline.
- Never include secrets, credentials, tokens, `.env` content, private keys,
  internal hostnames, or unnecessary personal or customer data. Treat the
  report as internal unless the user explicitly says it is safe to share.
- Size target 40–90 KB; hard cap ~150 KB unless the user explicitly approves
  more. Prefer CSS and inline SVG over embedded raster images.

## Compose existing skills

- `complex-response`: use its overview → detailed breakdown → additional
  context layering and writing rules (lead with the result, facts over
  adjectives, explain terms, mandatory trade-offs, never drop caveats). For
  changes and reports, use the narrative change story — Context, Problem,
  Investigation, Decision, Implementation, Outcome — dropping empty sections
  and never padding with "N/A". For plans, expand each step with owner, inputs,
  deliverables, dependencies, and completion criteria.
- `diagram`: any inline SVG follows the `diagram` skill's house palette,
  computed geometry, conservative text metrics, and render-and-verify rule.
  Keep labels legible and never deliver an unverified diagram.
- Boundaries: `pr` owns PR descriptions, `plan-file` owns editable plan files,
  ordinary replies own flat chat lists, and Markdown owns canonical repo docs. Do not
  duplicate or override those formats.

## Content contract

Adapt sections to the subject; keep this order unless there is a reason.

1. **Bottom line first** — conclusion, recommendation, principal findings, or
   critical warnings in the opening block, before any detail.
2. **Executive summary** — the simplified mental model: what was investigated
   or proposed, what matters, main trade-offs, and the next action.
3. **Context, problem, scope, assumptions** — what the reader is standing in,
   what was and was not examined, and explicit assumptions.
4. **Main analysis with evidence** — detailed breakdown in the same order as
   the overview, with file paths, commands, facts, and sources. Use the
   narrative change story for changes and postmortem-style reports; use
   owner/inputs/deliverables/dependencies/criteria for plans.
5. **Comparisons** — options × criteria in tables, not prose walls. Include
   trade-offs and rejected alternatives.
6. **Risks, limitations, uncertainties** — severity shown with text plus color,
   and an explicit "What was not verified" entry. Label qualitative judgments
   as qualitative. Never fabricate metrics, benchmarks, test results, sources,
   or measured impact.
7. **Recommendations and next steps** — actionable and ordered, with owners or
   completion criteria where relevant.
8. **Provenance footer** — date, source files inspected, verification steps
   actually run, and checks that could not run.

Drop sections with nothing to say. Never pad or invent findings.

## Editorial design system

Maximize clarity, not visual complexity: editorial hierarchy over component
density.

- Warm paper background (`#FBFAF7`) with a subtle dot grid; serif display
  headings over a clean sans body; one restrained indigo primary accent plus
  semantic green (positive/verdict), amber (warning/mixed), red (critical),
  and gray (neutral). Never rely on color alone.
- Content column ~760–900 px (`--maxw: 928px` with side padding). Body 15–16 px
  at 1.5–1.65 line-height; H1 32–40 px; H2 22–26 px; H3 17–19 px; metadata and
  captions 12–13 px.
- Whitespace is the primary grouping device. No cards inside cards, no shadows
  by default, no decorative gradients. Borders only for meaningful separation
  (section rules, verdict bar, table rows). If a card radius is needed, keep
  6–10 px.
- Badges and status dots only for genuine states or classifications (fit,
  severity, pass/fail); always pair color with text.
- Paragraphs for explanation, lists for parallel information, tables for
  comparisons, diagrams for relationships, code blocks for implementation, and
  callouts sparingly for conclusions or warnings. Callouts use a left rule,
  not a boxed card.
- Progressive disclosure: the executive layer is always visible (verdict,
  summary, key risks, caveats), the supporting layer is visible in normal
  sections, and only deep-dive technical detail may go in `<details>`. Never
  put conclusions, core evidence, risks, or required caveats in closed
  disclosures.
- Apply the **Squint Test**: if the page at a glance reads as a dashboard,
  badge soup, or decoration, trim until the hierarchy reads as a document.

## Accessibility, responsive, and print

- Semantic HTML5 landmarks (`header`, `nav`, `main`, `section`, `footer`), one
  `<h1>`, ordered headings, and section `aria-labelledby`.
- Skip link to main content; visible `:focus-visible` outline; full keyboard
  access; sufficient contrast; respect `prefers-reduced-motion`.
- SVG: `role="img"` with `<title>` and `<desc>`; wide figures sit in a labelled
  horizontally scrollable region (`role="region"`, `aria-label`, `tabindex="0"`).
- Tables: `<caption>`, `scope="col"`/`scope="row"` headers, and mobile stacking
  via `data-label` attributes under ~820 px.
- No horizontal page overflow down to 360 px. Check long code, tables, and
  figures.
- Print stylesheet: hide nav, skip link, and buttons; avoid breaking figures,
  risks, table rows, and headings; print includes essential content.

## Static-first and interactivity

- Build with native semantics: `<details>`/`<summary>`, anchor links, and
  headings. Every critical fact must be readable with JavaScript disabled.
- Tiny inline JS only as progressive enhancement (active TOC highlighting,
  expand/collapse supplementary details via a button hidden until JS runs). No
  hover-only interactions and no JS-dependent content.

## Template and generation

- Start from `reference/report-template.html` next to this skill. Copy it to
  `/tmp/opencode/reports/<slug>/report.html`, keep its tested design tokens and
  base CSS, replace every `[Replace with ...]` placeholder, and delete demo
  sections or components that do not apply.
- Do not deliver placeholder text, empty sections, or demo labels. Every
  remaining sentence must be real content from the analysis.
- For inline diagrams, follow `diagram`: compute geometry in a script where
  possible, emit plain SVG attributes, use conservative text metrics, render
  to PNG under `/tmp/opencode/`, inspect it, and iterate. Delete temporary
  render artifacts before finishing.

## Verification gate

Run these checks before delivery; record what actually ran in the provenance
footer and handoff:

- Parse the markup (e.g., Python `html.parser`): balanced structure, exactly
  one `<h1>`, no duplicate IDs, every internal `#anchor` resolves.
- Scan for external URLs/assets (`http://`, `https://`, `//` URLs, `src=`,
  `<link>`, `<iframe>`, `<img>`, `@import`, `fetch`, `XMLHttpRequest`,
  `sendBeacon`) and for secrets/credential patterns. Both must be clean
  (internal SVG `url(#id)` references are fine).
- Headless render at desktop (~1440 px) and mobile (~390 px and ~360 px):
  inspect screenshots for overflow, clipping, overlap, and legibility; confirm
  `document.scrollingElement.scrollWidth <= window.innerWidth` at each width;
  no console errors; no network requests beyond the local file.
- Keyboard/focus check: skip link, TOC links, details toggle, visible focus.
- Print check: print preview or headless print-to-PDF succeeds, nav and buttons
  are hidden, essential content is present, and blocks do not split badly.
- If a check cannot run (e.g., no headless browser available), say so
  explicitly in the report/footer and final message. Never claim checks that
  did not run.

## Browser handoff

After the file is written and checks pass:

- Open the report once in the default browser, non-blocking, using the
  platform opener (`xdg-open` or `gio open` on Linux, `open` on macOS, `start`
  on Windows) or `$BROWSER` with the absolute `file://` URL. Redirect output,
  run in the background, and do not wait for the browser to close or relaunch
  it on every edit.
- In headless/SSH/CI environments, or if the opener is missing or fails,
  degrade gracefully: print the absolute file path and a ready-to-run open
  command instead. Never fail the task because the browser could not launch.
- State the report path and whether it was opened or a fallback command was
  printed in the final message.

## Delivery checklist

- [ ] One self-contained file at `/tmp/opencode/reports/<slug>/report.html`; no repo, `.memory/`, or config writes.
- [ ] Offline: zero external assets or network requests; no secrets or personal data.
- [ ] Bottom line first; layered sections; trade-offs, limitations, and "what was not verified" present.
- [ ] Editorial design followed; no card soup, badge soup, or color-only meaning.
- [ ] Accessibility: one h1, landmarks, skip link, SVG title/desc, table captions/headers, focus.
- [ ] Markup, offline, desktop/mobile render, console/network, and print checks run (or explicitly reported as not run).
- [ ] Browser opened, or fallback path and open command reported.

## Anti-patterns (MUST NOT)

- Auto-invoke for ordinary explanations, plans, or multi-section replies.
- Write reports or temporary artifacts into the repository, `.memory/`, or synced config.
- Replace canonical Markdown docs, PR descriptions, or editable plans.
- Load anything from the network or embed external fonts, images, scripts, or iframes.
- Include secrets, credentials, env-file content, or personal data.
- Fabricate metrics, benchmarks, sources, or test results.
- Use color-only or hover-only meaning, or hide essential content in closed details.
- Build a dashboard, card-heavy layout, badge soup, or decorative clutter.
- Claim verification that did not run.
- Block delivery waiting for the browser or relaunch it on every edit.
