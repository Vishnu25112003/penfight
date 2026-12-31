#!/usr/bin/env python3
"""Draws the Pen Fighters logo (Plan/Art/Paper and Icons.md) from our own shapes and the
Anton font (SIL Open Font License): the name leaning forward, the I of FIGHTERS a pen
standing on its tip, a gold star where it strikes.

    uv run --with fonttools tools/logo/make_logo.py

Writes game/art/logo/logo.png (see-through around it). Needs rsvg-convert.
tools/pen_box/make_lid_logo.py uses svg() for the print inside the tin.
"""
import os
import subprocess

from fontTools.pens.boundsPen import BoundsPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.ttLib import TTFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FONT = os.path.join(ROOT, "game", "fonts", "anton_regular.ttf")
OUT = os.path.join(ROOT, "game", "art", "logo", "logo.png")
INK, RED, BLUE, GOLD, TIP = "#212F62", "#C8352A", "#2F5FB3", "#E6B33A", "#D9D4C8"
LEAN = -7                  # degrees


def star(x, y, r, fill):
    k = r * 0.28
    return (f'<path d="M {x},{y - r} L {x + k},{y - k} L {x + r},{y} L {x + k},{y + k} L {x},{y + r} '
            f'L {x - k},{y + k} L {x - r},{y} L {x - k},{y - k} Z" fill="{fill}"/>')


def svg(first=INK, second=RED, body=BLUE, cap=INK, tip=TIP, line=INK, spark=GOLD):
    """The logo as an SVG text and its (width, height)."""
    f = TTFont(FONT)
    glyphs, cmap = f.getGlyphSet(), f.getBestCmap()
    cap_h = f["OS/2"].sCapHeight or 1434
    track, space = cap_h * 0.035, cap_h * 0.2
    pen_w = cap_h * 0.2
    x, parts = 0.0, []
    for n, ch in enumerate("PEN FIGHTERS"):
        if ch == " ":
            x += space
            continue
        if ch == "I":
            x += cap_h * 0.035
            # Cap at the top, a little taller than the letters; the tip goes under the line.
            top, shoulder, end, w = -cap_h * 1.1, -cap_h * 0.12, cap_h * 0.13, pen_w
            joint, m = -cap_h * 0.66, x + w / 2
            parts.append(
                f'<g stroke="{line}" stroke-width="{cap_h * 0.03}" stroke-linejoin="round">'
                f'<path d="M {x},{shoulder} L {m},{end} L {x + w},{shoulder} Z" fill="{tip}"/>'
                f'<rect x="{x}" y="{joint}" width="{w}" height="{shoulder - joint}" fill="{body}"/>'
                f'<rect x="{x - w * .06}" y="{top}" width="{w * 1.12}" height="{joint - top}" rx="{w * .14}" fill="{cap}"/>'
                f'<rect x="{x + w * 1.06}" y="{top + w * .3}" width="{w * .2}" height="{cap_h * .3}" rx="{w * .08}" fill="{cap}"/></g>'
                + star(m - w * 1.02, end - w * 0.02, w * 0.5, spark) + star(m + w * 0.95, end + w * 0.03, w * 0.33, spark))
            x += w * 1.26 + cap_h * 0.035 + track
            continue
        g = glyphs[cmap[ord(ch)]]
        b = BoundsPen(glyphs); g.draw(b)
        p = SVGPathPen(glyphs); g.draw(p)
        parts.append(f'<path transform="translate({x - b.bounds[0]:.1f} 0) scale(1 -1)" d="{p.getCommands()}" fill="{first if n < 3 else second}"/>')
        x += b.bounds[2] - b.bounds[0] + track
    slant = 0.123 * cap_h
    pad = cap_h * 0.05
    w, h = x + slant * 1.35 + pad * 2, cap_h * 1.32 + pad * 2
    text = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h:.0f}">'
            f'<g transform="translate({pad + slant * .2:.1f} {pad + cap_h * 1.13:.1f}) skewX({LEAN})">' + "".join(parts) + "</g></svg>")
    return text, (w, h)


def render(text, path, width):
    subprocess.run(["rsvg-convert", "-w", str(width), "-o", path, "-"], input=text.encode(), check=True)


if __name__ == "__main__":
    t, size = svg()
    render(t, OUT, 1200)
    print("wrote", OUT, "shape %.2f" % (size[0] / size[1]))
