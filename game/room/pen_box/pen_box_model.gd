class_name PenBoxModel
extends Node3D
## The orange tin that holds the player's pens (Plan/Art/Pen Box Model.md). Built by
## blender/build_pen_box.py. The lid turns on its hinge: open_amount 0 = shut,
## 1 = open flat behind the base. Slot1..Slot7 mark where pens lie in the foam.
## The print inside the lid is LOGO (lid_logo.png): replace that file to change it.

signal opened
signal closed

const LOGO := "res://room/pen_box/lid_logo.png"
const OPEN_DEGREES := 180.0
## Opening is a smooth swing to flat; closing falls shut a little faster.
const OPEN_TIME := 0.7
const CLOSE_TIME := 0.45
const SLOTS := 7

@export_range(0.0, 1.0) var open_amount := 0.0:
	set(v):
		open_amount = clampf(v, 0.0, 1.0)
		_apply_lid()

var lid: Node3D
var _slots: Array[Node3D] = []
var _tween: Tween

static var _materials := {}


func _ready() -> void:
	var model := get_node("Model")
	lid = model.find_child("Lid", true, false) as Node3D
	for i in SLOTS:
		_slots.append(model.find_child("Slot%d" % (i + 1), true, false) as Node3D)
	_make_materials()
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.name == &"LidLogo":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # a print, not a sheet
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			var mname := m.resource_name if m else ""
			if _materials.has(mname):
				mi.set_surface_override_material(i, _materials[mname])
	_apply_lid()


func is_open() -> bool:
	return open_amount >= 1.0


func is_moving() -> bool:
	return _tween != null and _tween.is_running()


## Swings the lid open. With reduce motion it opens at once.
func open() -> void:
	_swing(1.0, OPEN_TIME, opened)


func close() -> void:
	_swing(0.0, CLOSE_TIME, closed)


## Where a pen lies in slot i (0 to 6), in this node's space. The pen's long axis is x.
func slot_transform(i: int) -> Transform3D:
	return global_transform.affine_inverse() * _slots[i].global_transform


func slot_count() -> int:
	return _slots.size()


func _swing(to: float, time: float, done: Signal) -> void:
	if _tween:
		_tween.kill()
	if Motion.reduce_motion or not is_inside_tree():
		open_amount = to
		done.emit()
		return
	_tween = create_tween()
	var t := maxf(time * absf(to - open_amount), 0.05)
	var step := _tween.tween_property(self, "open_amount", to, t)
	if to > open_amount:
		step.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	else:
		step.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_callback(done.emit)


func _apply_lid() -> void:
	if lid:
		lid.rotation.x = -deg_to_rad(OPEN_DEGREES) * open_amount


static func _make_materials() -> void:
	if not _materials.is_empty():
		return
	for part in ["base", "lid"]:
		var m := StandardMaterial3D.new()
		m.resource_name = "tin_" + part
		m.albedo_texture = load("res://room/pen_box/tin_%s_color.png" % part)
		m.roughness_texture = load("res://room/pen_box/tin_%s_rough.png" % part)
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.metallic = 0.25
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_materials[m.resource_name] = m
	var foam := StandardMaterial3D.new()
	foam.resource_name = "foam"
	foam.albedo_color = Color(0.075, 0.075, 0.085)
	foam.roughness = 1.0
	_materials["foam"] = foam
	var logo := StandardMaterial3D.new()
	logo.resource_name = "lid_logo"
	logo.albedo_texture = load(LOGO)
	logo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	logo.roughness = 0.6
	logo.metallic = 0.1
	logo.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_materials["lid_logo"] = logo
