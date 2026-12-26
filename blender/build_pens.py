# Builds the seven pens from nothing:
#   game/art/pens/<id>.glb          one model per pen (one mesh, several materials)
#   game/art/pens/<id>_print.png    our own printed pattern for the barrel
#   game/art/pens/<id>_icon.png     a picture of the pen for menus (transparent background)
#   blender/pens.blend              the Blender file
#
#   blender -b --python blender/build_pens.py
#
# Units: 1 unit = 10 cm. Godot axes: the pen lies along x, 1.5 long, centred on 0.
# +x is the cap end (the writing tip is under the cap), -x the back end. y is up.
# The material whose name starts with "band_" is the player's ring; Godot recolours it.
# No real brand names, logos, lettering or copied patterns: every mark is our own shape.

import math
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "art", "pens")
BLEND_PATH = os.path.join(ROOT, "blender", "pens.blend")
L = 1.5
H = L / 2


def g2b(x, y, z):
    return Vector((x, -z, y))


def hex_lin(h, a=1.0):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)]
    return (*[v ** 2.2 for v in c], a)


# ---------------------------------------------------------------- materials

def material(name, colour="#ffffff", rough=0.4, metal=0.0, alpha=1.0, image=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hex_lin(colour)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if image is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = image
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
        for attr, val in (("surface_render_method", "BLENDED"), ("blend_method", "BLEND")):
            if hasattr(m, attr):
                try:
                    setattr(m, attr, val)
                except TypeError:
                    pass
    m.diffuse_color = hex_lin(colour, alpha)
    return m


def print_image(pid, base, ink, pattern):
    """Our own printed marks, drawn as simple shapes. u = round the pen, v = along it
    (v 0 = back end, 1 = cap end). 64 x 512."""
    w, h = 64, 512
    img = np.ones((h, w, 4), dtype=np.float32)
    img[:, :, :3] = np.array(hex_lin(base)[:3])
    ink_c = np.array(hex_lin(ink)[:3])
    vv, uu = np.mgrid[0:h, 0:w]
    v = vv / h
    u = uu / w
    mask = np.zeros((h, w), dtype=bool)
    if pattern == "rings":            # two thin rings and a row of small diamonds
        mask |= (np.abs(v - 0.12) < 0.006) | (np.abs(v - 0.15) < 0.006)
        cell = (v - 0.30) * 40
        du = np.abs(((u * 4) % 1) - 0.5) * 2
        dv = np.abs((cell % 1) - 0.5) * 2
        mask |= (v > 0.30) & (v < 0.42) & (du * 0.6 + dv < 0.5) & (np.abs(u - 0.5) < 0.2)
    elif pattern == "dashes":          # a dashed line along the top
        mask |= (np.abs(u - 0.5) < 0.04) & (((v * 30) % 1) < 0.55) & (v > 0.1) & (v < 0.55)
    elif pattern == "zigzag":          # a zigzag band
        z = np.abs(((v * 24) % 1) - 0.5) * 2
        mask |= (np.abs(u - (0.35 + 0.3 * z)) < 0.05) & (v > 0.15) & (v < 0.45)
    elif pattern == "dots":            # a field of dots
        du = ((u * 8) % 1) - 0.5
        dv = ((v * 64) % 1) - 0.5
        mask |= (du * du + dv * dv < 0.08) & (v > 0.08) & (v < 0.5)
    elif pattern == "lines":           # fine lengthwise lines (brushed steel feel)
        mask |= (((u * 32) % 1) < 0.12)
    elif pattern == "crown":           # bright stars and stripes for the prize pen
        du = ((u * 3) % 1) - 0.5
        dv = ((v * 18) % 1) - 0.5
        ang = np.arctan2(dv, du)
        rad = np.sqrt(du * du + dv * dv)
        star = rad < 0.22 + 0.12 * np.cos(5 * ang)
        stripe = (np.abs(((v * 18) % 1) - 0.5) > 0.44)
        mask |= (star | stripe) & (v > 0.05) & (v < 0.72)
    img[mask, :3] = ink_c
    image = bpy.data.images.new(pid + "_print", w, h, alpha=False)
    image.pixels.foreach_set(img.ravel())   # row 0 is v = 0, the back end (Blender images start at the bottom)
    image.filepath_raw = os.path.join(OUT, pid + "_print.png")
    image.file_format = "PNG"
    image.save()
    return image


# ---------------------------------------------------------------- geometry

COLL = None


def _link(ob):
    COLL.objects.link(ob)
    return ob


def lathe(name, profile, mat, segs=16, cap_back=True, cap_front=True, cross=None):
    """A part turned round the x axis. profile: [(x, r), ...] from back to front.
    cross: optional list of (y, z) points for a non-round section (scaled by r)."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    if cross is None:
        cross = [(math.cos(2 * math.pi * i / segs), math.sin(2 * math.pi * i / segs)) for i in range(segs)]
    n = len(cross)
    rings = []
    for x, r in profile:
        rings.append([bm.verts.new(g2b(x, cy * r, cz * r)) for cy, cz in cross])
    for i in range(len(rings) - 1):
        for j in range(n):
            a, b = rings[i][j], rings[i][(j + 1) % n]
            c, d = rings[i + 1][(j + 1) % n], rings[i + 1][j]
            f = bm.faces.new((a, b, c, d))
            for loop, (uu, xx) in zip(f.loops, ((j, profile[i][0]), (j + 1, profile[i][0]),
                                                 (j + 1, profile[i + 1][0]), (j, profile[i + 1][0]))):
                loop[uv].uv = (uu / n, (xx + H) / L)
    if cap_back and profile[0][1] > 0:
        f = bm.faces.new(list(reversed(rings[0])))
        for loop in f.loops:
            loop[uv].uv = (0.5, (profile[0][0] + H) / L)
    if cap_front and profile[-1][1] > 0:
        f = bm.faces.new(rings[-1])
        for loop in f.loops:
            loop[uv].uv = (0.5, (profile[-1][0] + H) / L)
    bm.normal_update()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = True
    me.materials.append(mat)
    return _link(bpy.data.objects.new(name, me))


def box(name, centre, size, mat):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    bmesh.ops.scale(bm, vec=Vector((sx, sz, sy)), verts=bm.verts)
    bmesh.ops.translate(bm, vec=g2b(*centre), verts=bm.verts)
    uv = bm.loops.layers.uv.new("UVMap")
    for f in bm.faces:
        for loop in f.loops:
            loop[uv].uv = (0.5, 0.5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    me.materials.append(mat)
    return _link(bpy.data.objects.new(name, me))


def rounded(r0, r1, x0, x1, steps=4):
    """Profile points for a dome from radius r0 at x0 closing to r1 at x1."""
    pts = []
    for i in range(1, steps + 1):
        t = i / steps
        a = t * math.pi / 2
        pts.append((x0 + (x1 - x0) * math.sin(a), r1 + (r0 - r1) * math.cos(a)))
    return pts


def clip(pid, x0, x1, top, mat, width=0.022):
    """A pocket clip along the top of the cap: a thin strip with a small tail."""
    parts = [box(pid + "_clip", ((x0 + x1) / 2, top + 0.012, 0), (x1 - x0, 0.012, width), mat),
             box(pid + "_clip_tail", (x0 + 0.012, top + 0.004, 0), (0.024, 0.02, width * 1.1), mat),
             box(pid + "_clip_root", (x1 - 0.02, top + 0.004, 0), (0.04, 0.016, width), mat)]
    return parts


def rounded_triangle(rc=0.15, segs_per_corner=4):
    """Section of the triangle pen: equilateral, flat side down, a corner on top. Unit
    circumradius. The flat sides sit exactly where the collision prism's do (0.5 from the
    centre); only the corners are rounded, with radius rc."""
    pts = []
    for k in range(3):
        ang = math.pi / 2 + k * 2 * math.pi / 3
        cx, cy = (1 - 2 * rc) * math.cos(ang), (1 - 2 * rc) * math.sin(ang)
        for s in range(segs_per_corner + 1):
            a = ang - math.pi / 3 + (2 * math.pi / 3) * s / segs_per_corner
            pts.append((cy + rc * math.sin(a), cx + rc * math.cos(a)))
    # (y, z) pairs: y up, z across
    return [(y, z) for (y, z) in pts]


# ---------------------------------------------------------------- the pens

def first_bench():
    pid = "first_bench"
    img = print_image(pid, "#f3f1ea", "#1f4fb5", "rings")
    body = material(pid + "_barrel", image=img, rough=0.35)
    blue = material(pid + "_blue", "#1f4fb5", rough=0.3)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    r = 0.05
    parts = [lathe(pid + "_plug", [(-H, 0.0)] + [(-H + 0.004, 0.03), (-H + 0.03, 0.04), (-H + 0.05, 0.045)], blue),
             lathe(pid + "_barrel", [(-H + 0.05, 0.047), (0.27, r)], body),
             lathe(pid + "_band", [(-0.34, r + 0.003), (-0.26, r + 0.003)], band),
             lathe(pid + "_tip_cone", [(0.27, r), (0.3, 0.046)], body),
             lathe(pid + "_cap", [(0.24, r + 0.006), (0.66, r + 0.006)] + rounded(r + 0.006, 0.0, 0.66, H), blue)]
    parts += clip(pid, 0.36, 0.70, r + 0.006, blue)
    return pid, parts


def needle():
    pid = "needle"
    img = print_image(pid, "#2348a8", "#c9d2e6", "dashes")
    body = material(pid + "_barrel", image=img, rough=0.25, metal=0.2)
    steel = material(pid + "_steel", "#c8ccd2", rough=0.25, metal=0.9)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    r = 0.035
    parts = [lathe(pid + "_end", [(-H, 0.0), (-H + 0.004, 0.024), (-H + 0.03, r)], steel, 12),
             lathe(pid + "_barrel", [(-H + 0.03, r), (0.32, r)], body, 12),
             lathe(pid + "_band", [(-0.30, r + 0.003), (-0.23, r + 0.003)], band, 12),
             lathe(pid + "_cap", [(0.3, r + 0.004), (0.7, r + 0.004)] + rounded(r + 0.004, 0.0, 0.7, H, 3), steel, 12)]
    parts += clip(pid, 0.42, 0.71, r + 0.004, steel, 0.016)
    return pid, parts


def clear_with_refill(pid, r, x0, x1, ink="#1d3fae"):
    clear = material(pid + "_clear", "#e6eef2", rough=0.08, alpha=0.32)
    refill = material(pid + "_refill", ink, rough=0.3)
    return [lathe(pid + "_barrel", [(x0, r * 0.95), (x1, r)], clear, 16),
            lathe(pid + "_refill", [(x0 + 0.02, 0.016), (x1 + 0.05, 0.016)], refill, 8)]


def rubber_dada():
    pid = "rubber_dada"
    r = 0.047          # the grip and cap stand out to 0.056, the collision radius (0.055)
    grey = material(pid + "_rubber", "#3a3d44", rough=0.85)
    cap = material(pid + "_cap", "#2b2e35", rough=0.4)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    parts = [lathe(pid + "_plug", [(-H, 0.0), (-H + 0.004, 0.032), (-H + 0.04, 0.05)], grey)]
    parts += clear_with_refill(pid, r, -H + 0.04, 0.02)
    ribs = []
    x = 0.02
    while x < 0.3:
        ribs += [(x, r + 0.004), (x + 0.012, r + 0.009), (x + 0.024, r + 0.004)]
        x += 0.028
    parts += [lathe(pid + "_grip", ribs, grey, 16),
              lathe(pid + "_band", [(-0.36, r + 0.003), (-0.28, r + 0.003)], band),
              lathe(pid + "_cap", [(0.3, r + 0.01), (0.68, r + 0.008)] + rounded(r + 0.008, 0.0, 0.68, H), cap)]
    parts += clip(pid, 0.40, 0.70, r + 0.008, cap)
    return pid, parts


def top_heavy():
    pid = "top_heavy"
    r, cr, cl = 0.05, 0.08, 0.35
    cap = material(pid + "_cap", "#c8462e", rough=0.3)
    dark = material(pid + "_dark", "#222428", rough=0.4)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    parts = [lathe(pid + "_plug", [(-H, 0.0), (-H + 0.004, 0.03), (-H + 0.04, 0.046)], dark)]
    parts += clear_with_refill(pid, r, -H + 0.04, H - cl + 0.02, "#b8262b")
    parts += [lathe(pid + "_band", [(-0.36, r + 0.003), (-0.28, r + 0.003)], band),
              lathe(pid + "_collar", [(H - cl - 0.02, r + 0.004), (H - cl + 0.01, cr - 0.01)], dark),
              lathe(pid + "_cap", [(H - cl + 0.01, cr), (H - 0.06, cr)] + rounded(cr, 0.0, H - 0.06, H, 5), cap, 20)]
    parts += clip(pid, H - cl + 0.05, H - 0.05, cr, dark, 0.03)
    return pid, parts


def gel_gundu():
    pid = "gel_gundu"
    r = 0.065
    img = print_image(pid, "#b9bcc2", "#6f747c", "dots")
    silver = material(pid + "_silver", image=img, rough=0.3, metal=0.7)
    black = material(pid + "_black", "#1d1e22", rough=0.7)
    smoke = material(pid + "_smoke", "#556070", rough=0.1, alpha=0.6)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    parts = [lathe(pid + "_end", [(-H, 0.0), (-H + 0.006, 0.04), (-H + 0.05, 0.06)], black, 20),
             lathe(pid + "_barrel", [(-H + 0.05, 0.062), (0.05, r)], silver, 20),
             lathe(pid + "_grip", [(0.05, r + 0.003), (0.28, r + 0.002)], black, 20),
             lathe(pid + "_band", [(-0.30, r + 0.003), (-0.22, r + 0.003)], band, 20),
             lathe(pid + "_cap", [(0.26, r + 0.008), (0.69, r + 0.006)] + rounded(r + 0.006, 0.0, 0.69, H), smoke, 20)]
    parts += clip(pid, 0.38, 0.70, r + 0.006, black, 0.026)
    return pid, parts


def steel_sir():
    pid = "steel_sir"
    r = 0.05
    img = print_image(pid, "#b4b8be", "#9da2a9", "lines")
    steel = material(pid + "_steel", image=img, rough=0.35, metal=0.9)
    shine = material(pid + "_shine", "#dfe2e6", rough=0.15, metal=1.0)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    parts = [lathe(pid + "_end", [(-H, 0.0)] + [(-H + 0.004, 0.03), (-H + 0.03, r)], shine),
             lathe(pid + "_barrel", [(-H + 0.03, r), (0.25, r)], steel),
             lathe(pid + "_ring", [(0.25, r + 0.004), (0.29, r + 0.004)], shine),
             lathe(pid + "_band", [(-0.34, r + 0.003), (-0.26, r + 0.003)], band),
             lathe(pid + "_cap", [(0.29, r + 0.003), (0.68, r + 0.003)] + rounded(r + 0.003, 0.0, 0.68, H), steel)]
    parts += clip(pid, 0.38, 0.70, r + 0.003, shine)
    return pid, parts


def triangle_crown():
    pid = "triangle_crown"
    R = 0.07
    img = print_image(pid, "#1b2a6b", "#f2c230", "crown")
    body = material(pid + "_barrel", image=img, rough=0.35)
    gold = material(pid + "_gold", "#d9a82e", rough=0.25, metal=0.9)
    band = material("band_" + pid, "#ffffff", rough=0.4)
    tri = rounded_triangle(0.15)
    parts = [lathe(pid + "_barrel", [(-H + 0.05, R), (H - 0.12, R)], body, cross=tri),
             lathe(pid + "_back", [(-H, R * 0.75), (-H + 0.05, R)], gold, cross=tri),
             lathe(pid + "_band", [(-0.34, R + 0.004), (-0.26, R + 0.004)], band, cross=tri),
             lathe(pid + "_crown_base", [(H - 0.12, R), (H - 0.08, R * 1.02)], gold, cross=tri)]
    # Three small crown points at the cap end.
    for k in range(3):
        ang = math.pi / 2 + k * 2 * math.pi / 3 + math.pi / 3
        y, z = 0.03 * math.sin(ang), 0.03 * math.cos(ang)
        parts.append(box(pid + "_point_%d" % k, (H - 0.045, y, z), (0.09, 0.022, 0.022), gold))
    return pid, parts


PENS = [first_bench, needle, rubber_dada, top_heavy, gel_gundu, steel_sir, triangle_crown]


# ---------------------------------------------------------------- export and icons

def join(pid, parts):
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts:
        p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = pid
    ob.data.name = pid
    return ob


def setup_icon_scene():
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = 48
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y = 768, 192
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.world = bpy.data.worlds.new("icon_world")
    sc.world.use_nodes = True
    bg = next(n for n in sc.world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.9, 0.9, 0.88, 1.0)
    bg.inputs["Strength"].default_value = 0.9
    cam_data = bpy.data.cameras.new("icon_cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = 1.62
    cam = bpy.data.objects.new("icon_cam", cam_data)
    sc.collection.objects.link(cam)
    # Looking down at the pen from in front and above, so the clip and cap show.
    cam.location = g2b(0, 2.0, 3.0)
    cam.rotation_euler = (math.radians(56.3), 0, 0)
    sc.camera = cam
    sun_data = bpy.data.lights.new("icon_sun", "SUN")
    sun_data.energy = 3.0
    sun = bpy.data.objects.new("icon_sun", sun_data)
    sc.collection.objects.link(sun)
    sun.rotation_euler = (math.radians(40), math.radians(-30), 0)
    return sc


def main():
    global COLL
    bpy.ops.wm.read_factory_settings(use_empty=True)
    os.makedirs(OUT, exist_ok=True)
    sc = setup_icon_scene()
    built = []
    for make in PENS:
        COLL = bpy.data.collections.new("pen")
        sc.collection.children.link(COLL)
        pid, parts = make()
        ob = join(pid, parts)
        COLL.name = pid
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        built.append((pid, ob, COLL, tris))
    for pid, ob, coll, tris in built:
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.context.view_layer.objects.active = ob
        path = os.path.join(OUT, pid + ".glb")
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True,
                                  export_apply=True, export_texcoords=True, export_normals=True,
                                  export_materials="EXPORT", export_cameras=False, export_lights=False)
        print("EXPORTED", pid, "triangles", tris, flush=True)
    for pid, ob, coll, tris in built:
        for _, o2, c2, _ in built:
            c2.hide_render = c2 is not coll
        sc.render.filepath = os.path.join(OUT, pid + "_icon.png")
        bpy.ops.render.render(write_still=True)
        print("ICON", pid, flush=True)
    for _, _, c2, _ in built:
        c2.hide_render = False
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH)


main()
