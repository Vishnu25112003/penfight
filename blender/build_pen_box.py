# Builds the pen box (the orange tin that holds the player's pens) from nothing:
#   game/room/pen_box/pen_box.glb              the model: Base, Foam, Lid (with LidLogo), Slot1..Slot7
#   game/room/pen_box/tin_base_color.png       baked paint, wear and rust for the base (with occlusion)
#   game/room/pen_box/tin_lid_color.png        the same for the lid
#   game/room/pen_box/tin_base_rough.png, tin_lid_rough.png   roughness (paint, bare metal, rust)
#   game/room/pen_box/pen_box_closed.png       the small closed tin for the home screen corner (512)
#   blender/pen_box.blend                      the Blender file
#
#   blender -b --python blender/build_pen_box.py
#   blender -b --python blender/build_pen_box.py -- --preview DIR   (also renders the open box)
#
# Units: 1 unit = 10 cm, like the desk; positions in Godot axes (x right, y up, z toward
# the player). The base stands on y = 0. The lid's origin is on the hinge line, so turning
# it about its own x axis opens it: 0 = shut, -180 degrees = open flat behind the base.
# The print inside the lid is a separate texture (lid_logo.png, made by
# tools/pen_box/make_lid_logo.py), so the lead's logo can replace it.

import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "game", "room", "pen_box")
BLEND_PATH = os.path.join(ROOT, "blender", "pen_box.blend")

W, D = 2.2, 1.7          # outside footprint (x, z)
BASE_H = 0.24
LID_H = 0.13
CORNER = 0.17
WALL = 0.03
FLOOR = 0.025
FOAM_TOP = BASE_H - 0.03
SLOTS = 7                # one per pen
SLOT_LEN, SLOT_W, SLOT_DEPTH = 1.8, 0.17, 0.09
SLOT_STEP = 0.205
LOGO_W = 1.75            # the print inside the lid; the image is 1024 x 704
LOGO_H = LOGO_W * 704 / 1024
TEX = 1024
SEED = 1228

# Linear colours (sRGB about #E86A1E paint, #C2551A darker paint, #6F6C68 metal, #5E3218 rust).
PAINT = (0.80, 0.145, 0.013)
PAINT_DARK = (0.54, 0.09, 0.010)
METAL = (0.16, 0.15, 0.14)
RUST = (0.11, 0.032, 0.009)

os.makedirs(OUT, exist_ok=True)
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def g2b(x, y, z):
    return Vector((x, -z, y))


def slot_z(i):
    return (i - (SLOTS - 1) / 2) * SLOT_STEP


# ------------------------------------------------------------------- shapes

def rounded_rect(w, d, r, segs=8):
    """Outline of a rounded rectangle in Godot (x, z), counter-clockwise seen from above."""
    pts = []
    corners = [(w / 2 - r, d / 2 - r, 90), (w / 2 - r, -d / 2 + r, 0), (-w / 2 + r, -d / 2 + r, 270), (-w / 2 + r, d / 2 - r, 180)]
    for cx, cz, start in corners:
        for k in range(segs + 1):
            a = math.radians(start - 90 * k / segs)
            pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    return pts


def prism(bm, outline, y0, y1):
    """A closed prism from an outline, between heights y0 and y1. Returns the top face."""
    bottom = [bm.verts.new(g2b(x, y0, z)) for x, z in outline]
    top = [bm.verts.new(g2b(x, y1, z)) for x, z in outline]
    n = len(outline)
    bm.faces.new(bottom)
    top_face = bm.faces.new(top)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((bottom[i], bottom[j], top[j], top[i]))
    return top_face


def tray(h, name):
    """An open tray: rounded box with walls WALL and a floor FLOOR, open at the top."""
    bm = bmesh.new()
    top = prism(bm, rounded_rect(W, D, CORNER), 0.0, h)
    # The rim, then the same face pushed straight down to make the inside walls. (A new
    # bmesh has no normals yet, and inset needs them.)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    bmesh.ops.inset_region(bm, faces=[top], thickness=WALL, depth=0.0)
    bmesh.ops.inset_region(bm, faces=[top], thickness=0.0, depth=-(h - FLOOR))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # A rolled rim: round the top edges a little.
    rim = [e for e in bm.edges if all(abs(v.co.z - h) < 1e-5 for v in e.verts)]
    bmesh.ops.bevel(bm, geom=rim, offset=0.008, segments=2, affect="EDGES", profile=0.5)
    return mesh_object(bm, name)


def mesh_object(bm, name):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    for p in me.polygons:
        p.use_smooth = True
    return ob


def cylinder_x(bm, x0, x1, y, z, r, segs=12):
    """A capped cylinder along x."""
    m = Matrix.Translation(g2b((x0 + x1) / 2, y, z)) @ Matrix.Rotation(math.pi / 2, 4, "Y")
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=segs, radius1=r, radius2=r,
                          depth=abs(x1 - x0), matrix=m)


def box(bm, cx, cy, cz, sx, sy, sz):
    m = Matrix.Translation(g2b(cx, cy, cz)) @ Matrix.Diagonal((sx, sz, sy, 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def join_parts(ob, bm_parts):
    """Adds extra parts (a bmesh) into an object's mesh."""
    me_extra = bpy.data.meshes.new(ob.name + "_parts")
    bm_parts.to_mesh(me_extra)
    bm_parts.free()
    extra = bpy.data.objects.new(ob.name + "_parts", me_extra)
    bpy.context.scene.collection.objects.link(extra)
    for p in me_extra.polygons:
        p.use_smooth = True
    bpy.ops.object.select_all(action="DESELECT")
    extra.select_set(True)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.join()


def fix_normals(ob):
    """Points every face outwards (each joined part on its own)."""
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0001)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def soften(ob, width=0.006):
    fix_normals(ob)
    mod = ob.modifiers.new("soften", "BEVEL")
    mod.width = width
    mod.segments = 2
    mod.limit_method = "ANGLE"
    mod.angle_limit = math.radians(40)
    mod.harden_normals = False
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.modifier_apply(modifier=mod.name)
    if hasattr(ob.data, "set_sharp_from_angle"):
        ob.data.set_sharp_from_angle(angle=math.radians(35))


# ------------------------------------------------------------------- the tin

def build_base():
    base = tray(BASE_H, "Base")
    parts = bmesh.new()
    # Hinge knuckles on the base: the two outer ones of each hinge.
    for hx in (-0.62, 0.62):
        for dx in (-0.1, 0.1):
            cylinder_x(parts, hx + dx - 0.045, hx + dx + 0.045, BASE_H, -D / 2 - 0.012, 0.026)
        box(parts, hx, BASE_H - 0.05, -D / 2 - 0.006, 0.3, 0.08, 0.012)       # hinge leaf
    # The clasp's catch on the front.
    box(parts, 0.0, BASE_H - 0.07, D / 2 + 0.008, 0.2, 0.06, 0.016)
    box(parts, 0.0, BASE_H - 0.045, D / 2 + 0.02, 0.08, 0.02, 0.02)
    join_parts(base, parts)
    soften(base)
    return base


def build_lid():
    lid = tray(LID_H, "Lid")
    # Turn it over (open side down) and lift it onto the base.
    lid.data.transform(Matrix.Rotation(math.pi, 4, "X"))
    # After turning about x, z (Godot) flipped sign; the footprint is symmetric, so only
    # the height needs moving: the open side now faces down at height 0..-LID_H.
    lid.data.transform(Matrix.Translation(g2b(0, BASE_H + LID_H, 0)))
    parts = bmesh.new()
    for hx in (-0.62, 0.62):
        cylinder_x(parts, hx - 0.05, hx + 0.05, BASE_H, -D / 2 - 0.012, 0.026)
        box(parts, hx, BASE_H + 0.045, -D / 2 - 0.006, 0.1, 0.07, 0.012)
    # The clasp's tab hangs over the catch.
    box(parts, 0.0, BASE_H - 0.01, D / 2 + 0.03, 0.12, 0.1, 0.012)
    box(parts, 0.0, BASE_H + 0.04, D / 2 + 0.014, 0.14, 0.04, 0.02)
    join_parts(lid, parts)
    soften(lid)
    # Origin on the hinge line.
    hinge = g2b(0, BASE_H, -D / 2 - 0.012)
    lid.data.transform(Matrix.Translation(-hinge))
    lid.location = hinge
    return lid


def build_foam():
    bm = bmesh.new()
    inner = rounded_rect(W - 2 * WALL - 0.006, D - 2 * WALL - 0.006, CORNER - WALL)
    prism(bm, inner, FLOOR, FOAM_TOP)
    foam = mesh_object(bm, "Foam")
    for i in range(SLOTS):
        cb = bmesh.new()
        prism(cb, rounded_rect(SLOT_LEN, SLOT_W, SLOT_W / 2 - 0.001, 6), FOAM_TOP - SLOT_DEPTH, FOAM_TOP + 0.05)
        low = [e for e in cb.edges if all(abs(v.co.z - (FOAM_TOP - SLOT_DEPTH)) < 1e-5 for v in e.verts)]
        bmesh.ops.bevel(cb, geom=low, offset=0.06, segments=3, affect="EDGES", profile=0.5)
        cb.transform(Matrix.Translation(g2b(0, 0, slot_z(i))))
        cutter = mesh_object(cb, "cutter_%d" % i)
        mod = foam.modifiers.new("slot_%d" % i, "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        mod.object = cutter
        bpy.context.view_layer.objects.active = foam
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter)
    soften(foam, 0.012)
    return foam


def build_logo(lid):
    """The print inside the lid: a quad just under the lid's inside top, facing down when
    shut (up when open). Image top towards the lid's front edge, so it reads upright when
    the lid lies open behind the base."""
    y = LID_H - FLOOR - 0.003
    cz = D / 2 + 0.012          # lid centre, measured from the hinge line
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    corners = [(-LOGO_W / 2, cz + LOGO_H / 2, (0, 1)), (LOGO_W / 2, cz + LOGO_H / 2, (1, 1)),
               (LOGO_W / 2, cz - LOGO_H / 2, (1, 0)), (-LOGO_W / 2, cz - LOGO_H / 2, (0, 0))]
    verts = [bm.verts.new(g2b(x, y, z)) for x, z, _ in corners]
    face = bm.faces.new(verts)
    for loop, (_, _, t) in zip(face.loops, corners):
        loop[uv].uv = t
    face.normal_update()
    if face.normal.z > 0:       # must face down (Blender -z) when shut
        bmesh.ops.reverse_faces(bm, faces=[face])
        # reversing the winding keeps each loop's uv on its vertex
    logo = mesh_object(bm, "LidLogo")
    logo.parent = lid
    return logo


def add_slots(root):
    for i in range(SLOTS):
        e = bpy.data.objects.new("Slot%d" % (i + 1), None)
        e.empty_display_size = 0.1
        e.location = g2b(0, FOAM_TOP - SLOT_DEPTH + 0.075, slot_z(i))
        e.parent = root
        bpy.context.scene.collection.objects.link(e)


# ------------------------------------------------------------------- materials and bake

def unwrap(ob):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.01, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def bake_material(name, wear_seed):
    """Worn paint: orange paint, bare metal where the edges are rubbed, rust in the worst
    spots. Edges are found with the Bevel node (Cycles), so it works on a low mesh."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    N = nt.nodes.new
    out = N("ShaderNodeOutputMaterial")
    emit = N("ShaderNodeEmission")
    nt.links.new(emit.outputs[0], out.inputs["Surface"])

    geo = N("ShaderNodeNewGeometry")
    bev = N("ShaderNodeBevel")
    bev.samples = 16
    bev.inputs["Radius"].default_value = 0.035
    dot = N("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    nt.links.new(bev.outputs["Normal"], dot.inputs[0])
    nt.links.new(geo.outputs["Normal"], dot.inputs[1])
    edge = N("ShaderNodeMapRange")          # 1 on rounded edges, 0 on flat paint
    edge.inputs["From Min"].default_value = 0.999
    edge.inputs["From Max"].default_value = 0.96
    nt.links.new(dot.outputs["Value"], edge.inputs["Value"])

    tc = N("ShaderNodeTexCoord")
    mapping = N("ShaderNodeMapping")
    mapping.inputs["Location"].default_value = (wear_seed, wear_seed * 0.7, 0)
    nt.links.new(tc.outputs["Object"], mapping.inputs["Vector"])
    big = N("ShaderNodeTexNoise")
    big.inputs["Scale"].default_value = 3.0
    big.inputs["Detail"].default_value = 6.0
    nt.links.new(mapping.outputs[0], big.inputs["Vector"])
    fine = N("ShaderNodeTexNoise")
    fine.inputs["Scale"].default_value = 40.0
    fine.inputs["Detail"].default_value = 8.0
    nt.links.new(mapping.outputs[0], fine.inputs["Vector"])
    # Scratches: noise stretched along x.
    stretch = N("ShaderNodeMapping")
    stretch.inputs["Scale"].default_value = (1.5, 60.0, 60.0)
    nt.links.new(mapping.outputs[0], stretch.inputs["Vector"])
    scr = N("ShaderNodeTexNoise")
    scr.inputs["Scale"].default_value = 2.0
    scr.inputs["Detail"].default_value = 2.0
    nt.links.new(stretch.outputs[0], scr.inputs["Vector"])
    scr_mask = N("ShaderNodeMapRange")
    scr_mask.inputs["From Min"].default_value = 0.70
    scr_mask.inputs["From Max"].default_value = 0.74
    nt.links.new(scr.outputs["Fac"], scr_mask.inputs["Value"])

    # wear = edge broken up by noise, plus scratches and a few patches
    edge_n = N("ShaderNodeMath")
    edge_n.operation = "MULTIPLY"
    nt.links.new(edge.outputs[0], edge_n.inputs[0])
    nt.links.new(fine.outputs["Fac"], edge_n.inputs[1])
    edge_s = N("ShaderNodeMath")
    edge_s.operation = "MULTIPLY"
    edge_s.inputs[1].default_value = 3.4
    nt.links.new(edge_n.outputs[0], edge_s.inputs[0])
    patch = N("ShaderNodeMapRange")
    patch.inputs["From Min"].default_value = 0.68
    patch.inputs["From Max"].default_value = 0.74
    nt.links.new(big.outputs["Fac"], patch.inputs["Value"])
    add1 = N("ShaderNodeMath")
    add1.operation = "ADD"
    nt.links.new(edge_s.outputs[0], add1.inputs[0])
    nt.links.new(scr_mask.outputs[0], add1.inputs[1])
    add2 = N("ShaderNodeMath")
    add2.operation = "ADD"
    add2.use_clamp = True
    nt.links.new(add1.outputs[0], add2.inputs[0])
    nt.links.new(patch.outputs[0], add2.inputs[1])
    wear = N("ShaderNodeMath")
    wear.operation = "GREATER_THAN"
    wear.inputs[1].default_value = 0.5
    nt.links.new(add2.outputs[0], wear.inputs[0])

    paint = N("ShaderNodeMix")
    paint.data_type = "RGBA"
    paint.inputs[6].default_value = (*PAINT, 1)
    paint.inputs[7].default_value = (*PAINT_DARK, 1)
    nt.links.new(big.outputs["Fac"], paint.inputs["Factor"])
    bare = N("ShaderNodeMix")
    bare.data_type = "RGBA"
    bare.inputs[6].default_value = (*METAL, 1)
    bare.inputs[7].default_value = (*RUST, 1)
    rust_amt = N("ShaderNodeMapRange")
    rust_amt.inputs["From Min"].default_value = 0.4
    rust_amt.inputs["From Max"].default_value = 0.7
    nt.links.new(big.outputs["Fac"], rust_amt.inputs["Value"])
    nt.links.new(rust_amt.outputs[0], bare.inputs["Factor"])
    final = N("ShaderNodeMix")
    final.data_type = "RGBA"
    nt.links.new(wear.outputs[0], final.inputs["Factor"])
    nt.links.new(paint.outputs[2], final.inputs[6])
    nt.links.new(bare.outputs[2], final.inputs[7])

    # Roughness: paint 0.45, bare metal 0.3, rust 0.9 (written as grey for the rough bake).
    rough = N("ShaderNodeMix")
    rough.data_type = "FLOAT"
    rough.inputs[2].default_value = 0.3
    rough.inputs[3].default_value = 0.9
    nt.links.new(rust_amt.outputs[0], rough.inputs["Factor"])
    rough_all = N("ShaderNodeMix")
    rough_all.data_type = "FLOAT"
    rough_all.inputs[2].default_value = 0.45
    nt.links.new(wear.outputs[0], rough_all.inputs["Factor"])
    nt.links.new(rough.outputs[0], rough_all.inputs[3])
    # Blender's Mix node keeps float, vector and colour sockets side by side under the same
    # names, so they are picked by index: colour A/B/Result = 6/7/2, float = 2/3/0.
    m["color_socket"] = final.name
    m["color_out"] = 2
    m["rough_socket"] = rough_all.name
    m["rough_out"] = 0
    m["emit_node"] = emit.name
    return m


def bake_object(ob, mat, prefix):
    sc = bpy.context.scene
    ob.data.materials.clear()
    ob.data.materials.append(mat)
    nt = mat.node_tree
    emit = nt.nodes[mat["emit_node"]]
    target = nt.nodes.new("ShaderNodeTexImage")
    for n in nt.nodes:
        n.select = False
    target.select = True
    nt.nodes.active = target
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob

    def run(kind, socket, out_index, size, samples, data):
        img = bpy.data.images.new("bake_" + prefix + "_" + kind, size, size, alpha=False, is_data=data)
        target.image = img
        if socket is not None:
            for l in list(emit.inputs["Color"].links):
                nt.links.remove(l)
            nt.links.new(nt.nodes[socket].outputs[out_index], emit.inputs["Color"])
        sc.cycles.samples = samples
        bpy.ops.object.bake(type=kind)
        px = np.array(img.pixels[:], dtype=np.float32).reshape(size, size, 4)[:, :, :3].copy()
        bpy.data.images.remove(img)
        return px

    # Baked as plain data (no colour conversion), so save_png converts to sRGB only once.
    color = run("EMIT", mat["color_socket"], mat["color_out"], TEX, 16, True)
    rough = run("EMIT", mat["rough_socket"], mat["rough_out"], TEX // 2, 8, True)
    ao = run("AO", None, 0, TEX, 64, True)
    color = color * (0.45 + 0.55 * ao)
    save_png(color, os.path.join(OUT, "tin_%s_color.png" % prefix), srgb=True)
    save_png(rough, os.path.join(OUT, "tin_%s_rough.png" % prefix), srgb=False)
    nt.nodes.remove(target)


def save_png(px, path, srgb):
    h, w, _ = px.shape
    if srgb:   # baked colours are linear; store the PNG in sRGB like any colour texture
        px = np.where(px <= 0.0031308, px * 12.92, 1.055 * np.power(np.clip(px, 0, None), 1 / 2.4) - 0.055)
    # A byte image stores the values as given. (Changing its colour space after writing
    # the pixels would clear them.)
    img = bpy.data.images.new("save_tmp", w, h, alpha=True)
    rgba = np.ones((h, w, 4), dtype=np.float32)
    rgba[:, :, :3] = np.clip(px, 0, 1)
    img.pixels.foreach_set(rgba.ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)
    print("WROTE", path)


def simple_material(name, color, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*color, 1)
    p.inputs["Roughness"].default_value = rough
    return m


def textured_material(name, color_path, rough_path, metallic):
    """For the renders here only; Godot sets its own materials (see pen_box.gd)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(color_path, check_existing=True)
    nt.links.new(tex.outputs["Color"], p.inputs["Base Color"])
    if rough_path:
        rt = nt.nodes.new("ShaderNodeTexImage")
        rt.image = bpy.data.images.load(rough_path, check_existing=True)
        rt.image.colorspace_settings.name = "Non-Color"
        nt.links.new(rt.outputs["Color"], p.inputs["Roughness"])
    p.inputs["Metallic"].default_value = metallic
    if color_path.endswith("lid_logo.png"):
        nt.links.new(tex.outputs["Alpha"], p.inputs["Alpha"])
    return m


# ------------------------------------------------------------------- renders

def render_view(path, cam_pos, look_at, lens, size, open_angle, lid):
    sc = bpy.context.scene
    lid.rotation_euler = (math.radians(open_angle), 0, 0)
    cam_data = bpy.data.cameras.new("cam")
    cam_data.lens = lens
    cam = bpy.data.objects.new("cam", cam_data)
    sc.collection.objects.link(cam)
    cam.location = cam_pos
    direction = Vector(look_at) - Vector(cam_pos)
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    sc.camera = cam
    sc.render.resolution_x = size[0]
    sc.render.resolution_y = size[1]
    sc.render.film_transparent = True
    sc.view_settings.view_transform = "Standard"     # true colours, like the game's
    sc.cycles.samples = 96
    sc.render.filepath = path
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)
    print("RENDERED", path)


def crop_square(path, size):
    """Cuts the picture down to the tin (a square with a small margin), then scales it."""
    img = bpy.data.images.load(path)
    w, h = img.size
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    ys, xs = np.nonzero(px[:, :, 3] > 0.02)
    side = int(max(xs.max() - xs.min(), ys.max() - ys.min()) * 1.06)
    cx, cy = (xs.max() + xs.min()) // 2, (ys.max() + ys.min()) // 2
    x0, y0 = max(cx - side // 2, 0), max(cy - side // 2, 0)
    out = np.zeros((side, side, 4), dtype=np.float32)
    part = px[y0:y0 + side, x0:x0 + side]
    out[:part.shape[0], :part.shape[1]] = part
    bpy.data.images.remove(img)
    small = bpy.data.images.new("crop", side, side, alpha=True)
    small.pixels.foreach_set(out.ravel())
    small.scale(size, size)
    small.filepath_raw = path
    small.file_format = "PNG"
    small.save()
    bpy.data.images.remove(small)


def setup_render_light():
    sc = bpy.context.scene
    world = bpy.data.worlds.new("render_world")
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value = (0.55, 0.55, 0.6, 1)
    bg.inputs["Strength"].default_value = 0.6
    sc.world = world
    sun_data = bpy.data.lights.new("render_sun", "SUN")
    sun_data.energy = 3.0
    sun_data.angle = math.radians(8)
    sun = bpy.data.objects.new("render_sun", sun_data)
    sun.rotation_euler = (math.radians(35), math.radians(-20), math.radians(25))
    sc.collection.objects.link(sun)
    return sun


# ------------------------------------------------------------------- main

def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.render.bake.margin = 8
    sc.render.bake.target = "IMAGE_TEXTURES"
    world = bpy.data.worlds.new("bake_world")
    world.use_nodes = True
    sc.world = world

    root = bpy.data.objects.new("PenBox", None)
    sc.collection.objects.link(root)
    base = build_base()
    lid = build_lid()
    foam = build_foam()
    for ob in (base, lid, foam):
        ob.parent = root
    add_slots(root)

    unwrap(base)
    unwrap(lid)
    # Bake with the lid open, so the inside of the lid is not shaded by the foam below it.
    lid.rotation_euler = (math.radians(-180), 0, 0)
    bake_object(base, bake_material("tin_base_bake", 0.0), "base")
    bake_object(lid, bake_material("tin_lid_bake", 7.3), "lid")
    lid.rotation_euler = (0, 0, 0)
    # The print is added after the bake: in the bake it would shade the lid under it.
    logo = build_logo(lid)

    # Godot replaces these by name (pen_box.gd); they only carry the names.
    for ob, name, col, r in ((base, "tin_base", PAINT, 0.45), (lid, "tin_lid", PAINT, 0.45),
                             (foam, "foam", (0.03, 0.03, 0.035), 0.95), (logo, "lid_logo", (0.1, 0.15, 0.3), 0.6)):
        ob.data.materials.clear()
        ob.data.materials.append(simple_material(name, col, r))

    path = os.path.join(OUT, "pen_box.glb")
    bpy.ops.object.select_all(action="DESELECT")
    for ob in (root, base, lid, foam, logo, *[o for o in bpy.data.objects if o.name.startswith("Slot")]):
        ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True,
                              export_apply=True, export_texcoords=True, export_normals=True,
                              export_materials="EXPORT", export_cameras=False, export_lights=False)
    tris = sum(len(p.vertices) - 2 for o in (base, lid, foam, logo) for p in o.data.polygons)
    print("EXPORTED", path, "triangles", tris)

    # Renders: the small closed tin for the home screen, and (asked for) the open box.
    base.data.materials[0] = textured_material("r_base", os.path.join(OUT, "tin_base_color.png"), os.path.join(OUT, "tin_base_rough.png"), 0.25)
    lid.data.materials[0] = textured_material("r_lid", os.path.join(OUT, "tin_lid_color.png"), os.path.join(OUT, "tin_lid_rough.png"), 0.25)
    logo.data.materials[0] = textured_material("r_logo", os.path.join(OUT, "lid_logo.png"), None, 0.0)
    sun = setup_render_light()
    closed_path = os.path.join(OUT, "pen_box_closed.png")
    render_view(closed_path, g2b(0.7, 3.3, 3.6), g2b(0.0, 0.1, 0.0), 50, (1024, 1024), 0, lid)
    crop_square(closed_path, 512)
    if "--preview" in ARGS:
        d = ARGS[ARGS.index("--preview") + 1]
        os.makedirs(d, exist_ok=True)
        render_view(os.path.join(d, "open.png"), g2b(0.0, 6.5, 1.2), g2b(0.0, 0.0, -1.0), 50, (900, 900), -180, lid)
        render_view(os.path.join(d, "half.png"), g2b(2.5, 3.0, 3.5), g2b(0.0, 0.3, -0.5), 45, (900, 700), -100, lid)
    lid.rotation_euler = (0, 0, 0)
    bpy.data.objects.remove(sun)
    for ob, name in ((base, "tin_base"), (lid, "tin_lid"), (logo, "lid_logo")):
        ob.data.materials[0] = bpy.data.materials[name]
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_PATH)
    print("SAVED", BLEND_PATH)


main()
