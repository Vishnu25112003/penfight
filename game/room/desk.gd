@tool
class_name Desk
extends Node3D
## The play desk: the wooden top with its marks, the black frame, and a collision box
## exactly the size of the visible top (top face at y = 0).
## Models and textures come from blender/build_desk.py.

const MODELS := {false: "res://room/desk/desk.glb", true: "res://room/desk/desk_wide.glb"}
## How many marks layouts each size has (marks_<size>_<n>.png).
const MARKS_COUNT := {false: 2, true: 1}

const PHYS := preload("res://match/pen_physics.gd")

## The wide desk is for 4 to 6 players.
@export var wide := false:
	set(v):
		if v == wide and _top != null:
			return            # rebuilding the same desk is wasted work (and the engine warns)
		wide = v
		_rebuild()
## Which carved marks to show: 0 = a clean desk, 1 or more = one of the layouts.
@export_range(0, 2) var marks := 1:
	set(v):
		marks = v
		_apply_marks()

## The rectangle last sent to the pens' shadow shader: centre x, z and half size x, z.
var shadow_rect := Vector4.ZERO
var _top: MeshInstance3D
var _top_surface := 0
static var _wood: StandardMaterial3D
static var _apron: StandardMaterial3D
static var _edge: StandardMaterial3D
static var _metal: StandardMaterial3D


func _ready() -> void:
	_rebuild()


## Width (x) and depth (z) of the top.
var size: Vector2:
	get:
		return PHYS.DESK_SIZE_WIDE if wide else PHYS.DESK_SIZE


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var body := StaticBody3D.new()
	body.name = "Body"
	body.collision_layer = PHYS.LAYER_DESK
	body.collision_mask = 0
	var pm := PhysicsMaterial.new()
	pm.friction = 1.0
	pm.bounce = 0.0
	body.physics_material_override = pm
	var shape := CollisionShape3D.new()
	shape.name = "Shape"
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, PHYS.DESK_THICKNESS, size.y)
	shape.shape = box
	shape.position.y = PHYS.DESK_TOP_Y - PHYS.DESK_THICKNESS / 2
	body.add_child(shape)
	add_child(body)

	_publish_rect()
	var model: Node3D = load(MODELS[wide]).instantiate()
	model.name = "Model"
	add_child(model)
	_style(model)
	_apply_marks()


## Tells the pens' shadow shader where the desk top is, so shadows stop at its edges.
func _publish_rect() -> void:
	var c := global_position
	shadow_rect = Vector4(c.x, c.z, size.x / 2.0, size.y / 2.0)
	RenderingServer.global_shader_parameter_set(&"desk_rect", shadow_rect)


func _style(model: Node) -> void:
	_make_materials()
	_top = null
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		# The desk's shadow on the floor is baked into the room's lightmap, so the desk
		# casts no live shadow. Its top still receives the pens' shadows.
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if String(mi.name).ends_with("_top"):
			_top = mi
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			var mname := m.resource_name if m else ""
			if mname == "desk_wood":
				_top_surface = i
				mi.set_surface_override_material(i, _wood.duplicate())   # own copy, so marks can differ
			elif mname == "desk_edge":
				mi.set_surface_override_material(i, _edge)
			elif mname == "desk_apron":
				mi.set_surface_override_material(i, _apron)
			else:
				mi.set_surface_override_material(i, _metal)


func _apply_marks() -> void:
	if _top == null:
		return
	var m := _top.get_surface_override_material(_top_surface) as StandardMaterial3D
	var n := clampi(marks, 0, MARKS_COUNT[wide])
	m.detail_enabled = n > 0
	if n > 0:
		m.detail_albedo = load("res://room/desk/marks_%s_%d.png" % ["wide" if wide else "standard", n])


static func _make_materials() -> void:
	if _wood:
		return
	_wood = StandardMaterial3D.new()
	_wood.resource_name = "desk_wood"
	_wood.albedo_texture = load("res://room/desk/wood_albedo.png")
	_wood.roughness_texture = load("res://room/desk/wood_rough.png")
	_wood.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	_wood.normal_enabled = true
	_wood.normal_texture = load("res://room/desk/wood_normal.png")
	_wood.normal_scale = 0.7
	_wood.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_wood.detail_uv_layer = BaseMaterial3D.DETAIL_UV_2
	_wood.detail_blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	_edge = StandardMaterial3D.new()
	_edge.resource_name = "desk_edge"
	_edge.albedo_texture = _wood.albedo_texture
	_edge.albedo_color = Color(0.62, 0.5, 0.42)
	_edge.roughness = 0.65
	_apron = StandardMaterial3D.new()
	_apron.resource_name = "desk_apron"
	_apron.albedo_texture = _wood.albedo_texture
	_apron.albedo_color = Color(0.55, 0.42, 0.34)
	_apron.roughness = 0.7
	_metal = StandardMaterial3D.new()
	_metal.resource_name = "desk_metal"
	_metal.albedo_color = Color(0.06, 0.06, 0.065)
	_metal.metallic = 0.5
	_metal.roughness = 0.45
