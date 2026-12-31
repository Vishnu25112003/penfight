#!/usr/bin/env python3
"""Pen Fighters faces (Plan/Art/Faces.md), drawn from our own vector shapes.

Half-body school portraits: navy waistcoat, white shirt and tie, soft shading, a clean
dark outline, and a small prop or expression. Every face comes from the same parts, so
the set stays alike. No outside images, fonts or models are used.

    python3 tools/faces/make_faces.py            # writes game/art/faces/*.svg and *.png
    python3 tools/faces/make_faces.py --preview DIR  # also each expression, in DIR

Needs rsvg-convert (librsvg) for the PNGs (512 x 512, transparent background).
"""
import os
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "game", "art", "faces")
SIZE = 512

INK = "#2A2230"
# The drawing is made on a 512 grid, then scaled up so the head fills more of the frame
# (the top of the hair near the top edge, the waistcoat running off the bottom).
FRAME = "translate(-51.2 -50) scale(1.2)"
LINE = 6
SHIRT = "#F5F2EA"
SHIRT_SHADE = "#D9D3C6"
NAVY = "#25325F"
NAVY_SHADE = "#1A2445"
TIE = "#25325F"
TIE_STRIPE = "#C8352A"

SKIN = {
    "light": "#F3D2B8",
    "fair": "#E9BC95",
    "tan": "#D49C6C",
    "brown": "#B47B4E",
    "deep": "#8C5A3A",
    "dark": "#61402B",
}
HAIR = {
    "black": "#1F1A1C",
    "dark_brown": "#3B2619",
    "brown": "#6A4127",
    "auburn": "#8A3B22",
    "blonde": "#D7A957",
}


def shade(hex_color, f):
    """Darker (f < 1) or lighter (f > 1) version of a colour."""
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    if f < 1:
        r, g, b = (int(c * f) for c in (r, g, b))
    else:
        r, g, b = (int(c + (255 - c) * (f - 1)) for c in (r, g, b))
    return "#%02X%02X%02X" % (r, g, b)


def stroke(w=LINE):
    return f'stroke="{INK}" stroke-width="{w}" stroke-linejoin="round" stroke-linecap="round"'


# --- Body ----------------------------------------------------------------------

def body():
    s = []
    # Shirt and shoulders.
    s.append(f'<path d="M 34,520 C 40,430 110,392 196,378 L 316,378 C 402,392 472,430 478,520 Z" fill="{SHIRT}" {stroke()}/>')
    # Waistcoat panels (a V-neck), with a darker right side.
    s.append(f'<path d="M 112,520 C 120,456 140,412 192,388 L 256,488 L 256,520 Z" fill="{NAVY}" {stroke()}/>')
    s.append(f'<path d="M 400,520 C 392,456 372,412 320,388 L 256,488 L 256,520 Z" fill="{NAVY_SHADE}" {stroke()}/>')
    # Waistcoat rib edge along the V.
    s.append(f'<path d="M 198,396 L 256,478 L 314,396" fill="none" stroke="{shade(NAVY, 1.35)}" stroke-width="5" stroke-linecap="round"/>')
    # Tie.
    s.append(f'<path d="M 244,404 L 268,404 L 276,470 L 256,488 L 236,470 Z" fill="{TIE}" {stroke(5)}/>')
    s.append(f'<path d="M 240,432 L 272,422 M 238,456 L 274,446" stroke="{TIE_STRIPE}" stroke-width="5"/>')
    s.append(f'<path d="M 242,386 L 270,386 L 266,406 L 246,406 Z" fill="{TIE}" {stroke(5)}/>')
    # Collar points.
    s.append(f'<path d="M 214,372 L 246,392 L 226,420 L 204,384 Z" fill="{SHIRT}" {stroke(5)}/>')
    s.append(f'<path d="M 298,372 L 266,392 L 286,420 L 308,384 Z" fill="{SHIRT}" {stroke(5)}/>')
    # Fold shadows on the shirt shoulders.
    s.append(f'<path d="M 120,404 C 104,430 96,470 94,520" fill="none" stroke="{SHIRT_SHADE}" stroke-width="6" opacity="0.8"/>')
    s.append(f'<path d="M 392,404 C 408,430 416,470 418,520" fill="none" stroke="{SHIRT_SHADE}" stroke-width="6" opacity="0.8"/>')
    return s


def neck(skin):
    dark = shade(skin, 0.82)
    return [
        f'<path d="M 222,300 L 222,374 Q 256,404 290,374 L 290,300 Z" fill="{skin}" {stroke()}/>',
        # Shadow under the jaw.
        f'<path d="M 224,318 Q 256,352 288,318 L 288,346 Q 256,372 224,346 Z" fill="{dark}" opacity="0.55"/>',
    ]


# --- Head ------------------------------------------------------------------------

HEAD = "M 256,92 C 322,92 354,138 354,206 C 354,276 318,328 256,334 C 194,328 158,276 158,206 C 158,138 190,92 256,92 Z"


def head(skin, face_shape):
    dark = shade(skin, 0.86)
    s = []
    for x, flip in ((160, 1), (352, -1)):
        s.append(f'<ellipse cx="{x}" cy="226" rx="20" ry="30" fill="{skin}" {stroke()}/>')
        s.append(f'<path d="M {x + 8 * flip},214 q {-8 * flip},12 0,26" fill="none" stroke="{dark}" stroke-width="5" stroke-linecap="round"/>')
    d = HEAD
    if face_shape == "round":
        d = "M 256,94 C 326,94 356,142 356,210 C 356,282 314,330 256,334 C 198,330 156,282 156,210 C 156,142 186,94 256,94 Z"
    elif face_shape == "long":
        d = "M 256,88 C 318,88 350,136 350,206 C 350,286 316,336 256,342 C 196,336 162,286 162,206 C 162,136 194,88 256,88 Z"
    s.append(f'<path d="{d}" fill="{skin}" {stroke()}/>')
    # Soft shade down the right side of the face.
    s.append(f'<path d="M 330,150 C 352,200 350,262 318,306 C 300,326 282,332 262,334 C 300,312 330,262 330,150 Z" fill="{dark}" opacity="0.6"/>')
    return s


def eyes(expression, glasses):
    s = []
    for x in (218, 294):
        ry = 13 if expression != "happy" else 9
        cy = 228 if expression != "happy" else 230
        if expression == "happy":
            # Smiling eyes: closed arcs.
            s.append(f'<path d="M {x - 14},{cy + 2} Q {x},{cy - 14} {x + 14},{cy + 2}" fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round"/>')
        else:
            s.append(f'<ellipse cx="{x}" cy="{cy}" rx="11" ry="{ry}" fill="{INK}"/>')
            s.append(f'<circle cx="{x + 4}" cy="{cy - 5}" r="4" fill="#FFFFFF"/>')
    # Eyebrows.
    if expression == "upset":
        brows = ["M 196,204 L 234,214", "M 316,204 L 278,214"]
    elif expression == "happy":
        brows = ["M 198,202 Q 216,190 236,200", "M 314,202 Q 296,190 276,200"]
    else:
        brows = ["M 198,204 Q 216,196 236,202", "M 314,204 Q 296,196 276,202"]
    for b in brows:
        s.append(f'<path d="{b}" fill="none" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>')
    if glasses:
        for x in (218, 294):
            s.append(f'<rect x="{x - 26}" y="206" width="52" height="44" rx="14" fill="#FFFFFF" fill-opacity="0.18" {stroke(5)}/>')
        s.append(f'<path d="M 244,224 Q 256,216 268,224" fill="none" {stroke(5)}/>')
    return s


def nose_mouth(skin, expression):
    s = [f'<path d="M 256,244 Q 250,266 258,272" fill="none" stroke="{shade(skin, 0.62)}" stroke-width="5" stroke-linecap="round"/>']
    for x in (198, 314):
        s.append(f'<ellipse cx="{x}" cy="268" rx="17" ry="10" fill="#E0705C" opacity="0.28"/>')
    if expression == "happy":
        s.append(f'<path d="M 222,288 Q 256,334 290,288 Z" fill="#8E2F2A" {stroke(5)}/>')
        s.append('<path d="M 228,292 L 284,292 Q 278,302 256,302 Q 234,302 228,292 Z" fill="#FFFFFF"/>')
    elif expression == "upset":
        s.append(f'<path d="M 230,306 Q 256,288 282,306" fill="none" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>')
    else:
        s.append(f'<path d="M 230,292 Q 256,314 282,292" fill="none" stroke="{INK}" stroke-width="6" stroke-linecap="round"/>')
    return s


# --- Hair ------------------------------------------------------------------------

def hair_back(style, color):
    c = color
    if style == "long":
        return [f'<path d="M 150,200 C 140,110 200,70 256,70 C 312,70 372,110 362,200 C 366,280 382,350 396,404 C 340,420 172,420 116,404 C 130,350 146,280 150,200 Z" fill="{c}" {stroke()}/>']
    if style == "bob":
        return [f'<path d="M 146,206 C 140,112 198,72 256,72 C 314,72 372,112 366,206 C 370,256 368,300 356,326 C 300,336 212,336 156,326 C 144,300 142,256 146,206 Z" fill="{c}" {stroke()}/>']
    if style == "plaits":
        return [
            f'<path d="M 150,204 C 142,112 200,72 256,72 C 312,72 370,112 362,204 Z" fill="{c}" {stroke()}/>',
            f'<path d="M 344,250 C 370,290 372,350 360,404 L 336,404 C 342,350 336,300 322,262 Z" fill="{c}" {stroke()}/>',
            f'<path d="M 168,250 C 142,290 140,350 152,404 L 176,404 C 170,350 176,300 190,262 Z" fill="{c}" {stroke()}/>',
            f'<circle cx="164" cy="404" r="12" fill="{TIE_STRIPE}" {stroke(5)}/>',
            f'<circle cx="348" cy="404" r="12" fill="{TIE_STRIPE}" {stroke(5)}/>',
        ]
    return []


def hair_front(style, color):
    c = color
    hi = shade(color, 1.35)
    s = []
    if style == "short":
        s.append(f'<path d="M 156,214 C 144,122 198,78 262,80 C 330,82 366,128 356,214 C 344,172 326,150 300,144 C 270,158 226,148 204,160 C 182,172 166,190 156,214 Z" fill="{c}" {stroke()}/>')
    elif style == "side_part":
        s.append(f'<path d="M 156,216 C 142,120 200,76 266,80 C 334,84 368,132 356,216 C 350,176 338,152 318,142 C 290,150 250,148 222,134 C 206,160 180,176 156,216 Z" fill="{c}" {stroke()}/>')
        s.append(f'<path d="M 230,138 C 260,150 296,150 320,140" fill="none" stroke="{hi}" stroke-width="5" stroke-linecap="round" opacity="0.7"/>')
    elif style == "curly":
        bumps = [(170, 190, 26), (176, 150, 30), (204, 116, 32), (240, 98, 32), (278, 98, 32), (314, 114, 32), (338, 148, 30), (344, 190, 26)]
        path = "M 154,214 " + " ".join(f"A {r},{r} 0 0 1 {x},{y}" for x, y, r in bumps) + " L 358,214 C 340,170 300,150 256,150 C 212,150 172,170 154,214 Z"
        s.append(f'<path d="{path}" fill="{c}" {stroke()}/>')
        for x, y in ((210, 120), (262, 104), (312, 122)):
            s.append(f'<path d="M {x - 10},{y + 6} q 10,-12 20,0" fill="none" stroke="{hi}" stroke-width="4" stroke-linecap="round" opacity="0.7"/>')
    elif style == "spiky":
        s.append(f'<path d="M 156,214 L 162,150 L 182,166 L 192,108 L 220,138 L 236,86 L 258,128 L 280,84 L 296,130 L 326,100 L 330,154 L 352,144 L 356,214 C 336,176 300,158 256,158 C 212,158 176,176 156,214 Z" fill="{c}" {stroke()}/>')
    elif style == "buzz":
        s.append(f'<path d="M 162,196 C 160,128 204,94 256,94 C 308,94 352,128 350,196 C 330,158 296,144 256,144 C 216,144 182,158 162,196 Z" fill="{c}" {stroke(5)}/>')
    elif style in ("long", "bob"):
        s.append(f'<path d="M 156,212 C 146,120 200,80 256,80 C 312,80 366,120 356,212 C 340,186 330,168 318,160 L 300,178 L 288,156 L 262,176 L 246,154 L 224,176 L 210,158 C 186,170 168,186 156,212 Z" fill="{c}" {stroke()}/>')
    elif style == "plaits":
        s.append(f'<path d="M 156,214 C 146,122 200,80 256,80 C 312,80 366,122 356,214 C 346,170 306,140 256,138 C 214,140 172,166 156,214 Z" fill="{c}" {stroke()}/>')
        s.append(f'<path d="M 256,84 L 256,138" stroke="{shade(color, 0.6)}" stroke-width="4"/>')
    if style not in ("buzz", "spiky"):
        s.append(f'<path d="M 190,112 C 210,98 236,92 256,92" fill="none" stroke="{hi}" stroke-width="6" stroke-linecap="round" opacity="0.6"/>')
    return s


# --- Props -------------------------------------------------------------------------

def hand(skin, x, y):
    return [f'<path d="M {x - 34},{y + 30} C {x - 40},{y - 6} {x - 20},{y - 30} {x + 6},{y - 26} C {x + 34},{y - 22} {x + 40},{y + 8} {x + 30},{y + 34} Z" fill="{skin}" {stroke()}/>',
            f'<path d="M {x - 22},{y - 6} L {x + 20},{y - 10} M {x - 24},{y + 8} L {x + 22},{y + 4}" stroke="{shade(skin, 0.75)}" stroke-width="4" stroke-linecap="round"/>']


def prop(kind, skin):
    s = []
    if kind == "pencil":
        s.append(f'<path d="M 120,470 L 190,330 L 208,338 L 140,478 Z" fill="#F2C230" {stroke(5)}/>')
        s.append(f'<path d="M 190,330 L 204,300 L 208,338 Z" fill="#F1D7B0" {stroke(5)}/>')
        s.append(f'<path d="M 199,312 L 204,300 L 205,316 Z" fill="{INK}"/>')
        s.append(f'<path d="M 120,470 L 112,486 L 132,494 L 140,478 Z" fill="#E98A9A" {stroke(5)}/>')
        s += hand(skin, 150, 440)
    elif kind == "eraser":
        s += hand(skin, 360, 444)
        s.append(f'<rect x="322" y="396" width="78" height="44" rx="10" fill="#EE8FA0" transform="rotate(-14 361 418)" {stroke(5)}/>')
        s.append(f'<rect x="322" y="396" width="34" height="44" rx="8" fill="#5A8FD8" transform="rotate(-14 361 418)" {stroke(5)}/>')
    elif kind == "book":
        s.append(f'<path d="M 84,520 L 98,404 L 222,416 L 214,520 Z" fill="#C8352A" {stroke()}/>')
        s.append(f'<path d="M 108,430 L 204,438" stroke="#F5F2EA" stroke-width="6"/>')
        s += hand(skin, 200, 446)
    elif kind == "ruler":
        s.append(f'<path d="M 300,500 L 440,320 L 462,336 L 322,516 Z" fill="#E8D7A0" {stroke(5)}/>')
        for i in range(1, 8):
            x = 300 + i * 18
            y = 500 - i * 23
            s.append(f'<path d="M {x},{y} l 8,6" stroke="{INK}" stroke-width="3"/>')
        s += hand(skin, 372, 440)
    elif kind == "pen":
        s.append(f'<path d="M 330,468 L 430,330 L 446,342 L 346,480 Z" fill="#2F5FB3" {stroke(5)}/>')
        s.append(f'<path d="M 430,330 L 446,310 L 446,342 Z" fill="#DADADA" {stroke(5)}/>')
        s += hand(skin, 360, 448)
    return s


# --- A face ---------------------------------------------------------------------------

def face_svg(f, expression=None):
    expression = expression or f.get("expression", "normal")
    skin = SKIN[f["skin"]]
    hair = HAIR[f["hair_color"]]
    parts = []
    parts += hair_back(f["hair"], hair)
    parts += body()
    parts += neck(skin)
    parts += head(skin, f.get("shape", "oval"))
    parts += eyes(expression, f.get("glasses", False))
    parts += nose_mouth(skin, expression)
    parts += hair_front(f["hair"], hair)
    parts += prop(f.get("prop", ""), skin)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" viewBox="0 0 {SIZE} {SIZE}">'
            + f'<g transform="{FRAME}">' + "".join(parts) + "</g></svg>")


def silhouette_svg():
    """A plain head-and-shoulders shape with a question mark cut out. White, so the game
    tints it in each player's colour."""
    bumps = [(170, 196, 28), (176, 152, 30), (206, 116, 32), (242, 98, 32), (280, 98, 32), (316, 116, 32), (338, 152, 30), (342, 196, 28)]
    hair = "M 152,220 " + " ".join(f"A {r},{r} 0 0 1 {x},{y}" for x, y, r in bumps) + " L 360,220 Z"
    shape = (f'<path d="M 34,520 C 40,430 110,392 196,378 L 222,374 L 222,320 C 186,300 160,262 158,214 '
             f'C 158,140 190,96 256,96 C 322,96 354,140 354,214 C 352,262 326,300 290,320 L 290,374 L 316,378 '
             f'C 402,392 472,430 478,520 Z" fill="#FFFFFF"/>')
    # The question mark, drawn (no font): a hook and a dot, in mask black.
    q = ('<path d="M 222,190 C 222,150 290,146 292,186 C 294,216 258,222 258,252 L 258,262" fill="none" '
         'stroke="#000000" stroke-width="26" stroke-linecap="round"/>'
         '<circle cx="258" cy="300" r="16" fill="#000000"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE}" height="{SIZE}" viewBox="0 0 {SIZE} {SIZE}">'
            '<defs><mask id="m"><rect width="512" height="512" fill="#FFFFFF"/>' + q + '</mask></defs>'
            f'<g mask="url(#m)"><g transform="{FRAME}">{shape}<path d="{hair}" fill="#FFFFFF"/></g></g></svg>')


# The style test: two faces (Plan/Art/Faces.md asks the lead to approve these first).
STYLE_TEST = [
    {"id": "style_test_a", "skin": "tan", "hair": "long", "hair_color": "black", "expression": "normal", "prop": "pencil", "shape": "oval"},
    {"id": "style_test_b", "skin": "deep", "hair": "curly", "hair_color": "black", "expression": "happy", "prop": "eraser", "shape": "round"},
]


def render(svg, png_path):
    subprocess.run(["rsvg-convert", "-w", str(SIZE), "-h", str(SIZE), "-o", png_path, "-"], input=svg.encode(), check=True)


def main(preview_dir=None):
    os.makedirs(OUT, exist_ok=True)
    # Only the silhouette is still used in the game. The faces are the cut-paper set from
    # tools/faces/style_options/cut_paper/roster.py; the old style test is preview only.
    for f in STYLE_TEST:
        if preview_dir:
            for e in ("normal", "happy", "upset"):
                render(face_svg(f, e), os.path.join(preview_dir, f"face_{f['id']}_{e}.png"))
    render(silhouette_svg(), os.path.join(OUT, "silhouette.png"))
    print("faces written to", OUT)


if __name__ == "__main__":
    preview = sys.argv[sys.argv.index("--preview") + 1] if "--preview" in sys.argv else None
    main(preview)
