# Flicks each pen alone in the middle of the desk and prints how it moves.
# rest_s: -1 = still moving after 10 s, -2 = fell off the desk
# godot --headless --fixed-fps 120 --script res://tests/tools/measure_pens.gd [-- pen_id ...]
extends SceneTree

const PULLS: Array[float] = [1.2, 2.0, 3.0, 4.0]
const PEN_SCENE := preload("res://match/pen.tscn")


func _initialize() -> void:
	root.add_child(load("res://match/desk_body.tscn").instantiate())
	var ids := OS.get_cmdline_user_args()
	if ids.is_empty():
		for f in DirAccess.get_files_at("res://data/pens/"):
			if f.ends_with(".tres"):
				ids.append(f.get_basename())
	print("pen            hit    pull  power  slide  turn°  rest_s  rolled°")
	for id in ids:
		var data: PenData = load("res://data/pens/%s.tres" % id)
		for hit in [0.0, 0.7]:
			for pull in PULLS:
				var r: Dictionary = await _shot(data, pull, hit)
				print("%-14s %-5s  %4.1f  %5.2f  %5.2f  %5.0f  %6.2f  %6.0f" % [id, "mid" if hit == 0.0 else "end", pull,
					PenPhysics.power_for_pull(pull), r.slide, r.turn, r.rest, r.roll])
	quit(0)


func _shot(data: PenData, pull: float, hit: float) -> Dictionary:
	var pen: Pen = PEN_SCENE.instantiate()
	pen.data = data
	root.add_child(pen)
	pen.place(Vector2(0, 2.5), 0.0)
	for i in 30:
		await physics_frame
	var start := pen.global_position
	var start_yaw := pen.global_basis.x
	# Push sideways (towards -Z, across the pen) at a point along the pen.
	var impulse := Vector3(0, 0, -1) * PenPhysics.impulse_for_pull(pull, data.mass)
	pen.flick(pen.axis_point(hit), impulse)
	var watch := PenWatch.new([pen] as Array[Pen])
	var t := 0.0
	var roll := 0.0
	var last_up := pen.global_basis.y
	while t < 10.0:
		await physics_frame
		var dt := 1.0 / Engine.physics_ticks_per_second
		t += dt
		roll += rad_to_deg(last_up.angle_to(pen.global_basis.y))
		last_up = pen.global_basis.y
		watch.step(dt)
		if watch.is_stopped() or pen.is_out():
			break
	var end := pen.global_position
	var slide := Vector2(end.x - start.x, end.z - start.z).length()
	var x_now := pen.global_basis.x
	var turn := rad_to_deg(Vector2(start_yaw.x, start_yaw.z).angle_to(Vector2(x_now.x, x_now.z)))
	var rest := t - PenPhysics.STOP_TIME if watch.is_stopped() else (-2.0 if pen.is_out() else -1.0)
	pen.queue_free()
	await physics_frame
	return {slide = slide, turn = absf(turn), rest = rest, roll = roll}
