# Builds the play desks and their textures from nothing:
#   game/room/desk/desk.glb, desk_wide.glb       models (placeholder materials)
#   game/room/desk/wood_*.png                     wood colour, roughness and normal (2048)
#   game/room/desk/marks_<size>_<n>.png           carved marks, ink and scratches (RGBA)
#   blender/desk.blend                            the Blender file
#
#   blender -b --python blender/build_desk.py
#
# Units: 1 unit = 10 cm, positions in Godot axes (x right, y up, z toward the player).
# The desk top is at y = 0 and its edge is exactly at the physics edge (half the size).
# All marks and names are our own.

import math
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "room", "desk")
BLEND_PATH = os.path.join(ROOT, "blender", "desk.blend")

SIZES = {"standard": (5.5, 8.0), "wide": (8.5, 8.0)}   # must match PenPhysics.DESK_SIZE(_WIDE)
TOP_THICK = 0.3
FLOOR_Y = -7.5
BEVEL = 0.035
WOOD_SIZE = 2048
WOOD_SPAN = 8.0          # world units one wood texture covers (along the desk length)
MARKS_PX = 200           # marks texture pixels per world unit
SEED = 1226

os.makedirs(OUT, exist_ok=True)


def g2b(x, y, z):
    return Vector((x, -z, y))


# ------------------------------------------------------------------- noise

def smooth_noise(w, h, cx, cy, rng):
    g = rng.random((cy, cx))
    def interp(n, cells):
        x = np.linspace(0, cells, n, endpoint=False)
        i0 = np.floor(x).astype(int) % cells
        t = x - np.floor(x)
        return i0, (i0 + 1) % cells, (1 - np.cos(t * math.pi)) * 0.5
    yi0, yi1, ty = interp(h, cy)
    xi0, xi1, tx = interp(w, cx)
    rows = g[yi0] * (1 - ty)[:, None] + g[yi1] * ty[:, None]
    return rows[:, xi0] * (1 - tx)[None, :] + rows[:, xi1] * tx[None, :]


def fractal(w, h, cx, cy, octaves, rng):
    acc, amp, tot = np.zeros((h, w)), 1.0, 0.0
    for _ in range(octaves):
        acc += smooth_noise(w, h, cx, cy, rng) * amp
        tot += amp
        amp *= 0.5
        cx, cy = cx * 2, cy * 2
    return acc / tot


def hexc(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def save(name, arr):
    """arr: (h, w, 3 or 4) floats, row 0 = top of the image."""
    h, w, c = arr.shape
    img = bpy.data.images.new(name, w, h, alpha=(c == 4), is_data=name.endswith(("rough", "normal")))
    px = np.ones((h, w, 4), dtype=np.float32)
    px[:, :, :c] = np.clip(arr[::-1], 0, 1)
    img.pixels.foreach_set(px.ravel())
    img.filepath_raw = os.path.join(OUT, name + ".png")
    img.file_format = "PNG"
    img.save()
    return img


# ------------------------------------------------------------------- wood

def make_wood():
    """Tileable wood. Texture x runs along the grain (the desk's length)."""
    rng = np.random.default_rng(SEED)
    n = WOOD_SIZE
    yy, xx = np.mgrid[0:n, 0:n] / n
    warp = fractal(n, n, 2, 5, 4, rng)
    rings = np.sin((yy * 9 + warp * 3.5) * 2 * math.pi) * 0.5 + 0.5
    rings = rings ** 4
    fibre = fractal(n, n, 6, 160, 3, rng)          # long thin streaks along x
    blotch = fractal(n, n, 4, 4, 4, rng)
    wear = np.clip((fractal(n, n, 3, 3, 3, rng) - 0.52) * 3.0, 0, 1)
    base, dark, light = hexc("#a67a4c"), hexc("#704e2d"), hexc("#cda46f")
    t = np.clip(0.25 * rings + 0.5 * fibre + 0.35 * (blotch - 0.5), 0, 1)
    col = base * (1 - t[..., None] * 0.55) + dark * (t[..., None] * 0.55)
    col = col * (1 - 0.35 * wear[..., None]) + light * (0.35 * wear[..., None])
    # Fine light scratches from years of use.
    scratch = np.zeros((n, n))
    for _ in range(260):
        x0, y0 = rng.random() * n, rng.random() * n
        ang = rng.normal(0, 0.5) + (math.pi / 2 if rng.random() < 0.3 else 0)
        ln = rng.uniform(30, 260)
        _stroke(scratch, (x0, y0), (x0 + math.cos(ang) * ln, y0 + math.sin(ang) * ln), rng.uniform(0.6, 1.3), wrap=True)
    col = col * (1 - 0.28 * scratch[..., None]) + light * (0.28 * scratch[..., None])
    save("wood_albedo", col)
    rough = np.clip(0.62 + 0.12 * t - 0.15 * wear - 0.05 * scratch, 0, 1)
    save("wood_rough", np.repeat(rough[..., None], 3, 2))
    height = 0.6 * rings + 0.5 * fibre - 0.4 * scratch
    save("wood_normal", normal_from_height(height, 3.0, wrap=True))


def normal_from_height(h, strength, wrap=False):
    if wrap:
        dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
        dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    else:
        dy, dx = np.gradient(h)
    nx, ny = -dx * strength, dy * strength          # OpenGL style (green up), as Godot expects
    nz = np.ones_like(h)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    return np.stack([nx / ln, ny / ln, nz / ln], -1) * 0.5 + 0.5


def _stroke(field, p0, p1, half_w, wrap=False, value=1.0):
    """Max-blend a soft line into field (pixel coordinates)."""
    h, w = field.shape
    x0, y0 = p0
    x1, y1 = p1
    pad = half_w + 2
    xa, xb = int(math.floor(min(x0, x1) - pad)), int(math.ceil(max(x0, x1) + pad))
    ya, yb = int(math.floor(min(y0, y1) - pad)), int(math.ceil(max(y0, y1) + pad))
    ys, xs = np.mgrid[ya:yb, xa:xb]
    dx, dy = x1 - x0, y1 - y0
    l2 = dx * dx + dy * dy or 1e-6
    t = np.clip(((xs - x0) * dx + (ys - y0) * dy) / l2, 0, 1)
    d = np.hypot(xs - (x0 + t * dx), ys - (y0 + t * dy))
    v = np.clip(1.0 - d / half_w, 0, 1) * value
    if wrap:
        np.maximum.at(field, (ys % h, xs % w), v)
    else:
        ok = (ys >= 0) & (ys < h) & (xs >= 0) & (xs < w)
        np.maximum.at(field, (ys[ok], xs[ok]), v[ok])


# ------------------------------------------------------------------- marks

# A small carving alphabet: strokes in a 0.6 x 1 box, y down.
LETTERS = {
    "A": [[(0, 1), (0.3, 0), (0.6, 1)], [(0.12, 0.6), (0.48, 0.6)]],
    "B": [[(0, 0), (0, 1), (0.45, 1), (0.6, 0.86), (0.6, 0.64), (0.45, 0.5), (0, 0.5)],
          [(0, 0), (0.4, 0), (0.55, 0.12), (0.55, 0.38), (0.4, 0.5)]],
    "D": [[(0, 0), (0, 1), (0.4, 1), (0.6, 0.75), (0.6, 0.25), (0.4, 0), (0, 0)]],
    "E": [[(0.6, 0), (0, 0), (0, 1), (0.6, 1)], [(0, 0.5), (0.45, 0.5)]],
    "I": [[(0.3, 0), (0.3, 1)]],
    "K": [[(0, 0), (0, 1)], [(0.6, 0), (0, 0.58)], [(0.2, 0.42), (0.6, 1)]],
    "M": [[(0, 1), (0, 0), (0.3, 0.55), (0.6, 0), (0.6, 1)]],
    "N": [[(0, 1), (0, 0), (0.6, 1), (0.6, 0)]],
    "P": [[(0, 1), (0, 0), (0.5, 0), (0.6, 0.12), (0.6, 0.38), (0.5, 0.5), (0, 0.5)]],
    "R": [[(0, 1), (0, 0), (0.45, 0), (0.6, 0.12), (0.6, 0.36), (0.45, 0.48), (0, 0.48)], [(0.22, 0.48), (0.6, 1)]],
    "S": [[(0.6, 0.1), (0.48, 0), (0.12, 0), (0, 0.12), (0, 0.38), (0.12, 0.5), (0.48, 0.5), (0.6, 0.62),
           (0.6, 0.88), (0.48, 1), (0.12, 1), (0, 0.9)]],
    "T": [[(0, 0), (0.6, 0)], [(0.3, 0), (0.3, 1)]],
    "U": [[(0, 0), (0, 0.8), (0.12, 1), (0.48, 1), (0.6, 0.8), (0.6, 0)]],
    "V": [[(0, 0), (0.3, 1), (0.6, 0)]],
    "Y": [[(0, 0), (0.3, 0.5), (0.6, 0)], [(0.3, 0.5), (0.3, 1)]],
    "+": [[(0.3, 0.2), (0.3, 0.8)], [(0, 0.5), (0.6, 0.5)]],
    "<": [[(0.55, 0.1), (0.05, 0.5), (0.55, 0.9)]],
    "3": [[(0, 0.08), (0.12, 0), (0.48, 0), (0.6, 0.12), (0.6, 0.36), (0.45, 0.5), (0.2, 0.5)],
          [(0.45, 0.5), (0.6, 0.64), (0.6, 0.88), (0.48, 1), (0.12, 1), (0, 0.92)]],
}


class Marks:
    """Draws marks for one desk top in world units (x across, z from far end -size/2 to near +size/2)."""

    def __init__(self, size, seed):
        self.w, self.d = size
        self.W, self.H = int(self.w * MARKS_PX), int(self.d * MARKS_PX)
        self.rng = np.random.default_rng(seed)
        self.carve = np.zeros((self.H, self.W))
        self.rim = np.zeros((self.H, self.W))
        self.scratch = np.zeros((self.H, self.W))
        self.ink = np.zeros((self.H, self.W))
        self.stain = np.zeros((self.H, self.W))

    def px(self, x, z):
        return ((x + self.w / 2) * MARKS_PX, (z + self.d / 2) * MARKS_PX)

    def groove(self, a, b, width=0.035):
        hw = width * MARKS_PX / 2
        _stroke(self.carve, self.px(*a), self.px(*b), hw)
        _stroke(self.rim, self.px(*a), self.px(*b), hw * 1.9, value=0.8)

    def polyline(self, pts, width=0.035):
        for a, b in zip(pts, pts[1:]):
            self.groove(a, b, width)

    def text(self, s, at, height, angle_deg=0.0, width=0.035):
        """Carved capitals, a little shaky. at = top-left in world units."""
        ang = math.radians(angle_deg)
        ca, sa = math.cos(ang), math.sin(ang)
        cursor = 0.0
        for ch in s:
            if ch == " ":
                cursor += 0.5
                continue
            for stroke in LETTERS[ch]:
                pts = []
                for (u, v) in stroke:
                    u = (u + cursor) * height + self.rng.normal(0, 0.012)
                    v = v * height + self.rng.normal(0, 0.012)
                    pts.append((at[0] + u * ca - v * sa, at[1] + u * sa + v * ca))
                self.polyline(pts, width)
            cursor += 0.85

    def noughts_and_crosses(self, centre, size, moves):
        cx, cz = centre
        s = size / 3
        for i in (1, 2):
            self.groove((cx - size / 2 + i * s, cz - size / 2), (cx - size / 2 + i * s, cz + size / 2), 0.03)
            self.groove((cx - size / 2, cz - size / 2 + i * s), (cx + size / 2, cz - size / 2 + i * s), 0.03)
        for (col, row, kind) in moves:
            x = cx - size / 2 + (col + 0.5) * s
            z = cz - size / 2 + (row + 0.5) * s
            r = s * 0.3
            if kind == "x":
                self.groove((x - r, z - r), (x + r, z + r), 0.025)
                self.groove((x - r, z + r), (x + r, z - r), 0.025)
            else:
                pts = [(x + r * math.cos(t), z + r * math.sin(t)) for t in np.linspace(0, 2 * math.pi, 14)]
                self.polyline(pts, 0.025)

    def cup_ring(self, centre, radius):
        cx, cy = self.px(*centre)
        r = radius * MARKS_PX
        ys, xs = np.mgrid[0:self.H, 0:self.W]
        d = np.hypot(xs - cx, ys - cy)
        ring = np.exp(-((d - r) / (0.03 * MARKS_PX)) ** 2)
        inside = np.clip(1 - d / r, 0, 1) * 0.15
        wobble = 0.6 + 0.4 * fractal(self.W, self.H, 8, 8, 2, self.rng)
        self.stain = np.maximum(self.stain, (ring * 0.8 + inside) * wobble)

    def ink_blot(self, centre, radius):
        cx, cy = self.px(*centre)
        r = radius * MARKS_PX
        ys, xs = np.mgrid[0:self.H, 0:self.W]
        d = np.hypot(xs - cx, ys - cy) / r
        n = fractal(self.W, self.H, 24, 24, 3, self.rng)
        blob = np.clip((1.0 - d + (n - 0.5) * 0.9) * 6, 0, 1)
        self.ink = np.maximum(self.ink, blob)
        for _ in range(9):
            a, k = self.rng.uniform(0, 2 * math.pi), self.rng.uniform(1.3, 2.4)
            sx, sy = cx + math.cos(a) * r * k, cy + math.sin(a) * r * k
            dd = np.hypot(xs - sx, ys - sy)
            self.ink = np.maximum(self.ink, np.clip((r * self.rng.uniform(0.08, 0.2) - dd) * 0.8, 0, 1))

    def scratches(self, count):
        for _ in range(count):
            x0 = self.rng.uniform(-self.w / 2, self.w / 2)
            z0 = self.rng.uniform(-self.d / 2, self.d / 2)
            ang = self.rng.uniform(0, math.pi)
            ln = self.rng.uniform(0.3, 1.6)
            a = self.px(x0, z0)
            b = self.px(x0 + math.cos(ang) * ln, z0 + math.sin(ang) * ln)
            _stroke(self.scratch, a, b, self.rng.uniform(0.7, 1.4), value=self.rng.uniform(0.5, 1.0))

    def image(self):
        """RGBA: dark grooves with light chipped rims, scratches, ink and the cup stain.
        Alpha is how much of the mark covers the wood. Edges stay clear."""
        groove_col, rim_col = hexc("#4f2a10"), hexc("#e3b47c")
        scratch_col, ink_col, stain_col = hexc("#e8c193"), hexc("#1b1f3a"), hexc("#5c3417")
        rgb = np.zeros((self.H, self.W, 3))
        a = np.zeros((self.H, self.W))
        def over(col, alpha):
            nonlocal rgb, a
            rgb = rgb * (1 - alpha[..., None]) + col * alpha[..., None]
            a = a + alpha * (1 - a)
        over(stain_col, np.clip(self.stain, 0, 1) * 0.35)
        over(scratch_col, self.scratch * 0.45)
        rim_only = np.clip(self.rim - self.carve * 1.5, 0, 1)
        over(rim_col, rim_only * 0.45)
        over(groove_col, np.clip(self.carve, 0, 1) ** 0.6 * 0.85)
        over(ink_col, np.clip(self.ink, 0, 1) * 0.9)
        # rgb is premultiplied by alpha after "over"; un-premultiply for a straight-alpha PNG.
        safe = np.maximum(a, 1e-4)[..., None]
        out = np.concatenate([np.clip(rgb / safe, 0, 1), a[..., None]], -1)
        out[:2, :, 3] = out[-2:, :, 3] = 0
        out[:, :2, 3] = out[:, -2:, 3] = 0
        return out


def make_marks():
    m = Marks(SIZES["standard"], SEED + 1)
    m.noughts_and_crosses((-1.55, -2.7), 0.6, [(0, 0, "x"), (1, 1, "o"), (2, 2, "x"), (2, 0, "o"), (0, 2, "x")])
    m.cup_ring((0.75, -2.35), 0.32)
    m.text("RK", (1.9, -1.1), 0.32, 90)
    m.text("S+M", (-2.05, 1.0), 0.26, -82)
    m.ink_blot((1.35, 1.75), 0.09)
    m.text("ARUN", (1.0, 2.6), 0.24, 68)
    m.text("<3", (-0.6, -0.4), 0.18, 10, 0.03)
    m.scratches(70)
    save("marks_standard_1", m.image())

    m = Marks(SIZES["standard"], SEED + 2)
    m.noughts_and_crosses((1.4, 2.6), 0.55, [(1, 1, "x"), (0, 0, "o"), (2, 0, "x"), (0, 2, "o")])
    m.cup_ring((-1.2, 1.3), 0.3)
    m.cup_ring((-1.05, 1.45), 0.3)
    m.text("PV", (-2.1, -2.9), 0.3, 0)
    m.text("BEST DESK", (1.95, -2.6), 0.2, 90, 0.03)
    m.ink_blot((0.4, -1.6), 0.07)
    m.text("TEN", (-1.0, 3.1), 0.2, -8, 0.03)
    m.scratches(90)
    save("marks_standard_2", m.image())

    m = Marks(SIZES["wide"], SEED + 3)
    m.noughts_and_crosses((-3.1, -2.6), 0.6, [(0, 0, "x"), (1, 1, "x"), (2, 2, "x"), (2, 0, "o"), (1, 0, "o")])
    m.cup_ring((2.6, -2.0), 0.34)
    m.text("DIVYA", (3.5, -1.4), 0.26, 90)
    m.text("K+S", (-3.6, 1.2), 0.26, -80)
    m.ink_blot((1.1, 2.1), 0.09)
    m.text("MAT 3", (-1.0, 3.0), 0.2, 4, 0.03)
    m.scratches(110)
    save("marks_wide_1", m.image())


# ------------------------------------------------------------------- model

def material(name, colour):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*hexc(colour) ** 2.2, 1.0)
    return m


def box(coll, name, centre, size, mat, bevel=0.0, segments=3):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    bmesh.ops.scale(bm, vec=Vector((sx, sz, sy)), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=segments, affect="EDGES", profile=0.5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    ob.location = g2b(*centre)
    coll.objects.link(ob)
    me.materials.append(mat)
    for p in me.polygons:
        p.use_smooth = bevel > 0
    return ob


def rod(coll, name, a, b, half, mat):
    """Square tube from a to b (Godot points)."""
    pa, pb = g2b(*a), g2b(*b)
    d = pb - pa
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(pa + pb) / 2)
    ob = bpy.context.active_object
    ob.scale = (half * 2, half * 2, d.length)
    ob.rotation_mode = "QUATERNION"
    ob.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    ob.name = name
    for c in ob.users_collection:
        c.objects.unlink(ob)
    coll.objects.link(ob)
    ob.data.materials.append(mat)
    return ob


def top_uvs(ob, w, d):
    """UVMap: wood, grain along the length (z); one texture per WOOD_SPAN units.
    UV2: the top face mapped 0..1 over the whole top for the marks; other faces
    point at a clear corner of the marks image."""
    me = ob.data
    uv1 = me.uv_layers.new(name="UVMap").data
    uv2 = me.uv_layers.new(name="UV2").data
    off = ob.location
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        top = ax == 2 and n[2] > 0.5
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co + off
            gx, gy, gz = v.x, v.z, -v.y
            if ax == 2:
                a, b = gz, gx
            elif ax == 0:
                a, b = gz, gy
            else:
                a, b = gy, gx
            uv1[li].uv = (a / WOOD_SPAN, b / WOOD_SPAN)
            if top:
                # Image row 0 (v = 1) is the far end (z = -d/2); column 0 is the left edge.
                uv2[li].uv = ((gx + w / 2) / w, 1.0 - (gz + d / 2) / d)
            else:
                uv2[li].uv = (0.0005, 0.0005)


def build_desk(name, size, mats):
    w, d = size
    wood, apron_mat, metal, _edge = mats
    coll = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(coll)
    top = box(coll, name + "_top", (0, -TOP_THICK / 2, 0), (w, TOP_THICK, d), wood, BEVEL)
    top_uvs(top, w, d)
    # Sides and the rounded edge get a second, darker material (the thick front edge).
    top.data.materials.append(mats[3])
    for p in top.data.polygons:
        p.material_index = 0 if p.normal.z > 0.97 else 1
    parts = []
    # Apron under the top, set in from the edges.
    inset = 0.35
    ah = 0.55
    ay = -TOP_THICK - ah / 2
    parts.append(box(coll, "apron_front", (0, ay, d / 2 - inset), (w - 2 * inset, ah, 0.12), apron_mat, 0.02, 1))
    parts.append(box(coll, "apron_back", (0, ay, -d / 2 + inset), (w - 2 * inset, ah, 0.12), apron_mat, 0.02, 1))
    parts.append(box(coll, "apron_left", (-w / 2 + inset, ay, 0), (0.12, ah, d - 2 * inset), apron_mat, 0.02, 1))
    parts.append(box(coll, "apron_right", (w / 2 - inset, ay, 0), (0.12, ah, d - 2 * inset), apron_mat, 0.02, 1))
    # Black square-tube legs, splayed a little, with side and foot bars.
    t = 0.09
    lx, lz = w / 2 - inset - 0.05, d / 2 - inset - 0.05
    for sx in (-1, 1):
        for sz in (-1, 1):
            parts.append(rod(coll, "leg", (sx * lx, -TOP_THICK, sz * lz),
                             (sx * (lx + 0.25), FLOOR_Y, sz * (lz + 0.2)), t, metal))
        parts.append(rod(coll, "side_bar", (sx * (lx + 0.2), FLOOR_Y + 1.2, -(lz + 0.16)),
                         (sx * (lx + 0.2), FLOOR_Y + 1.2, lz + 0.16), t * 0.8, metal))
    parts.append(rod(coll, "foot_bar", (-(lx + 0.2), FLOOR_Y + 1.2, 0), (lx + 0.2, FLOOR_Y + 1.2, 0), t * 0.8, metal))
    for p in parts:
        world_uv_simple(p)
    # Join the frame into one object so the desk is two draws: top and frame.
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    frame = bpy.context.view_layer.objects.active
    frame.name = name + "_frame"
    return coll, top, frame


def world_uv_simple(ob):
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    if "UV2" not in me.uv_layers:
        me.uv_layers.new(name="UV2")
    uv = me.uv_layers["UVMap"].data
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co + ob.location
            a, b = [(v.y, v.z), (v.x, v.z), (v.x, v.y)][ax]
            uv[li].uv = (a / 4.0, b / 4.0)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    make_wood()
    make_marks()
    wood = material("desk_wood", "#b8743c")
    apron = material("desk_apron", "#6b3a1a")
    edge = material("desk_edge", "#5a3018")
    metal = material("desk_metal", "#141414")
    built = {}
    for name, size in SIZES.items():
        built[name] = build_desk("desk" if name == "standard" else "desk_wide", size, (wood, apron, metal, edge))
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH)
    for name, (coll, top, frame) in built.items():
        bpy.ops.object.select_all(action="DESELECT")
        top.select_set(True)
        frame.select_set(True)
        path = os.path.join(OUT, ("desk" if name == "standard" else "desk_wide") + ".glb")
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True,
                                  export_apply=True, export_texcoords=True, export_normals=True,
                                  export_materials="EXPORT", export_cameras=False, export_lights=False)
        tris = sum(len(p.vertices) - 2 for o in (top, frame) for p in o.data.polygons)
        print("EXPORTED", path, "triangles", tris)


main()
