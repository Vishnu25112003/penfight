class_name Pen
extends RigidBody3D
## A pen on the desk. Builds its collision shape from PenData and shows the pen's model
## (or placeholder shapes when there is none), with a flat shadow on the desk and a band
## in the player's colour.

const SHADOW_SHADER := preload("res://match/pen_shadow.gdshader")

@export var data: PenData:
	set(value):
		data = value
		if is_inside_tree():
			apply_data()

## The player's colour, shown on the pen's band.
@export var band_color := Color.WHITE:
	set(value):
		band_color = value
		_apply_band()

## Another player has the same pen: a wide sleeve in the player's colour as well, because the
## band alone is a few pixels on a phone. Only looks: shapes and weight stay the same.
@export var sleeved := false:
	set(value):
		sleeved = value
		_update_sleeve()

const SLEEVE_FROM := -0.42              # along the pen, towards the tip; covers the band
const SLEEVE_TO := 0.16

var _sleeve: MeshInstance3D
var _parts: Array[Node3D] = []
var _band_material: StandardMaterial3D
## One merged shadow mesh per pen model, shared by every pen of that kind.
static var _shadow_meshes := {}
static var _shadow_material: ShaderMaterial
var _calm_time := 0.0


func _ready() -> void:
	continuous_cd = true
	can_sleep = true
	collision_layer = PenPhysics.LAYER_PENS
	collision_mask = PenPhysics.LAYER_DESK | PenPhysics.LAYER_PENS | PenPhysics.LAYER_FLOOR
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	if data:
		apply_data()


## Rebuilds shapes and physics values from data. Safe to call while running.
func apply_data() -> void:
	_sleeve = null
	for p in _parts:
		remove_child(p)
		p.queue_free()
	_parts.clear()

	mass = data.mass
	linear_damp = data.linear_damp
	angular_damp = data.angular_damp
	var mat := PhysicsMaterial.new()
	mat.friction = data.friction
	mat.bounce = data.bounce
	physics_material_override = mat
	center_of_mass = Vector3(data.balance * data.length, 0.0, 0.0)

	match data.shape:
		PenData.Shape.CAPSULE:
			_add_capsule(data.radius, data.length, 0.0, data.body_color)
		PenData.Shape.TRIANGLE:
			_add_triangle()
		PenData.Shape.BIG_CAP:
			var barrel := data.length - data.cap_length
			_add_capsule(data.radius, barrel, -data.cap_length * 0.5, data.body_color)
			_add_cylinder(data.cap_radius, data.cap_length,
				data.length * 0.5 - data.cap_length * 0.5, data.cap_color)
	if data.model:
		_use_model()
	elif data.shape != PenData.Shape.BIG_CAP:
		_add_cap_mark()
	_update_sleeve()
	sleeping = false


## Something was hit: other is the body (a Pen, the desk, the floor), strength the
## change of speed it caused (units/s), at the contact point. Only reported when
## report_impacts is on (sounds use it).
signal impact(other: Object, strength: float, at: Vector3)
## A pen resting or sliding pushes about 0.5 into the desk each step; hits are above this.
const IMPACT_MIN := 1.0
## Turn on to get `impact` and `touching_desk` (needs contact reports, which cost a little).
var report_impacts := false:
	set(v):
		report_impacts = v
		contact_monitor = v
		max_contacts_reported = 6 if v else 0
## True when the pen touched the desk top in the last physics step (with report_impacts).
var touching_desk := false


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if data == null:
		return
	if report_impacts:
		_report_contacts(state)
	var w := state.angular_velocity
	if data.roll_damp > 0.0:
		var axis := state.transform.basis.x.normalized()
		var roll := axis * w.dot(axis)
		w -= roll * minf(data.roll_damp * state.step, 1.0)
	var v := state.linear_velocity
	if v.length() < PenPhysics.SETTLE_LINEAR and w.length() < PenPhysics.SETTLE_ANGULAR:
		_calm_time += state.step
	else:
		_calm_time = 0.0
	if _calm_time > PenPhysics.SETTLE_SLEEP_TIME:
		# Keep asking for sleep while calm: touching pens sleep as one group,
		# so an awake neighbour would otherwise wake this pen straight away.
		state.linear_velocity = Vector3.ZERO
		state.angular_velocity = Vector3.ZERO
		state.sleeping = true
		return
	if _calm_time > PenPhysics.SETTLE_TIME:
		var keep := maxf(1.0 - PenPhysics.SETTLE_DAMP * state.step, 0.0)
		v *= keep
		w *= keep
	state.angular_velocity = w.limit_length(PenPhysics.MAX_SPIN)
	state.linear_velocity = v.limit_length(PenPhysics.MAX_SPEED)


func _report_contacts(state: PhysicsDirectBodyState3D) -> void:
	touching_desk = false
	var strongest := {}
	for i in state.get_contact_count():
		var other := state.get_contact_collider_object(i)
		if other is CollisionObject3D and (other as CollisionObject3D).collision_layer & PenPhysics.LAYER_DESK:
			touching_desk = true
		var s := state.get_contact_impulse(i).length() / maxf(data.mass, 0.01)
		if s >= IMPACT_MIN and s > strongest.get(other, [0.0])[0]:
			strongest[other] = [s, state.get_contact_collider_position(i)]
	for other in strongest:
		impact.emit(other, strongest[other][0], strongest[other][1])


## Pushes the pen at a point on the desk. The push moves the pen as if through
## its balance point, and turns it by the off-centre distance times spin_factor.
## The point is moved to the pen's height so the push never tips it.
func flick(world_point: Vector3, impulse: Vector3) -> void:
	sleeping = false
	_calm_time = 0.0
	var p := world_point
	p.y = balance_point().y
	apply_central_impulse(impulse)
	apply_torque_impulse((p - balance_point()).cross(impulse) * PenPhysics.spin_factor)


func is_still() -> bool:
	return sleeping or (linear_velocity.length() < PenPhysics.STOP_LINEAR
		and angular_velocity.length() < PenPhysics.STOP_ANGULAR)


func is_out() -> bool:
	return balance_point().y < PenPhysics.DESK_TOP_Y - PenPhysics.OUT_DEPTH


func balance_point() -> Vector3:
	return global_transform * center_of_mass


## A point on the pen's axis. t = -1 is the back end, +1 the cap end.
func axis_point(t: float) -> Vector3:
	return global_transform * Vector3(t * data.length * 0.5, 0.0, 0.0)


## A point on the centre line, stopping where the rounded ends begin.
## Used to check that the solid part of the pen never enters the desk.
func core_point(t: float) -> Vector3:
	var reach := data.length * 0.5 - data.radius
	return global_transform * Vector3(t * reach, 0.0, 0.0)


## Lowest height of the pen's middle when lying flat, used to place pens on the desk.
func rest_height() -> float:
	match data.shape:
		PenData.Shape.TRIANGLE:
			return data.radius * 0.5
		PenData.Shape.BIG_CAP:
			return data.cap_radius
	return data.radius


## Places the pen flat on the desk. Use only before the shot, never during one.
func place(pos_xz: Vector2, yaw: float) -> void:
	set_pose(Transform3D(Basis(Vector3.UP, yaw), Vector3(pos_xz.x, PenPhysics.DESK_TOP_Y + rest_height() + 0.002, pos_xz.y)))


## Puts the pen exactly at a pose, at rest (placing, or carrying on a kept match).
func set_pose(t: Transform3D) -> void:
	global_transform = t
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, t)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	sleeping = false
	_calm_time = 0.0
	reset_physics_interpolation()


func _add_capsule(r: float, length: float, x: float, color: Color) -> void:
	var cs := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = r
	shape.height = length
	cs.shape = shape
	cs.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0, 0))
	_add_part(cs)
	var mi := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = r
	mesh.height = length
	mesh.radial_segments = 16
	mesh.rings = 4
	mi.mesh = mesh
	mi.material_override = _material(color)
	mi.transform = cs.transform
	_add_part(mi)


func _add_cylinder(r: float, length: float, x: float, color: Color) -> void:
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = r
	shape.height = length
	cs.shape = shape
	cs.transform = Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0, 0))
	_add_part(cs)
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = length
	mesh.radial_segments = 16
	mi.mesh = mesh
	mi.material_override = _material(color)
	mi.transform = cs.transform
	_add_part(mi)


func _add_triangle() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = data.radius
	mesh.bottom_radius = data.radius
	mesh.height = data.length
	mesh.radial_segments = 3
	mesh.rings = 0
	# Axis Y -> X, then turn so one flat side faces down.
	var basis := Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.UP, PI / 6.0)
	var cs := CollisionShape3D.new()
	cs.shape = mesh.create_convex_shape(true, false)
	cs.transform = Transform3D(basis, Vector3.ZERO)
	_add_part(cs)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _material(data.body_color)
	mi.transform = cs.transform
	_add_part(mi)


## A coloured band at the cap end so the pen's direction is visible.
func _add_cap_mark() -> void:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	var r := data.radius * 1.08
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = data.length * 0.22
	mesh.radial_segments = 3 if data.shape == PenData.Shape.TRIANGLE else 16
	mi.mesh = mesh
	mi.material_override = _material(data.cap_color)
	var basis := Basis(Vector3.BACK, PI * 0.5)
	if data.shape == PenData.Shape.TRIANGLE:
		basis = basis * Basis(Vector3.UP, PI / 6.0)
	mi.transform = Transform3D(basis, Vector3(data.length * 0.39, 0, 0))
	_add_part(mi)


## Replaces the placeholder meshes with the pen's model, then adds its shadow.
func _use_model() -> void:
	for p in _parts.duplicate():
		if p is MeshInstance3D:
			_parts.erase(p)
			remove_child(p)
			p.queue_free()
	var model: Node3D = data.model.instantiate()
	model.name = "Model"
	_add_part(model)
	_band_material = null
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i)
			if m and m.resource_name.begins_with("band_"):
				_band_material = (m as StandardMaterial3D).duplicate()
				mi.set_surface_override_material(i, _band_material)
	_apply_band()
	var shadow := MeshInstance3D.new()
	shadow.name = "Shadow"
	shadow.mesh = _shadow_mesh(model)
	shadow.material_override = _get_shadow_material()
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The flattened shadow reaches beyond the pen's own box.
	shadow.extra_cull_margin = 2.0
	_add_part(shadow)


func _apply_band() -> void:
	if _band_material:
		_band_material.albedo_color = band_color
	if _sleeve:
		(_sleeve.material_override as StandardMaterial3D).albedo_color = band_color


func _update_sleeve() -> void:
	if _sleeve:
		_parts.erase(_sleeve)
		_sleeve.free()
		_sleeve = null
	if not sleeved or data == null or not is_inside_tree():
		return
	var three_sided := data.shape == PenData.Shape.TRIANGLE
	var mesh := CylinderMesh.new()
	# Three flat sides need more room: the real barrel is rounded at its corners.
	mesh.top_radius = data.radius * (1.4 if three_sided else 1.12)
	mesh.bottom_radius = mesh.top_radius
	mesh.height = SLEEVE_TO - SLEEVE_FROM
	mesh.radial_segments = 3 if three_sided else 16
	mesh.rings = 0
	_sleeve = MeshInstance3D.new()
	_sleeve.name = "Sleeve"
	_sleeve.mesh = mesh
	_sleeve.material_override = _material(band_color)
	_sleeve.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var basis := Basis(Vector3.BACK, PI * 0.5)
	if three_sided:
		basis = basis * Basis(Vector3.UP, PI / 6.0)
	_sleeve.transform = Transform3D(basis, Vector3((SLEEVE_FROM + SLEEVE_TO) * 0.5, 0, 0))
	_add_part(_sleeve)


## All of the model's surfaces merged into one mesh, so the shadow is one draw.
func _shadow_mesh(model: Node3D) -> ArrayMesh:
	if _shadow_meshes.has(data.id):
		return _shadow_meshes[data.id]
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var xf := _relative_transform(model, mi)
		for i in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(i)
			var base := verts.size()
			for v: Vector3 in arr[Mesh.ARRAY_VERTEX]:
				verts.append(xf * v)
			var src: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			if src.is_empty():
				for k in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
					idx.append(base + k)
			else:
				for k in src:
					idx.append(base + k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_shadow_meshes[data.id] = mesh
	return mesh


static func _relative_transform(root: Node3D, n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur and cur != root:
		xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _get_shadow_material() -> ShaderMaterial:
	if _shadow_material == null:
		_shadow_material = ShaderMaterial.new()
		_shadow_material.shader = SHADOW_SHADER
	return _shadow_material


func _add_part(n: Node3D) -> void:
	add_child(n)
	_parts.append(n)


func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.45
	return m
