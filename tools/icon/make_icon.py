#!/usr/bin/env python3
"""Pen Fighters app icon and store pictures (Plan/Art/Paper and Icons.md), from our own shapes.

    uv run --with fonttools tools/icon/make_icon.py

Writes to game/art/icon/:
  icon_512.png               store icon and project icon (paper and pens together)
  icon_192.png               Android launcher icon (older phones)
  adaptive_foreground.png    432 x 432, the pens only, inside the middle 66% safe zone
  adaptive_background.png    432 x 432, notebook paper
  adaptive_monochrome.png    432 x 432, white pens for themed icons
and store/feature_graphic.png (1024 x 500) next to the Plan's release notes.
Needs rsvg-convert.
"""
import os
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "game", "art", "icon")
STORE = os.path.join(ROOT, "store")
sys.path.insert(0, os.path.join(ROOT, "tools", "logo"))
import make_logo  # noqa: E402

PAPER = "#EFE8D6"
RULE = "#A9C3E6"
MARGIN = "#E0786C"
INK = "#212F62"
RED = "#C8352A"
NAVY = "#25325F"
GOLD = "#E6B33A"


def paper(w, h, rule_gap, margin_x, rules=True):
    s = [f'<rect width="{w}" height="{h}" fill="{PAPER}"/>']
    if rules:
        y = rule_gap * 1.2
        while y < h:
            s.append(f'<rect x="0" y="{y:.1f}" width="{w}" height="{max(2, rule_gap / 18):.1f}" fill="{RULE}"/>')
            y += rule_gap
        s.append(f'<rect x="{margin_x}" y="0" width="{max(3, rule_gap / 12):.1f}" height="{h}" fill="{MARGIN}"/>')
    return s


def pen(cx, cy, length, angle, body, cap, scale=1.0, mono=None):
    """A pen lying at an angle: body, cap with clip, a pointed tip."""
    t = f'translate({cx} {cy}) rotate({angle}) scale({scale})'
    L = length / 2
    if mono:
        body = cap = mono
        tip = mono
        out = mono
    else:
        tip = "#D9D4C8"
        out = INK
    w = 22
    return (f'<g transform="{t}" stroke="{out}" stroke-width="7" stroke-linejoin="round">'
            f'<path d="M {-L},{-w} L {L - 34},{-w} L {L},0 L {L - 34},{w} L {-L},{w} Z" fill="{body}"/>'
            f'<path d="M {L - 34},{-w} L {L},0 L {L - 34},{w} Z" fill="{tip}"/>'
            f'<rect x="{-L}" y="{-w - 2}" width="{L * 0.75:.0f}" height="{2 * w + 4}" rx="6" fill="{cap}"/>'
            f'<rect x="{-L + 14}" y="{-w - 12}" width="{L * 0.5:.0f}" height="10" rx="4" fill="{cap}"/>'
            '</g>')


def pens(mono=None):
    """The picture in a 432 box: our pen striking another, which flies off with motion lines."""
    s = []
    lines = mono or RED
    for k, (x, y) in enumerate(((150, 120), (132, 150), (150, 180))):
        s.append(f'<path d="M {x - 40 + k * 6},{y} L {x + 10},{y - 10}" stroke="{lines}" stroke-width="13" stroke-linecap="round"/>')
    s.append(pen(250, 150, 170, 28, "#2F5FB3", "#DADADA", mono=mono))
    s.append(pen(196, 290, 200, -20, NAVY, RED, mono=mono))
    star = mono or GOLD
    s.append(f'<path d="M 258,236 l 10,-26 l 10,26 l 26,10 l -26,10 l -10,26 l -10,-26 l -26,-10 Z" fill="{star}"/>')
    return s


def svg(w, h, parts, view=None):
    vb = view or f"0 0 {w} {h}"
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="{vb}">' + "".join(parts) + "</svg>"


def render(text, path, w, h):
    subprocess.run(["rsvg-convert", "-w", str(w), "-h", str(h), "-o", path, "-"], input=text.encode(), check=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(STORE, exist_ok=True)
    # Full icon: paper with rounded corners is drawn by the phone; we fill the square.
    full = paper(432, 432, 72, 60) + ['<g transform="translate(-20 -12) scale(1.1)">'] + pens() + ['</g>']
    render(svg(432, 432, full), os.path.join(OUT, "icon_512.png"), 512, 512)
    render(svg(432, 432, full), os.path.join(OUT, "icon_192.png"), 192, 192)
    # Adaptive: the phone may cut the outer third, so the pens are shrunk into the middle.
    fg = [f'<g transform="translate(43 43) scale(0.8)">'] + pens() + ['</g>']
    render(svg(432, 432, fg), os.path.join(OUT, "adaptive_foreground.png"), 432, 432)
    render(svg(432, 432, paper(432, 432, 60, 96)), os.path.join(OUT, "adaptive_background.png"), 432, 432)
    mono = [f'<g transform="translate(43 43) scale(0.8)">'] + pens(mono="#FFFFFF") + ['</g>']
    render(svg(432, 432, mono), os.path.join(OUT, "adaptive_monochrome.png"), 432, 432)
    # Store feature graphic, 1024 x 500: the logo over a desk edge, one pen knocking another off.
    logo, (lw, lh) = make_logo.svg()
    inner = logo[logo.index("<g "):logo.rindex("</svg>")]
    k = 800 / lw
    fx = paper(1024, 500, 50, 70) + [
        f'<g transform="translate(112 48) scale({k:.5f})">{inner}</g>',
        f'<rect x="-20" y="392" width="700" height="130" rx="10" fill="#C99A5B" stroke="{INK}" stroke-width="7"/>']
    for y, x0, x1 in ((318, 120, 215), (343, 92, 200), (368, 130, 215)):
        fx.append(f'<path d="M {x0},{y} L {x1},{y}" stroke="{RED}" stroke-width="10" stroke-linecap="round"/>')
    fx += [pen(420, 348, 340, 0, "#2F5FB3", NAVY, 1.05), pen(790, 366, 300, 38, NAVY, RED, 1.05), make_logo.star(640, 330, 44, GOLD)]
    render(svg(1024, 500, fx), os.path.join(STORE, "feature_graphic.png"), 1024, 500)
    print("icon written to", OUT, "and", STORE)


if __name__ == "__main__":
    main()
