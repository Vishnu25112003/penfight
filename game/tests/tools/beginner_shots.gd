# Pretend beginners: from the real 2-player start, each has three tries at a sensible shot.
# A try has a random pull (0 to full unless given, so some are too weak or cancel), a random spot along the
# pen and an aiming error (normal, in degrees). Nobody learns between tries. This is a guess at
# a beginner, not a real one: it checks that the aim forgives bad shots, not that people
# understand what to do.
# Sensible = the rival's pen moves at least 1 cm. "kept" = and the shooter's pen stays on the desk.
# godot --headless --fixed-fps 240 --script res://tests/tools/beginner_shots.gd [-- people error_deg seed min_pull max_pull]
extends SceneTree

const PEN_SCENE := preload("res://match/pen.tscn")
const TRIES := 3
const MOVED := 0.1
# Loaded by path once running: these scripts need the autoloads.
var desk_script: GDScript
var aim_script: GDScript
var min_pull := 0.0
var max_pull := PenPhysics.MAX_PULL
var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var people := int(args[0]) if args.size() > 0 else 100
	var error_deg := float(args[1]) if args.size() > 1 else 20.0
	rng.seed = int(args[2]) if args.size() > 2 else 1
	min_pull = float(args[3]) if args.size() > 3 else min_pull
	max_pull = float(args[4]) if args.size() > 4 else max_pull
	await process_frame
	desk_script = load("res://match/match_desk.gd")
	aim_script = load("res://match/flick_aim.gd")
	root.add_child(load("res://match/desk_body.tscn").instantiate())
	var types: Array[PenData] = []
	for f in DirAccess.get_files_at("res://data/pens/"):
		if f.ends_with(".tres"):
			types.append(load("res://data/pens/" + f))
	var hit := 0
	var kept := 0
	var first := 0
	var tries := 0
	for person in people:
		var mine := types[person % types.size()]
		var got_hit := false
		var got_kept := false
		for k in TRIES:
			var r := await _try(mine, types[rng.randi() % types.size()], error_deg)
			tries += 1
			if r.moved and k == 0:
				first += 1
			got_hit = got_hit or r.moved
			got_kept = got_kept or (r.moved and not r.fell)
		hit += int(got_hit)
		kept += int(got_kept)
	print("BEGINNERS pull=%.1f-%.1f error=%.0f people=%d first_try=%d within_3=%d within_3_kept=%d shots=%d" % [min_pull, max_pull, error_deg, people, first, hit, kept, tries])
	quit(0)


func _try(mine: PenData, other: PenData, error_deg: float) -> Dictionary:
	var pens: Array[Pen] = []
	for i in 2:
		var pen: Pen = PEN_SCENE.instantiate()
		pen.data = [mine, other][i]
		root.add_child(pen)
		var s: Dictionary = desk_script.call("spot", i, 2, PenPhysics.DESK_SIZE)
		pen.place(s.pos, s.yaw)
		pens.append(pen)
	for i in 10:
		await physics_frame
	var pull := rng.randf_range(min_pull, max_pull)
	var out := {moved = false, fell = false}
	if pull >= float(aim_script.get_script_constant_map()["CANCEL_PULL"]):
		var start := pens[1].global_position
		var dir := start - pens[0].global_position
		dir.y = 0.0
		dir = dir.normalized().rotated(Vector3.UP, deg_to_rad(rng.randfn(0.0, error_deg)))
		aim_script.call("apply_flick", pens[0], pens[0].axis_point(rng.randf_range(-0.9, 0.9)), dir, pull)
		var watch := PenWatch.new(pens)
		for i in 240 * 6:
			await physics_frame
			watch.step(1.0 / 240.0)
			if watch.is_stopped():
				break
		out.moved = pens[1].global_position.distance_to(start) >= MOVED
		out.fell = pens[0].is_out()
	for p in pens:
		p.queue_free()
	await physics_frame
	return out
