"""Draws the print inside the pen box lid: our logo (tools/logo/make_logo.py) and our own picture
(the app icon's pen knocking another away), in two inks, a little worn.

    uv run --with pillow --with numpy --with fonttools tools/pen_box/make_lid_logo.py

Writes game/room/pen_box/lid_logo.png (RGBA, transparent where the tin shows through).
To use another print, replace that file with one of the same shape (1024 x 704).
"""
import math
import os
import sys
import tempfile

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "game", "room", "pen_box", "lid_logo.png")
sys.path.insert(0, os.path.join(ROOT, "tools", "logo"))
import make_logo  # noqa: E402

W, H = 1024, 704
S = 2                      # drawn at twice the size, then scaled down for smooth edges
NAVY = (29, 42, 72, 255)
CREAM = (241, 230, 204, 255)
HEX_NAVY, HEX_CREAM = "#1D2A48", "#F1E6CC"


def rot(points, angle, cx, cy):
    c, s = math.cos(angle), math.sin(angle)
    return [(cx + x * c - y * s, cy + x * s + y * c) for x, y in points]


def pen(d, cx, cy, angle, length, thick, body, cap, outline):
    """A pen like the app icon's: cap block, body, cone tip, drawn around its middle."""
    half, t = length / 2, thick / 2
    cap_len = length * 0.32
    tip = length * 0.16
    body_pts = [(-half + cap_len, -t), (half - tip, -t), (half - tip, t), (-half + cap_len, t)]
    cap_pts = [(-half, -t * 1.08), (-half + cap_len, -t * 1.08), (-half + cap_len, t * 1.08), (-half, t * 1.08)]
    clip = [(-half + cap_len * 0.25, -t * 1.08 - thick * 0.28), (-half + cap_len * 0.85, -t * 1.08 - thick * 0.28),
            (-half + cap_len * 0.85, -t * 1.08), (-half + cap_len * 0.25, -t * 1.08)]
    tip_pts = [(half - tip, -t * 0.8), (half, 0), (half - tip, t * 0.8)]
    w = int(thick * 0.16)
    for pts, fill in ((clip, outline), (body_pts, body), (cap_pts, cap), (tip_pts, CREAM)):
        d.polygon(rot(pts, angle, cx, cy), fill=fill, outline=outline, width=w)


def star(d, cx, cy, r, fill):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    d.polygon(pts, fill=fill)


def main():
    img = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # The logo in the print's two inks.
    text, (lw, lh) = make_logo.svg(first=HEX_NAVY, second=HEX_NAVY, body=HEX_CREAM, cap=HEX_NAVY,
                                   tip=HEX_CREAM, line=HEX_NAVY, spark=HEX_CREAM)
    with tempfile.TemporaryDirectory() as tmp:
        path = os.path.join(tmp, "words.png")
        make_logo.render(text, path, int(W * S * 0.92))
        words = Image.open(path).convert("RGBA")
    img.alpha_composite(words, ((W * S - words.width) // 2, 105 * S))

    # The picture: our pen (cream, navy cap) slides along the desk edge with speed lines
    # behind it and knocks a navy pen off the end, with a star where they meet.
    edge_y = 600 * S
    d.line([(110 * S, edge_y), (640 * S, edge_y)], fill=NAVY, width=16 * S)
    d.line([(640 * S, edge_y - 8 * S), (640 * S, edge_y + 70 * S)], fill=NAVY, width=16 * S)
    for x0, y0, ln in ((120, 470, 120), (95, 515, 150), (130, 560, 110)):
        d.line([(x0 * S, y0 * S), ((x0 + ln) * S, y0 * S)], fill=NAVY, width=16 * S)
    pen(d, 440 * S, 548 * S, -0.04, 330 * S, 56 * S, CREAM, NAVY, NAVY)
    star(d, 640 * S, 520 * S, 62 * S, CREAM)
    star(d, 640 * S, 520 * S, 38 * S, NAVY)
    pen(d, 790 * S, 560 * S, 0.75, 300 * S, 54 * S, NAVY, CREAM, NAVY)

    img = img.resize((W, H), Image.LANCZOS)

    # Wear: the print has rubbed off in small specks and a few scrapes.
    rng = np.random.default_rng(1228)
    a = np.array(img).astype(np.float32)
    speck = rng.random((H, W))
    blur = np.array(Image.fromarray((rng.random((H // 8, W // 8)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)) / 255.0
    keep = np.where((speck > 0.975) & (blur > 0.55), 0.35, 1.0)
    keep *= np.clip(1.35 - blur * 0.5, 0.85, 1.0)
    for _ in range(8):
        x, y = rng.integers(0, W), rng.integers(0, H)
        ang = rng.uniform(-0.4, 0.4)
        ln = rng.integers(60, 220)
        scratch = Image.new("L", (W, H), 0)
        ImageDraw.Draw(scratch).line([(x, y), (x + ln * math.cos(ang), y + ln * math.sin(ang))], fill=255, width=2)
        keep *= 1.0 - np.array(scratch.filter(ImageFilter.GaussianBlur(0.6))) / 255.0 * 0.8
    a[:, :, 3] *= keep
    Image.fromarray(a.clip(0, 255).astype(np.uint8)).save(OUT)
    print("wrote", OUT)


main()
