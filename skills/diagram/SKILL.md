---
name: diagram
description: Create diagrams as SVG using Python scripts, saving only the .py and .svg (PNG is a temporary verification render), in a hand-drawn whiteboard house style. TRIGGER when: user asks for a diagram, visualization, architecture diagram, data model, request flow, sequence diagram, hierarchy, state machine, or component overview. Covers generation, styling, rendering, and self-verification of the rendered image.
---

# Diagram Skill

## Purpose

Produce accurate diagrams as SVG (hand-computed geometry, generated deterministically by a Python script) in the house hand-drawn sketch style described below, rendered temporarily to PNG for visual verification before delivery. Only the Python script and SVG are saved; the PNG is a disposable verification artifact. Optimize for comprehension and correctness first — the sketch style is the consistent house look, not an excuse for clutter. Never deliver an unverified diagram.

## Workflow

1. **Understand the source**
   - Extract components, entities, fields, relationships, constraints, and flows.
   - Preserve names, types, optionality, cardinality, direction, and business rules.
   - Never invent components, relationships, or constraints.
   - Ask a question only when missing information materially affects correctness.

2. **Choose the representation**
   - Data models: entity boxes with fields, keys, and labeled relationships.
   - Architecture / request flows: boxes, boundaries, directed arrows, protocols as arrow labels.
   - Sequences: participant headers with horizontal ordered exchanges.
   - Hierarchies: top-down trees. State machines: states with labeled transitions.
   - One concern per diagram. Split structure / data / behavior into separate diagrams when they mix.
   - When splitting, lead with a small overview diagram, then each detail diagram, all titled.

3. **Write a Python script that emits the SVG**
   - The script and the SVG are the deliverables. The script is the source of truth.
   - Fix issues by editing the script and regenerating. Never hand-edit a generated .svg.
   - Compute geometry in the script (coordinates from box sizes, not magic numbers scattered in strings).
   - A small constant (unit grid, stroke width) beats a clever one.
   - Reuse the helpers in `reference/sketch.py` (copy next to the script or import by path) for the house style.

4. **Render to PNG (verification only)**
   - Render to a temp path, never into the project: `magick <name>.svg /tmp/opencode/diagrams/<name>.png`
   - Use the verified-supported SVG feature set below; unsupported constructs silently disappear.

5. **Verify visually, then iterate**
   - Read the temp PNG back (it is an image; you can inspect it).
   - Fix overlaps, clipping, misaligned connectors, wrong directions, and re-render until clean.
   - Leave the temp PNG out of the project and out of the delivery.

## File conventions

- Default location: a `diagrams/` directory in the target project. Save only `diagrams/<name>.py` and `diagrams/<name>.svg` — never save the rendered PNG there or anywhere in the project. Ask if the project already has a different diagram convention.
- PNGs are verification artifacts only; render them under `/tmp/opencode/diagrams/` (or delete them after inspection).
- Name by content, not by number: `auth-flow.py`, not `diag2.py`.
- Deliver by referencing the SVG (and mention the `.py` script as the editable source). ASCII approximations are never a substitute output; do not also generate ASCII unless explicitly requested.

## SVG constraints (plain attributes only)

ImageMagick's built-in SVG renderer supports these (all verified) and struggles with exotic SVG:

**Allowed:** `rect` (including `rx` for rounded corners), `line`, `polygon`, `path` (including jittered/curved paths), `text` (with `text-anchor` and `letter-spacing`), `circle`, `ellipse`, `defs`/`marker` for arrowheads, `stroke-dasharray`, `opacity` and group `opacity`, plain fills/strokes.

**Forbidden (renders wrong or silently dropped):** CSS classes or `<style>` blocks — every attribute inline; `foreignObject`; `filter` effects; `tspan` for rich layout — one text element per line, positioned directly; null `font-family`.

- Always declare `viewBox` with explicit margins and an explicit opaque background: first element is `<rect ... fill="#FBFAF6"/>` (the paper color; any opaque fill works), or the PNG comes back transparent. `reference/sketch.py`'s `svg_header()` emits this.
- Arrowheads: either define a `marker` once in `defs` and reference it with `marker-end="url(#arrow)"`, or draw the head as a `polygon` (what `sketch_arrow()` does; safer for thick/short arrows).
- Default canvas: a 16:9 slide, `viewBox="0 0 1280 720"`; keep a single diagram at width ≤ 1280 viewBox units. Split instead of shrinking labels.
- Fonts (all installed; verify with `fc-list | grep -i virgil` and fall back to the listed alternates):
  - Handwriting: `font-family="Virgil, DejaVu Sans, sans-serif"` — title, headings, body, bullets.
  - Monospace: `font-family="Source Code Pro, Liberation Mono, monospace"` — uppercase eyebrow labels and code-like annotations.

## Default visual style (house style)

The default look is a clean hand-drawn whiteboard/excalidraw-style slide. Apply it unless the user asks for another style. A reference implementation of the primitives lives in `reference/sketch.py`.

- **Canvas**: 1280×720 off-white paper `#FBFAF6` with a faint dot grid (`#E3E1DA`, ~32px spacing, ~1.1px radius, drawn as plain `<circle>` elements — not a `<pattern>`).
- **Wobbly geometry**: rounded rectangles are paths with seeded jitter (~1.1px) on their edges and `rx ≈ 14`; arrows are quadratic curves with slight jitter and a filled triangular head. Seed all randomness so reruns are identical.
- **Box colors** (pastel fill + saturated 2.6px outline; color carries meaning consistently across the diagram):
  - neutral `#F5F5F3` / `#4A4A4A` — clients, entry points, foundation band
  - blue `#EAF4FC` / `#2E86C1` — API / ingress / edge
  - purple `#F1ECFB` / `#7B4FD1` — orchestration / core logic
  - green `#ECF7EF` / `#2E9B57` — durable / relational storage
  - red `#FCEDEC` / `#D9534F` — cache / ephemeral state
  - amber `#FDF6E3` / `#E09A2B` — documents / logs / evals
- **Typography hierarchy**:
  - Title: Virgil, large (~40–44), dark ink `#2F2F2F`, centered or left-aligned at the top.
  - Subtitle / takeaway line: ~16, muted grey `#7A7A7A`, right under the title.
  - Box eyebrow: 11px uppercase mono, bold, `letter-spacing ≈ 1.4`, in the box's outline color.
  - Box heading: Virgil ~22–24.
  - Body / bullets: Virgil ~14–16, ink `#2F2F2F`, line height ≈ 1.5, bullets as `•` lines (own `text` element per line).
  - Footnote annotation: mono ~12–13, e.g. `[ ~20% probabilistic core ]`.
  - Optional footer credit: ~12, light grey, bottom-right, caption only — never required.
- **Layout**: left-to-right pipeline with a 1→1→N fan-out to stores; a full-width bordered band at the bottom for a foundation / CI-CD / platform layer. Arrows keep ink color `#2F2F2F` and 2.2px stroke.
- **Keep it legible**: the sketch look must not hide structure — same stroke weight, padding, and gap rules as below; color roles consistent; no decorative scribbles, icons, or drop shadows.

## Text metrics (the main source of overlap bugs)

SVG text has unknown exact width. Use conservative estimates and never rely on rendering:

- Estimate average character width as ~0.6 × font-size (bold ~0.65, digits ~0.55); for Virgil ~0.54 regular / 0.58 bold. `reference/sketch.py` has `text_width()` and `wrap_lines()`.
- Box width ≥ text width + 2 × padding, padding ≥ 16 (12 for small labels).
- Prefer `text-anchor="middle"` on a computed box center over left-aligned guesses off box edges.
- One text line per `text` element. For multi-line labels, emit each line as its own `text` with computed `y` (line height ≈ font-size × 1.4).
- Min gap between boxes: 48 horizontal / 40 vertical. Min gap between a label and an unrelated edge: 12.
- If in doubt, make it bigger and verify the PNG.

## Verification checklist (read the PNG and check)

- No text clipped by or overflowing its box; no two labels overlapping.
- Every connector starts and ends on box edges (not floating, not crossing over boxes).
- Arrow direction and any labels match the actual data/control flow.
- Cardinality / multiplicity labels correct and legible.
- Related boxes grouped; boundaries drawn where meaningful; consistent border and arrow styles across diagrams in the same set.

## Design rules (carry over, condensed)

- Left-to-right for pipelines; top-to-bottom for layered systems.
- Crossing lines are a signal to restructure the layout, not a fact to accept.
- Distinguish containment (nested boxes) from dependency (arrows). Distinguish sync (solid) from async (dashed) arrows and say the meaning once in label text.
- Keys: mark PK, FK, nullable with `?`, keep field names verbatim from source.
- Never remove validation details (e.g. `id (PK, FK)`) to make the diagram prettier.

## Renderer fallback

If `magick` is unavailable or produces clearly broken output (missing shapes, black regions), install `cairosvg` in a disposable venv and rerun (still writing the PNG to a temp path only):

```bash
python3 -m venv /tmp/opencode/svgvenv
/tmp/opencode/svgvenv/bin/pip install --quiet cairosvg
/tmp/opencode/svgvenv/bin/python -m cairosvg <name>.svg -o /tmp/opencode/diagrams/<name>.png
```
