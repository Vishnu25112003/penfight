class_name Pen
extends RigidBody3D
## A pen on the desk. Builds its collision shape and a placeholder mesh from PenData.

@export var data: PenData:
	set(value):
		data = value
		if is_inside_tree():
			apply_data()

var _parts: Array[Node3D] = []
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
	if data.shape != PenData.Shape.BIG_CAP:
		_add_cap_mark()
	sleeping = false


func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if data == null:
		return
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
	var t := Transform3D(Basis(Vector3.UP, yaw), Vector3(pos_xz.x, PenPhysics.DESK_TOP_Y + rest_height() + 0.002, pos_xz.y))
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


func _add_part(n: Node3D) -> void:
	add_child(n)
	_parts.append(n)


func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.45
	return m
