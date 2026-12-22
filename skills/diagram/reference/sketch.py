"""Hand-drawn sketch-style SVG helpers for the diagram skill.

Deterministic: every jitter is seeded, so reruns produce the same SVG.
Pure plain-SVG attributes (no CSS, filters, or foreignObject) so ImageMagick
renders them correctly.

Usage: copy this file next to the diagram script or import it by path:
    from sketch import *
"""

import random

# --- tokens ----------------------------------------------------------------

PAPER = "#FBFAF6"
INK = "#2F2F2F"
MUTED = "#7A7A7A"
DOT_GRID = "#E3E1DA"

# color -> (pastel fill, saturated outline / accent)
PALETTE = {
    "neutral": ("#F5F5F3", "#4A4A4A"),
    "blue": ("#EAF4FC", "#2E86C1"),
    "purple": ("#F1ECFB", "#7B4FD1"),
    "green": ("#ECF7EF", "#2E9B57"),
    "red": ("#FCEDEC", "#D9534F"),
    "amber": ("#FDF6E3", "#E09A2B"),
}

HAND = "Virgil, DejaVu Sans, sans-serif"  # Excalidraw's font, installed as Virgil
MONO = "Source Code Pro, Liberation Mono, monospace"

# --- estimates -------------------------------------------------------------


def text_width(s, size, bold=False):
    """Conservative width estimate for Virgil; err on the wide side."""
    return len(s) * size * (0.58 if bold else 0.54)


def wrap_lines(s, size, max_width, bold=False):
    words, lines, cur = s.split(), [], ""
    for wd in words:
        cand = (cur + " " + wd).strip()
        if cur and text_width(cand, size, bold) > max_width:
            lines.append(cur)
            cur = wd
        else:
            cur = cand
    if cur:
        lines.append(cur)
    return lines


# --- canvas ----------------------------------------------------------------


def svg_header(width, height, bg=PAPER):
    return [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {width} {height}" '
        f'width="{width}" height="{height}">',
        f'<rect x="0" y="0" width="{width}" height="{height}" fill="{bg}"/>',
    ]


def dot_grid(width, height, spacing=32, radius=1.1, fill=DOT_GRID, offset=None):
    out = []
    off = spacing // 2 if offset is None else offset
    for y in range(off, height, spacing):
        for x in range(off, width, spacing):
            out.append(f'<circle cx="{x}" cy="{y}" r="{radius}" fill="{fill}"/>')
    return out


# --- shapes ----------------------------------------------------------------


def _edge(x1, y1, x2, y2, rng, amp, steps):
    pts = []
    for i in range(1, steps):
        t = i / steps
        pts.append(
            (
                x1 + (x2 - x1) * t + rng.uniform(-amp, amp),
                y1 + (y2 - y1) * t + rng.uniform(-amp, amp),
            )
        )
    return pts


def wobbly_rect(x, y, w, h, rx=14, seed=0, amp=1.1, steps=3):
    """Return a path `d` for a slightly hand-drawn rounded rectangle."""
    rng = random.Random(seed)
    rx = min(rx, w / 2, h / 2)
    cmds = [f"M {x + rx:.1f} {y:.1f}"]

    def line_to(px, py):
        cmds.append(f"L {px:.1f} {py:.1f}")

    for px, py in _edge(x + rx, y, x + w - rx, y, rng, amp, steps):
        line_to(px, py)
    cmds.append(f"Q {x + w:.1f} {y:.1f} {x + w:.1f} {y + rx:.1f}")
    for px, py in _edge(x + w, y + rx, x + w, y + h - rx, rng, amp, steps):
        line_to(px, py)
    cmds.append(f"Q {x + w:.1f} {y + h:.1f} {x + w - rx:.1f} {y + h:.1f}")
    for px, py in _edge(x + w - rx, y + h, x + rx, y + h, rng, amp, steps):
        line_to(px, py)
    cmds.append(f"Q {x:.1f} {y + h:.1f} {x:.1f} {y + h - rx:.1f}")
    for px, py in _edge(x, y + h - rx, x, y + rx, rng, amp, steps):
        line_to(px, py)
    cmds.append(f"Q {x:.1f} {y:.1f} {x + rx:.1f} {y:.1f}")
    cmds.append("Z")
    return " ".join(cmds)


def box(x, y, w, h, color="neutral", seed=0, rx=14, stroke_width=2.6, amp=1.1):
    fill, stroke = PALETTE[color]
    return (
        f'<path d="{wobbly_rect(x, y, w, h, rx, seed, amp)}" fill="{fill}" '
        f'stroke="{stroke}" stroke-width="{stroke_width}" stroke-linejoin="round"/>'
    )


def sketch_arrow(x1, y1, x2, y2, curve=0.0, seed=0, color=INK, width=2.2, amp=1.0,
                 head_len=12.0, head_half=5.5, dashed=False):
    """Curved hand-drawn arrow from (x1, y1) to (x2, y2). curve bends the shaft."""
    rng = random.Random(seed)
    dx, dy = x2 - x1, y2 - y1
    dist = (dx * dx + dy * dy) ** 0.5 or 1.0
    px, py = -dy / dist, dx / dist  # perpendicular
    cx = (x1 + x2) / 2 + px * curve * dist + rng.uniform(-amp, amp)
    cy = (y1 + y2) / 2 + py * curve * dist + rng.uniform(-amp, amp)

    tx, ty = x2 - cx, y2 - cy
    tlen = (tx * tx + ty * ty) ** 0.5 or 1.0
    tx, ty = tx / tlen, ty / tlen
    bx, by = x2 - tx * head_len, y2 - ty * head_len
    nx, ny = -ty, tx
    dash = ' stroke-dasharray="7 6"' if dashed else ""
    return "\n".join(
        [
            f'<path d="M {x1:.1f} {y1:.1f} Q {cx:.1f} {cy:.1f} {x2:.1f} {y2:.1f}" '
            f'fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"{dash}/>',
            f'<polygon points="{x2:.1f},{y2:.1f} '
            f'{bx + nx * head_half:.1f},{by + ny * head_half:.1f} '
            f'{bx - nx * head_half:.1f},{by - ny * head_half:.1f}" fill="{color}"/>',
        ]
    )


# --- text ------------------------------------------------------------------


def _esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def text(x, y, s, size=15, fill=INK, anchor="start", font=HAND,
         weight="normal", letter_spacing=None, opacity=None):
    attrs = [
        f'x="{x:.1f}"',
        f'y="{y:.1f}"',
        f'font-family="{font}"',
        f'font-size="{size}"',
        f'fill="{fill}"',
        f'text-anchor="{anchor}"',
    ]
    if weight != "normal":
        attrs.append(f'font-weight="{weight}"')
    if letter_spacing:
        attrs.append(f'letter-spacing="{letter_spacing}"')
    if opacity is not None:
        attrs.append(f'opacity="{opacity}"')
    return f'<text {" ".join(attrs)}>{_esc(s)}</text>'


def eyebrow(x, y, s, color, size=11):
    """Small uppercase mono label (box category, band title)."""
    return text(x, y, s.upper(), size=size, fill=color, font=MONO,
                weight="bold", letter_spacing="1.4")
