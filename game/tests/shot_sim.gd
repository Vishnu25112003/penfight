class_name ShotSim
extends RefCounted
## Fires random shots on a desk and checks that no pen passes through another
## pen or through the desk, and that every shot comes to rest in time.
## Used by the test runner (few shots) and tests/pen_stress.gd (1,000 shots).

const PEN_SCENE := preload("res://match/pen.tscn")
const SAMPLES: Array[float] = [-1.0, -0.5, 0.0, 0.5, 1.0]
const REST_LIMIT := 6.0

var tree: SceneTree
var rng := RandomNumberGenerator.new()
var pen_types: Array[PenData] = []
var desk: Node

var shots := 0
var pass_through := 0
var through_desk := 0
var too_slow := 0
var longest_rest := 0.0
var failures: Array[String] = []
## Set to a shot number to print its first frames (for debugging).
var trace_shot := -1


func _init(scene_tree: SceneTree, seed_value: int) -> void:
	tree = scene_tree
	rng.seed = seed_value
	for f in DirAccess.get_files_at("res://data/pens/"):
		if f.ends_with(".tres"):
			pen_types.append(load("res://data/pens/" + f))
	desk = load("res://match/desk_body.tscn").instantiate()
	tree.root.add_child(desk)


func free_desk() -> void:
	desk.queue_free()


func run(count: int) -> void:
	for i in count:
		await shot()


func failed() -> int:
	return pass_through + through_desk + too_slow


func shot() -> void:
	shots += 1
	var pens := _make_pens(rng.randi_range(2, 4))
	for i in 3:
		await tree.physics_frame
	var shooter := pens[0]
	var dir := _aim(shooter, pens[1])
	var pull := rng.randf_range(0.5, PenPhysics.MAX_PULL)
	var hit := rng.randf_range(-0.9, 0.9)
	shooter.flick(shooter.axis_point(hit), dir * PenPhysics.impulse_for_pull(pull, shooter.data.mass))
	var label := "shot %d (pull %.2f, hit %.2f, %s)" % [shots, pull, hit,
		", ".join(pens.map(func(p: Pen) -> String: return p.data.id))]

	var watch := PenWatch.new(pens)
	var prev := _snapshot(pens)
	var t := 0.0
	var dt := 1.0 / Engine.physics_ticks_per_second
	var bad_pair := false
	var bad_desk := false
	while true:
		await tree.physics_frame
		t += dt
		watch.step(dt)
		var now := _snapshot(pens)
		var crossed := _passed_through(pens, prev, now, watch)
		if not bad_pair and crossed != "":
			bad_pair = true
			pass_through += 1
			failures.append("pen through pen: %s at %.3f s: %s" % [label, t, crossed])
		var in_desk := _inside_desk(pens, watch)
		if not bad_desk and in_desk != "":
			bad_desk = true
			through_desk += 1
			failures.append("pen through desk: %s at %.3f s: %s" % [label, t, in_desk])
		prev = now
		if shots == trace_shot and (t < 0.2 or fmod(t, 0.5) < dt * 0.5):
			_trace(pens, t)
		if watch.is_stopped():
			longest_rest = maxf(longest_rest, t)
			break
		if t > REST_LIMIT:
			too_slow += 1
			var moving: Array[String] = []
			for p in watch.pens_in_play():
				if not p.is_still():
					moving.append("%s at (%.2f, %.3f, %.2f) v=%.3f w=%.3f" % [p.data.id, p.global_position.x,
						p.global_position.y, p.global_position.z, p.linear_velocity.length(), p.angular_velocity.length()])
			failures.append("not at rest after %.0f s: %s; moving: %s" % [REST_LIMIT, label, ", ".join(moving)])
			break
	for p in pens:
		p.queue_free()
	await tree.physics_frame


func _make_pens(n: int) -> Array[Pen]:
	var pens: Array[Pen] = []
	var half := PenPhysics.DESK_SIZE * 0.5 - Vector2(0.8, 0.8)
	var placed: Array[PackedVector2Array] = []
	while pens.size() < n:
		var pos := Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		var yaw := rng.randf_range(-PI, PI)
		var ends := _ends_2d(pos, yaw)
		var clear := true
		for other in placed:
			if _segment_distance(ends[0], ends[1], other[0], other[1]) < 0.35:
				clear = false
				break
		if not clear:
			continue
		placed.append(ends)
		var pen: Pen = PEN_SCENE.instantiate()
		pen.data = pen_types[rng.randi() % pen_types.size()]
		tree.root.add_child(pen)
		pen.place(pos, yaw)
		pens.append(pen)
	return pens


## Mostly aimed near another pen so that pens hit each other often.
func _aim(from: Pen, at: Pen) -> Vector3:
	if rng.randf() < 0.3:
		var a := rng.randf_range(-PI, PI)
		return Vector3(cos(a), 0, sin(a))
	var d := at.global_position - from.global_position
	d.y = 0
	return d.normalized().rotated(Vector3.UP, rng.randf_range(-0.4, 0.4))


func _snapshot(pens: Array[Pen]) -> Array:
	var s := []
	for p in pens:
		var pts := PackedVector3Array()
		for t in SAMPLES:
			pts.append(p.core_point(t))
		s.append({xf = p.global_transform, pts = pts})
	return s


## A sample point of pen A crossed the long side of pen B between two frames,
## at the same height, without coming close enough to touch it.
## Returns a description of the first such case, or "" if none.
func _passed_through(pens: Array[Pen], prev: Array, now: Array, watch: PenWatch) -> String:
	for a in pens.size():
		for b in pens.size():
			if a == b or pens[a] in watch.out_pens or pens[b] in watch.out_pens:
				continue
			var ra := pens[a].data.radius
			var db := pens[b].data
			var rb := maxf(db.radius, db.cap_radius if db.shape == PenData.Shape.BIG_CAP else 0.0)
			var touch := ra + rb + 0.03
			var inv0: Transform3D = prev[b].xf.affine_inverse()
			var inv1: Transform3D = now[b].xf.affine_inverse()
			for i in SAMPLES.size():
				var p0: Vector3 = inv0 * prev[a].pts[i]
				var p1: Vector3 = inv1 * now[a].pts[i]
				var half := db.length * 0.5
				if absf(p0.x) > half or absf(p1.x) > half:
					continue
				if absf(p0.y) > ra + rb or absf(p1.y) > ra + rb:
					continue
				var who := "%s point %.1f vs %s" % [pens[a].data.id, SAMPLES[i], db.id]
				if signf(p0.z) != signf(p1.z) and absf(p0.z) > touch and absf(p1.z) > touch:
					return "%s crossed from z=%.3f to %.3f (y %.3f to %.3f)" % [who, p0.z, p1.z, p0.y, p1.y]
				# Deep inside the other pen's core.
				if Vector2(p1.y, p1.z).length() < db.radius * 0.4:
					return "%s deep inside at (%.3f, %.3f, %.3f)" % [who, p1.x, p1.y, p1.z]
	return ""


## A pen's axis is inside the desk slab, well away from the edges.
## Returns a description of the first such pen, or "" if none.
func _inside_desk(pens: Array[Pen], watch: PenWatch) -> String:
	var half := PenPhysics.DESK_SIZE * 0.5 - Vector2(0.15, 0.15)
	for p in pens:
		if p in watch.out_pens:
			continue
		for t in SAMPLES:
			var q := p.core_point(t)
			if absf(q.x) < half.x and absf(q.z) < half.y:
				if q.y < PenPhysics.DESK_TOP_Y - 0.02 and q.y > PenPhysics.DESK_TOP_Y - PenPhysics.DESK_THICKNESS + 0.02:
					return "%s point %.1f at (%.2f, %.3f, %.2f), v=%.1f, w=%.1f" % [p.data.id, t, q.x, q.y, q.z,
						p.linear_velocity.length(), p.angular_velocity.length()]
	return ""


func _trace(pens: Array[Pen], t: float) -> void:
	var parts: Array[String] = []
	for p in pens:
		var lo := INF
		for k in SAMPLES:
			lo = minf(lo, p.core_point(k).y)
		parts.append(("Z" if p.sleeping else "") + "%s low=%.3f v=(%.1f,%.1f,%.1f) w=%.0f" % [p.data.id.substr(0, 6), lo,
			p.linear_velocity.x, p.linear_velocity.y, p.linear_velocity.z, p.angular_velocity.length()] + " w=%s ax=%s" % [p.angular_velocity.snapped(Vector3.ONE * 0.1), p.global_basis.x.snapped(Vector3.ONE * 0.01)])
	print("t=%.3f  %s" % [t, " | ".join(parts)])


static func _ends_2d(pos: Vector2, yaw: float) -> PackedVector2Array:
	var dir := Vector2(cos(yaw), -sin(yaw)) * 0.75
	return PackedVector2Array([pos - dir, pos + dir])


static func _segment_distance(a0: Vector2, a1: Vector2, b0: Vector2, b1: Vector2) -> float:
	var d := INF
	for p in [a0, a1]:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, b0, b1)))
	for p in [b0, b1]:
		d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a0, a1)))
	if Geometry2D.segment_intersects_segment(a0, a1, b0, b1) != null:
		d = 0.0
	return d
