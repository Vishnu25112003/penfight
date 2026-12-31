# Builds the classroom from nothing: geometry, our own textures, a second UV set,
# baked ambient occlusion, then saves blender/classroom.blend and exports
# game/room/classroom.glb.
#
#   blender -b --python blender/build_classroom.py
#   blender -b --python blender/build_classroom.py -- --preview   # grainy bake, for trying shapes
#
# Units: 1 Blender unit = 1 Godot unit = 10 cm. Positions below are written in
# Godot axes (x right, y up, z toward the camera) and converted with g2b().
# The play desk itself is not here; it belongs to the Desk page.

import math
import os
import random
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEX_DIR = os.path.join(ROOT, "game", "room", "textures")
GLB_PATH = os.path.join(ROOT, "game", "room", "classroom.glb")
BLEND_PATH = os.path.join(ROOT, "blender", "classroom.blend")

FLOOR_Y = -7.5          # floor height (the play desk top is y = 0; desks are 75 cm tall)
WALL_Z = -12.24         # back wall, measured from the reference picture
ROOM_X = 17.0           # side walls at x = -17 and 17: just outside the reference framing
BACK_Z = 14.0           # the wall behind the camera, seen when it walks round
WALL_TOP = 16.0
TILE = 1.55             # floor tile size, matched by eye to the reference picture
TILES_PER_IMAGE = 8
AO_SIZE = 2048
SEED = 20261225
PREVIEW = "--preview" in sys.argv

os.makedirs(TEX_DIR, exist_ok=True)
rng = np.random.default_rng(SEED)
random.seed(SEED)


def g2b(x, y, z):
    """Godot position -> Blender position (glTF export turns it back)."""
    return Vector((x, -z, y))


# ---------------------------------------------------------------- textures

def smooth_noise(size, cells, rng_):
    """Tileable value noise: random grid, bicubic-ish upsample by FFT-free resize."""
    g = rng_.random((cells, cells))
    # Upsample with wrap by repeating and cosine interpolation.
    x = np.linspace(0, cells, size, endpoint=False)
    i0 = np.floor(x).astype(int) % cells
    i1 = (i0 + 1) % cells
    t = x - np.floor(x)
    t = (1 - np.cos(t * math.pi)) * 0.5
    rows = g[i0][:, :] * (1 - t)[:, None] + g[i1][:, :] * t[:, None]
    out = rows[:, i0] * (1 - t)[None, :] + rows[:, i1] * t[None, :]
    return out


def fractal(size, base_cells, octaves, rng_):
    acc = np.zeros((size, size))
    amp, total = 1.0, 0.0
    cells = base_cells
    for _ in range(octaves):
        acc += smooth_noise(size, cells, rng_) * amp
        total += amp
        amp *= 0.5
        cells *= 2
    return acc / total


def hex_rgb(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def save_png(name, rgb):
    """rgb: float array (h, w, 3) in 0..1, row 0 = top."""
    h, w, _ = rgb.shape
    img = bpy.data.images.new(name, w, h, alpha=False)
    px = np.ones((h, w, 4), dtype=np.float32)
    px[:, :, :3] = np.clip(rgb[::-1], 0, 1)    # Blender rows start at the bottom
    img.pixels.foreach_set(px.ravel())
    path = os.path.join(TEX_DIR, name + ".png")
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    return img


def make_tiles():
    # 8 x 8 tiles per texture. Even, pale stone with dark gaps.
    size, n = 1024, TILES_PER_IMAGE
    cell = size // n
    base = hex_rgb("#989083")
    mott = fractal(size, 16, 5, rng)
    out = np.zeros((size, size, 3))
    for ty in range(n):
        for tx in range(n):
            shade = 1.0 + rng.uniform(-0.03, 0.03)
            tint = base * shade + rng.uniform(-0.004, 0.004, 3)
            out[ty * cell:(ty + 1) * cell, tx * cell:(tx + 1) * cell] = tint
    out *= (0.92 + 0.12 * mott)[:, :, None]
    # Gaps: dark grout lines, 2% of a tile, soft edge.
    yy, xx = np.mgrid[0:size, 0:size]
    d = np.minimum(np.minimum(xx % cell, cell - 1 - xx % cell), np.minimum(yy % cell, cell - 1 - yy % cell))
    grout = np.clip(1.0 - (d - 1.5) / 2.0, 0, 1)[:, :, None]
    out = out * (1 - grout) + hex_rgb("#4a4438") * grout
    # Slight bevel darkening near the edges.
    out *= (1 - 0.06 * np.clip(1 - (d - 3) / 6.0, 0, 1))[:, :, None]
    return save_png("tiles", out)


def make_wall():
    size = 1024
    base = hex_rgb("#4b5f4d")
    n = fractal(size, 6, 6, rng)
    fine = fractal(size, 64, 3, rng)
    out = base[None, None, :] * (0.86 + 0.22 * n + 0.06 * fine)[:, :, None]
    return save_png("wall", out)


def make_wood():
    # Grain along the texture's x axis (map it along each desk's length).
    size = 1024
    base = hex_rgb("#7a4422")
    dark = hex_rgb("#4a2712")
    yy, xx = np.mgrid[0:size, 0:size] / size
    warp = fractal(size, 4, 4, rng)
    lines = np.sin((yy * 38 + warp * 3.0) * math.pi * 2) * 0.5 + 0.5
    lines = lines ** 3
    streak = fractal(size, 8, 5, rng)
    t = np.clip(0.55 * lines + 0.35 * streak, 0, 1)
    out = base * (1 - t[:, :, None] * 0.6) + dark * (t[:, :, None] * 0.6)
    # Lighter worn patches.
    wear = np.clip((fractal(size, 3, 3, rng) - 0.55) * 2.5, 0, 1)
    out = out * (1 - 0.18 * wear[:, :, None]) + hex_rgb("#a8703f") * (0.18 * wear[:, :, None])
    return save_png("wood", out)


def make_board():
    # Dark green slate with faint chalk dust and old erased swirls.
    size = 1024
    base = hex_rgb("#22382b")
    n = fractal(size, 5, 5, rng)
    out = base[None, None, :] * (0.88 + 0.2 * n)[:, :, None]
    dust = np.clip((fractal(size, 10, 5, rng) - 0.5) * 1.6, 0, 1) * 0.10
    yy, xx = np.mgrid[0:size, 0:size] / size
    for _ in range(14):
        cx, cy, r = rng.random(), rng.random(), rng.uniform(0.05, 0.18)
        ring = np.exp(-((np.hypot(xx - cx, (yy - cy) * 2.2) - r) / 0.025) ** 2)
        dust += ring * rng.uniform(0.02, 0.05)
    out = out * (1 - dust[:, :, None]) + np.array([0.85, 0.88, 0.84]) * dust[:, :, None]
    return save_png("chalkboard", out)


def make_fabric(name, colour):
    size = 256
    c = hex_rgb(colour)
    yy, xx = np.mgrid[0:size, 0:size]
    weave = ((xx // 2 + yy // 2) % 2) * 0.05
    n = fractal(size, 8, 4, rng)
    out = c[None, None, :] * (0.9 + weave + 0.12 * n)[:, :, None]
    return save_png(name, out)


# --------------------------------------------------------------- materials

def material(name, colour=None, image=None, rough=0.8, metal=0.0, glow=None, glow_strength=1.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if image is not None:
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = image
        uv = nt.nodes.new("ShaderNodeUVMap")
        uv.uv_map = "UVMap"
        nt.links.new(uv.outputs["UV"], tex.inputs["Vector"])
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    elif colour is not None:
        bsdf.inputs["Base Color"].default_value = (*hex_rgb(colour) ** 2.2, 1.0)
    if glow is not None:
        bsdf.inputs["Emission Color"].default_value = (*hex_rgb(glow) ** 2.2, 1.0)
        bsdf.inputs["Emission Strength"].default_value = glow_strength
    return m


# ---------------------------------------------------------------- geometry

ROOM = None    # made in build(), after the factory reset


def add_box(name, centre, size, mat, bevel=0.0, uv_scale=None, grain_axis=0):
    """centre and size in Godot axes. uv_scale: world units per texture repeat."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    bmesh.ops.scale(bm, vec=Vector((sx, sz, sy)), verts=bm.verts)
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=bevel, segments=2, affect="EDGES", profile=0.5)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    ob.location = g2b(*centre)
    ROOM.objects.link(ob)
    me.materials.append(mat)
    world_uv(ob, uv_scale or max(size), grain_axis)
    for p in me.polygons:
        p.use_smooth = bevel > 0
    return ob


def world_uv(ob, scale, grain_axis=0):
    """Box-project UVs from world (Godot) axes so textures keep a real size."""
    me = ob.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv = me.uv_layers["UVMap"].data
    off = ob.location
    for poly in me.polygons:
        n = poly.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index].co + off
            gx, gy, gz = v.x, v.z, -v.y          # Blender -> Godot
            if ax == 2:      # Blender Z = Godot Y: top/bottom faces
                a, b = gx, gz
            elif ax == 0:    # faces along Godot X
                a, b = gz, gy
            else:            # faces along Godot Z
                a, b = gx, gy
            if grain_axis == 2 and ax == 2:
                a, b = b, a
            uv[li].uv = (a / scale, b / scale)


def add_plane(name, corners, mat, uv_scale):
    """corners: four Godot points, counter-clockwise seen from the front."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([g2b(*c) for c in corners], [], [(0, 1, 2, 3)])
    ob = bpy.data.objects.new(name, me)
    ROOM.objects.link(ob)
    me.materials.append(mat)
    world_uv(ob, uv_scale)
    return ob


def subdivide(ob, cuts):
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    bm.to_mesh(ob.data)
    bm.free()
    world_uv(ob, TILE * TILES_PER_IMAGE)


def add_cylinder(name, a, b, radius, mat, verts=8):
    """A rod from Godot point a to b."""
    pa, pb = g2b(*a), g2b(*b)
    d = pb - pa
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=d.length,
                                        location=(pa + pb) / 2)
    ob = bpy.context.active_object
    ob.rotation_mode = "QUATERNION"
    ob.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d)
    ob.name = name
    for c in ob.users_collection:
        c.objects.unlink(ob)
    ROOM.objects.link(ob)
    ob.data.materials.append(mat)
    world_uv(ob, 4.0)
    return ob


def side_desk(name, cx, cz, mats, flip):
    """A two-seat bench desk: sloped-looking top with a lip, a book shelf under it,
    black square-tube frame. cx, cz: centre of the top in Godot axes. flip: mirror x."""
    wood, metal = mats
    w, d = 7.0, 4.2            # 70 cm long (along x), 42 cm deep (along z)
    top_y = 0.0
    parts = []
    parts.append(add_box(name + "_top", (cx, top_y - 0.15, cz), (w, 0.3, d), wood, 0.04, 6.0))
    # Raised strip at the back (the pen groove side).
    parts.append(add_box(name + "_lip", (cx, top_y + 0.12, cz - d / 2 + 0.35), (w, 0.25, 0.7), wood, 0.04, 6.0))
    # Shelf under the top.
    parts.append(add_box(name + "_shelf", (cx, top_y - 1.9, cz - 0.3), (w - 0.6, 0.18, d - 1.0), wood, 0.02, 6.0))
    parts.append(add_box(name + "_shelf_back", (cx, top_y - 1.25, cz - d / 2 + 0.55), (w - 0.6, 1.3, 0.12), wood, 0.02, 6.0))
    # Frame: four legs, slightly splayed toward the floor, side rails and a foot bar.
    t = 0.17
    sx = w / 2 - 0.45
    for side in (-1, 1):
        x_top = cx + side * sx
        x_bot = cx + side * (sx + 0.35)
        for zz in (cz - d / 2 + 0.45, cz + d / 2 - 0.45):
            parts.append(add_cylinder(name + "_leg", (x_top, top_y - 0.3, zz), (x_bot, FLOOR_Y, zz), t, metal, 4))
        parts.append(add_cylinder(name + "_rail", (x_top, top_y - 0.35, cz - d / 2 + 0.45),
                                  (x_top, top_y - 0.35, cz + d / 2 - 0.45), t * 0.8, metal, 4))
        parts.append(add_cylinder(name + "_foot", (x_bot, FLOOR_Y + 0.9, cz - d / 2 + 0.45),
                                  (x_bot, FLOOR_Y + 0.9, cz + d / 2 - 0.45), t * 0.8, metal, 4))
    parts.append(add_cylinder(name + "_bar", (cx - sx - 0.2, FLOOR_Y + 1.6, cz + d / 2 - 0.45),
                              (cx + sx + 0.2, FLOOR_Y + 1.6, cz + d / 2 - 0.45), t * 0.8, metal, 4))
    return parts


def soft_shape(name, place, centre, size, mat, power=4.0, cuts=7, taper=0.0, sag=0.0):
    """A stuffed-cloth shape: a cube rounded to a superellipsoid (higher power = boxier).
    taper narrows the top, sag pushes the lower front out. centre and size are in the
    bag's own axes (x across, y up, z out of the front); place() turns them to Godot."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    for v in bm.verts:
        x, y, z = v.co
        k = (abs(x) ** power + abs(y) ** power + abs(z) ** power) ** (-1.0 / power)
        x, y, z = x * k, y * k, z * k
        x *= 1.0 - taper * ((y + 1.0) / 2.0) ** 2
        if z > 0:
            z *= 1.0 + sag * (1.0 - y) / 2.0
        v.co = g2b(*place(centre[0] + x * size[0] / 2, centre[1] + y * size[1] / 2, centre[2] + z * size[2] / 2))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    ROOM.objects.link(ob)
    me.materials.append(mat)
    world_uv(ob, 2.0)
    for p in me.polygons:
        p.use_smooth = True
    return ob


def bag(name, hang_x, top_y, cz, mat, pocket_mat, strap_mat, buckle_mat, yaw, lean):
    """A soft school backpack hanging by its loop from the aisle side of a desk. yaw turns
    its front toward the camera, lean tips the front up (both in degrees)."""
    cy, sy = math.cos(math.radians(yaw)), math.sin(math.radians(yaw))
    cl, sl = math.cos(math.radians(lean)), math.sin(math.radians(lean))
    ox, oy, oz = hang_x - 1.45, top_y - 2.45, cz

    def place(x, y, z):
        y, z = y * cl + z * sl, z * cl - y * sl
        return (ox + x * cy + z * sy, oy + y, oz - x * sy + z * cy)

    def part(kind, centre, size, m, **kw):
        return soft_shape(name + "_" + kind, place, centre, size, m, **kw)

    parts = [part("body", (0, 0, 0), (2.7, 3.7, 1.4), mat, power=3.6, cuts=9, taper=0.26, sag=0.3)]
    # Hood over the top, front pocket with its own flap, and a pocket on each side.
    parts.append(part("hood", (0, 1.0, 0.16), (2.3, 1.35, 1.45), mat, power=3.2, taper=0.2))
    parts.append(part("pocket", (0, -0.75, 0.82), (1.75, 1.6, 0.75), pocket_mat, power=4.0, sag=0.25))
    parts.append(part("flap", (0, -0.2, 0.95), (1.85, 0.7, 0.7), mat, power=4.0, cuts=5))
    for side in (-1, 1):
        parts.append(part("side", (side * 1.3, -0.7, 0.05), (0.7, 1.7, 0.95), pocket_mat, power=3.2, cuts=5, taper=0.2))
        parts.append(part("strap", (side * 0.72, 0.1, -0.74), (0.4, 3.0, 0.2), strap_mat, cuts=3))
        parts.append(part("loop", (side * 0.34, 1.98, -0.25), (0.16, 0.7, 0.2), strap_mat, cuts=2))
    parts.append(part("loop_top", (0, 2.27, -0.25), (0.8, 0.17, 0.2), strap_mat, cuts=2))
    parts.append(part("buckle", (0, -0.45, 1.33), (0.24, 0.24, 0.12), buckle_mat, power=2.0, cuts=3))
    return parts


def build():
    global ROOM
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ROOM = bpy.data.collections.new("Room")
    bpy.context.scene.collection.children.link(ROOM)

    tiles, wall_img, wood_img, board_img = make_tiles(), make_wall(), make_wood(), make_board()
    blue_img, red_img = make_fabric("bag_blue", "#1b2a4a"), make_fabric("bag_red", "#45191c")

    m_floor = material("floor_tiles", image=tiles, rough=0.82)
    m_wall = material("wall_paint", image=wall_img, rough=0.95)
    m_wood = material("desk_wood", image=wood_img, rough=0.7)
    m_frame = material("board_frame", colour="#4a2c18", rough=0.6)
    m_board = material("chalkboard", image=board_img, rough=0.9)
    m_metal = material("black_metal", colour="#151515", rough=0.45, metal=0.6)
    m_chalk = material("chalk", colour="#f2f0e6", rough=1.0)
    m_duster_wood = material("duster_wood", colour="#8a5a33", rough=0.7)
    m_duster_felt = material("duster_felt", colour="#3b3b40", rough=1.0)
    m_blue = material("bag_blue", image=blue_img, rough=0.9)
    m_red = material("bag_red", image=red_img, rough=0.9)
    m_strap = material("bag_strap", colour="#1c1d24", rough=0.85)
    m_blue_dark = material("bag_blue_pocket", colour="#142038", rough=0.9)
    m_red_dark = material("bag_red_pocket", colour="#341216", rough=0.9)

    m_buckle = material("bag_buckle", colour="#8d8468", rough=0.5)

    statics = []
    # Floor and back wall. The floor is subdivided a little so it can be planar mapped.
    floor = add_plane("floor", [(-24, FLOOR_Y, 14), (24, FLOOR_Y, 14), (24, FLOOR_Y, WALL_Z), (-24, FLOOR_Y, WALL_Z)],
                      m_floor, TILE * TILES_PER_IMAGE)
    wall = add_plane("wall", [(-24, FLOOR_Y, WALL_Z), (24, FLOOR_Y, WALL_Z), (24, 16, WALL_Z), (-24, 16, WALL_Z)],
                     m_wall, 12.0)
    statics += [floor, wall]

    # Chalkboard on the wall: frame, slate, tray with chalk and a duster.
    bx0, bx1, by0, by1 = -6.3, 6.3, -5.4, 0.2
    fz = WALL_Z + 0.12
    fr = 0.32
    cxb, cyb = (bx0 + bx1) / 2, (by0 + by1) / 2
    statics.append(add_box("board_slate", (cxb, cyb, WALL_Z + 0.06), (bx1 - bx0, by1 - by0, 0.08), m_board, 0.0, bx1 - bx0))
    statics.append(add_box("board_frame_top", (cxb, by1 + fr / 2, fz), (bx1 - bx0 + 2 * fr, fr, 0.22), m_frame, 0.03, 4.0))
    statics.append(add_box("board_frame_bottom", (cxb, by0 - fr / 2, fz), (bx1 - bx0 + 2 * fr, fr, 0.22), m_frame, 0.03, 4.0))
    statics.append(add_box("board_frame_left", (bx0 - fr / 2, cyb, fz), (fr, by1 - by0, 0.22), m_frame, 0.03, 4.0))
    statics.append(add_box("board_frame_right", (bx1 + fr / 2, cyb, fz), (fr, by1 - by0, 0.22), m_frame, 0.03, 4.0))
    statics.append(add_box("board_tray", (cxb, by0 - fr - 0.06, WALL_Z + 0.35), (bx1 - bx0 + 1.4, 0.12, 0.7), m_frame, 0.03, 4.0))
    tray_top = by0 - fr
    statics.append(add_cylinder("chalk_1", (-1.6, tray_top + 0.08, WALL_Z + 0.45), (-1.0, tray_top + 0.08, WALL_Z + 0.4), 0.08, m_chalk, 8))
    statics.append(add_cylinder("chalk_2", (-0.5, tray_top + 0.08, WALL_Z + 0.42), (-0.15, tray_top + 0.08, WALL_Z + 0.5), 0.08, m_chalk, 8))
    statics.append(add_box("duster_back", (1.9, tray_top + 0.3, WALL_Z + 0.42), (1.2, 0.28, 0.42), m_duster_wood, 0.05, 2.0))
    statics.append(add_box("duster_felt", (1.9, tray_top + 0.1, WALL_Z + 0.42), (1.2, 0.14, 0.42), m_duster_felt, 0.03, 2.0))

    # Side desks: two rows on each side of the aisle.
    for side, sx in (("left", -1), ("right", 1)):
        for row, cz in ((1, -9.6), (2, -3.8)):
            statics += side_desk("desk_%s_%d" % (side, row), sx * 12.3, cz, (m_wood, m_metal), sx < 0)
    # Bags hang on the aisle side of the right-hand desks.
    statics += bag("bag_blue", 8.8, 0.0, -9.0, m_blue, m_blue_dark, m_strap, m_buckle, -38, 24)
    statics += bag("bag_red", 8.8, 0.0, -3.3, m_red, m_red_dark, m_strap, m_buckle, -28, 20)

    sides = room_sides(m_wall)
    bpy.context.view_layer.update()
    return statics, floor, wall, sides


def room_sides(m_wall):
    """The other three walls, seen when the camera walks round the desk and on wide
    screens: windows on the left (the sun's side), a plain right wall, and a door and a
    notice board on the wall behind the camera. They do not cast the sun's shadow in the
    bake: the sun comes in through the windows."""
    m_paint = material("window_paint", colour="#d9d3c2", rough=0.6)
    m_glass = material("window_glass", colour="#c9dce6", rough=0.2, glow="#dcebf2", glow_strength=0.85)
    m_door = material("door_wood", colour="#6b3f22", rough=0.65)
    m_handle = material("door_handle", colour="#b9b2a2", rough=0.35, metal=0.8)
    m_cork = material("notice_cork", colour="#a87a4c", rough=0.95)
    m_board_frame = material("notice_frame", colour="#5a361d", rough=0.6)
    papers = [material("paper_" + n, colour=c, rough=0.9) for n, c in
              (("white", "#efeadc"), ("yellow", "#e9d77e"), ("pink", "#e3a7a7"), ("blue", "#a9c3df"))]
    F, T, X, B = FLOOR_Y, WALL_TOP, ROOM_X, BACK_Z
    out = [
        add_plane("room_wall_left", [(-X, F, B), (-X, F, WALL_Z), (-X, T, WALL_Z), (-X, T, B)], m_wall, 12.0),
        add_plane("room_wall_right", [(X, F, WALL_Z), (X, F, B), (X, T, B), (X, T, WALL_Z)], m_wall, 12.0),
        add_plane("room_wall_back", [(X, F, B), (-X, F, B), (-X, T, B), (X, T, B)], m_wall, 12.0),
    ]
    # Two windows on the left wall: sill 90 cm up, 1.05 m tall, 70 cm wide.
    for i, zc in enumerate((-6.0, 5.0)):
        y0, y1, half, fw = 1.5, 12.0, 3.5, 0.35
        x = -X + 0.12
        out.append(add_box("room_window_%d_glass" % i, (-X + 0.04, (y0 + y1) / 2, zc), (0.04, y1 - y0, 2 * half), m_glass))
        out.append(add_box("room_window_%d_sill" % i, (x + 0.15, y0 - fw / 2, zc), (0.55, fw, 2 * half + 2 * fw), m_paint, 0.03, 4.0))
        out.append(add_box("room_window_%d_top" % i, (x, y1 + fw / 2, zc), (0.24, fw, 2 * half + 2 * fw), m_paint, 0.03, 4.0))
        for side in (-1, 1):
            out.append(add_box("room_window_%d_side%d" % (i, side + 1), (x, (y0 + y1) / 2, zc + side * (half + fw / 2)), (0.24, y1 - y0, fw), m_paint, 0.03, 4.0))
        out.append(add_box("room_window_%d_bar" % i, (x, (y0 + y1) / 2, zc), (0.2, y1 - y0, 0.18), m_paint, 0.02, 4.0))
        out.append(add_box("room_window_%d_rail" % i, (x, y0 + (y1 - y0) * 0.62, zc), (0.2, 0.18, 2 * half), m_paint, 0.02, 4.0))
    # Door on the back wall: 80 cm by 1.95 m, with a frame and a handle.
    dx, dw, dh = 9.0, 8.0, 19.5
    z = B - 0.12
    out.append(add_box("room_door", (dx, F + dh / 2, z), (dw, dh, 0.2), m_door, 0.02, 6.0))
    out.append(add_box("room_door_frame_top", (dx, F + dh + 0.25, z - 0.05), (dw + 1.0, 0.5, 0.3), m_paint, 0.03, 4.0))
    for side in (-1, 1):
        out.append(add_box("room_door_frame_%d" % (side + 1), (dx + side * (dw / 2 + 0.25), F + dh / 2, z - 0.05), (0.5, dh, 0.3), m_paint, 0.03, 4.0))
    out.append(add_cylinder("room_door_handle", (dx - dw / 2 + 0.9, F + 10.0, z - 0.15), (dx - dw / 2 + 0.9, F + 10.0, z - 0.55), 0.12, m_handle, 8))
    out.append(add_box("room_door_handle_bar", (dx - dw / 2 + 1.3, F + 10.0, z - 0.55), (0.9, 0.16, 0.16), m_handle, 0.03, 2.0))
    # Notice board with a few of our own papers pinned on it.
    nx, ny, nw, nh = -3.0, 2.5, 11.0, 6.5
    z = B - 0.1
    out.append(add_box("room_notice_cork", (nx, ny, z), (nw, nh, 0.16), m_cork, 0.0, 4.0))
    for name, c, sz in (("top", (nx, ny + nh / 2 + 0.15, z - 0.05), (nw + 0.6, 0.3, 0.24)),
                        ("bottom", (nx, ny - nh / 2 - 0.15, z - 0.05), (nw + 0.6, 0.3, 0.24)),
                        ("left", (nx - nw / 2 - 0.15, ny, z - 0.05), (0.3, nh, 0.24)),
                        ("right", (nx + nw / 2 + 0.15, ny, z - 0.05), (0.3, nh, 0.24))):
        out.append(add_box("room_notice_frame_" + name, c, sz, m_board_frame, 0.02, 4.0))
    sheets = [(-7.0, 4.0, 2.4, 3.0, 0), (-4.2, 3.6, 2.6, 2.0, 1), (-1.4, 4.2, 2.0, 2.6, 0), (1.2, 3.4, 2.2, 3.2, 3),
              (-6.6, 0.6, 2.6, 2.2, 2), (-3.4, 0.9, 2.2, 2.8, 0), (-0.6, 0.4, 2.8, 2.0, 3), (2.0, 0.6, 1.4, 1.8, 1)]
    for k, (px, py, pw, ph, mi) in enumerate(sheets):
        out.append(add_box("room_paper_%d" % k, (px, py, z - 0.1), (pw, ph, 0.02), papers[mi], 0.0, 4.0))
    for o in out:
        o.visible_shadow = False
    return out


# ------------------------------------------------------------------ AO bake

def _pack_uv2(objs, smooth=False):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
        o.data.uv_layers.active = o.data.uv_layers["UV2"]
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    if smooth:
        # Curved cloth: keep neighbouring faces together, so the baked light has no seams.
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.003)
    else:
        bpy.ops.uv.lightmap_pack(PREF_CONTEXT="ALL_FACES", PREF_PACK_IN_ONE=True, PREF_MARGIN_DIV=0.3)
    bpy.ops.object.mode_set(mode="OBJECT")


def add_uv2(objs, floor, wall, sides=()):
    for ob in objs:
        if "UV2" not in ob.data.uv_layers:
            ob.data.uv_layers.new(name="UV2")
        ob.data.uv_layers["UVMap"].active_render = True
    # Floor and wall: plain planar UV2 so their whole image is used.
    for ob, (u0, u1, v0, v1, au, av) in ((floor, (-24, 24, WALL_Z, 14, 0, 2)), (wall, (-24, 24, FLOOR_Y, 16, 0, 1))):
        uv = ob.data.uv_layers["UV2"].data
        for li, loop in enumerate(ob.data.loops):
            v = ob.data.vertices[loop.vertex_index].co + ob.location
            g = (v.x, v.z, -v.y)
            uv[li].uv = ((g[au] - u0) / (u1 - u0), (g[av] - v0) / (v1 - v0) if av != 2 else (v1 - g[av]) / (v1 - v0))
    props = [o for o in objs if o not in (floor, wall) and o not in sides]
    _pack_uv2(props, smooth=True)
    if sides:
        _pack_uv2(list(sides))
    for o in objs:
        o.data.uv_layers.active = o.data.uv_layers["UVMap"]
    return props


# Sun direction (the way the light travels), in Godot axes, measured from the
# reference picture. room/classroom.tscn uses the same direction for its live sun.
SUN_TRAVEL = (4.85, -7.5, -2.1)
SUN_ANGLE = 0.035            # radians; how soft the shadow edges are
LIGHT_DIR = os.path.join(ROOT, "game", "room", "lightmaps")
DESK_DIR = os.path.join(ROOT, "game", "room", "desk")


def add_sun():
    data = bpy.data.lights.new("bake_sun", "SUN")
    data.angle = SUN_ANGLE
    data.energy = 3.0
    sun = bpy.data.objects.new("bake_sun", data)
    bpy.context.scene.collection.objects.link(sun)
    d = g2b(*SUN_TRAVEL).normalized()
    sun.rotation_mode = "QUATERNION"
    sun.rotation_quaternion = d.to_track_quat("-Z", "Y")
    return sun


def import_desk(name):
    """The play desk only casts shadow and occlusion in the bake. It is not exported:
    Godot draws it from room/desk.tscn."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(DESK_DIR, name + ".glb"))
    objs = [o for o in bpy.data.objects if o not in before]
    for o in objs:
        o.name = "caster_" + o.name
    return objs


def _bake_target(objs, img):
    for m in {m for o in objs for m in o.data.materials}:
        nt = m.node_tree
        node = nt.nodes.get("bake_target")
        if node is None:
            node = nt.nodes.new("ShaderNodeTexImage")
            node.name = "bake_target"
            uvn = nt.nodes.new("ShaderNodeUVMap")
            uvn.uv_map = "UV2"
            nt.links.new(uvn.outputs["UV"], node.inputs["Vector"])
        for n in nt.nodes:
            n.select = False
        node.image = img
        node.select = True
        nt.nodes.active = node


def _bake(kind, objs, size, samples):
    img = bpy.data.images.new("bake_tmp", size, size, alpha=False, is_data=True)
    _bake_target(objs, img)
    bpy.context.scene.cycles.samples = samples
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.bake(type=kind, uv_layer="UV2")
    px = np.array(img.pixels[:], dtype=np.float32).reshape(size, size, 4)[:, :, 0].copy()
    bpy.data.images.remove(img)
    return px


def _bake_proxy(objs):
    """Blender bakes selected objects one at a time, and each one costs a full pass over
    the image, so ~80 loose prop parts took over half an hour. Bake one joined copy
    instead (the originals are hidden meanwhile so they do not shadow it) and delete it
    afterwards. Returns the objects to bake and a function that cleans up."""
    if len(objs) == 1:
        return objs, lambda: None
    copies = []
    for o in objs:
        c = o.copy()
        c.data = o.data.copy()
        bpy.context.scene.collection.objects.link(c)
        copies.append(c)
        o.hide_render = True
    bpy.ops.object.select_all(action="DESELECT")
    for c in copies:
        c.select_set(True)
    bpy.context.view_layer.objects.active = copies[0]
    bpy.ops.object.join()
    proxy = copies[0]

    def cleanup():
        mesh = proxy.data
        bpy.data.objects.remove(proxy)
        bpy.data.meshes.remove(mesh)
        for o in objs:
            o.hide_render = False
    return [proxy], cleanup


def bake_light(groups, desks):
    """For each group, bake ambient occlusion and the sun's shadow into one lightmap:
    red = occlusion (for the fill light), green = sun (1 lit, 0 in shadow).
    Groups marked per_desk are baked once for each desk (the desk's shadow falls on them)."""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.world = bpy.data.worlds.new("bake_world")
    sc.world.light_settings.distance = 4.0      # occlusion reach: 40 cm
    sc.render.bake.margin = 8
    sc.render.bake.use_selected_to_active = False
    sc.render.bake.target = "IMAGE_TEXTURES"
    os.makedirs(LIGHT_DIR, exist_ok=True)
    for gname, objs, size, per_desk in groups:
        size = size // 4 if PREVIEW else size
        for dname in (desks if per_desk else ["standard"]):
            for k, casters in desks.items():
                for o in casters:
                    o.hide_render = k != dname
            print("BAKE", gname, dname, len(objs), "objects at", size, flush=True)
            targets, cleanup = _bake_proxy(objs)
            ao = _bake("AO", targets, size, 8 if PREVIEW else 96)
            shadow = _bake("SHADOW", targets, size, 4 if PREVIEW else 48)
            cleanup()
            rgb = np.ones((size, size, 4), dtype=np.float32)
            rgb[:, :, 0] = 0.25 + 0.75 * ao           # soften toward white
            rgb[:, :, 1] = shadow
            img = bpy.data.images.new("light_" + gname, size, size, alpha=False, is_data=True)
            img.pixels.foreach_set(rgb.ravel())
            suffix = "" if (not per_desk or dname == "standard") else "_" + dname
            img.filepath_raw = os.path.join(LIGHT_DIR, "light_%s%s.png" % (gname, suffix))
            img.file_format = "PNG"
            img.save()


# ------------------------------------------------------------------- export

def join_items(objs):
    """After the bake, join the parts of each item (a desk, a bag, the board) into one
    object, so the phone draws a handful of objects instead of about 80."""
    groups = {}
    for o in objs:
        n = o.name
        if n.startswith("desk_"):
            key = "_".join(n.split("_")[:3])          # desk_left_1
        elif n.startswith("bag_"):
            key = "_".join(n.split("_")[:2])          # bag_blue
        elif n.startswith(("board_", "chalk_", "duster_")):
            key = "chalkboard"
        elif n.startswith("room_"):
            key = "room_walls"
        else:
            continue
        groups.setdefault(key, []).append(o)
    for key, parts in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        for o in parts:
            o.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        joined = bpy.context.view_layer.objects.active
        joined.name = key
        joined.data.name = key
    print("JOINED", len(groups), "items")


def main():
    statics, floor, wall, sides = build()
    props = add_uv2(statics + sides, floor, wall, sides)
    tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in statics + sides)
    print("TRIANGLES", tris)
    add_sun()
    desks = {"standard": import_desk("desk"), "wide": import_desk("desk_wide")}
    bake_light([("floor", [floor], AO_SIZE, True), ("wall", [wall], 1024, False),
                ("props", props, AO_SIZE, False), ("sides", sides, AO_SIZE, False)], desks)
    for casters in desks.values():
        for o in casters:
            bpy.data.objects.remove(o)
    join_items(statics + sides)
    for img in bpy.data.images:
        if img.filepath_raw:
            img.filepath = img.filepath_raw
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH, relative_remap=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=GLB_PATH, export_format="GLB", use_selection=False,
                              export_yup=True, export_apply=True, export_texcoords=True,
                              export_normals=True, export_materials="EXPORT",
                              export_image_format="AUTO", export_cameras=False, export_lights=False)
    print("EXPORTED", GLB_PATH)


main()
