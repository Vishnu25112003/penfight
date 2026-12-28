# Runs every test and exits with 1 if any fail.
# godot --headless --path game --fixed-fps 240 --script res://tests/test_runner.gd
# (--fixed-fps 240 runs the physics as fast as possible instead of in real time.)
extends SceneTree

const TESTS: Array[String] = [
	"test_project_settings",
	"test_physics_layers",
	"test_gravity_matches_world_scale",
	"test_app_switches_screens",
	"test_app_rejects_missing_screen",
	"test_jolt_settings",
	"test_pen_data_files",
	"test_pen_rests_flat",
	"test_pen_off_desk_is_out",
	"test_pen_over_edge_is_in",
	"test_watch_stops_after_flick",
	"test_flick_calibration",
	"test_random_shots",
]

const SUITES_DIR := "res://tests/suites/"
const PEN_SCENE := preload("res://match/pen.tscn")
const PEN_NAMES := {
	&"first_bench": "First Bench", &"needle": "Needle", &"rubber_dada": "Rubber Dada",
	&"top_heavy": "Top Heavy", &"gel_gundu": "Gel Gundu", &"steel_sir": "Steel Sir",
	&"triangle_crown": "Triangle Crown",
}

var passed := 0
var failed := 0


func _initialize() -> void:
	await process_frame
	# The player's own switches (sound off, reduce motion) must not change the tests.
	var settings := root.get_node_or_null("Settings")
	if settings:
		settings.call("use_file", "user://test_settings.json")
	# Nor the player's own pens.
	SaveFile.remove("user://test_pens.json")
	PenCollection.use_file("user://test_pens.json")
	SaveFile.remove("user://test_profile.json")
	PlayerProfile.use_file("user://test_profile.json")
	SaveFile.remove("user://test_solo.json")
	# Loaded by path: these scripts need the autoloads, which this runner compiles before.
	load("res://match/solo_progress.gd").call("use_file", "user://test_solo.json")
	var match_save: GDScript = load("res://match/match_save.gd")
	match_save.set("solo_path", "user://test_saved_solo_match.json")
	SaveFile.remove("user://test_saved_solo_match.json")
	for t: String in TESTS:
		if await call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	await _run_suites()
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


## Runs every test_* function in every script in res://tests/suites/.
## Each suite gets this runner as `t`, for t.check() and t.check_eq().
func _run_suites() -> void:
	var files := Array(DirAccess.get_files_at(SUITES_DIR)).filter(func(f: String) -> bool: return f.ends_with(".gd"))
	files.sort()
	# `-- test_sound` after the command runs only the suites named.
	var only := OS.get_cmdline_user_args()
	if not only.is_empty():
		files = files.filter(func(f: String) -> bool: return f.get_basename() in only)
	for f: String in files:
		var script := load(SUITES_DIR + f) as GDScript
		if script == null or not script.can_instantiate():
			failed += 1
			push_error("FAIL %s: suite does not load (parse error?)" % f)
			continue
		var suite: Object = script.new()
		suite.set("t", self)
		for m in suite.get_method_list():
			var name: String = m.name
			if not name.begins_with("test_"):
				continue
			if await suite.call(name) != true:
				failed += 1
				push_error("FAIL %s %s: did not finish (runtime error?)" % [f, name])


func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s" % label)


func check_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, expected, actual])


func test_project_settings() -> bool:
	var s := ProjectSettings
	check_eq(s.get_setting("application/config/name"), "Pen Fighters", "project name")
	check_eq(s.get_setting("rendering/renderer/rendering_method"), "mobile", "renderer")
	check_eq(s.get_setting("physics/3d/physics_engine"), "Jolt Physics", "physics engine")
	check_eq(s.get_setting("physics/common/physics_ticks_per_second"), 240, "physics rate")
	check_eq(s.get_setting("physics/common/physics_interpolation"), true, "interpolation")
	check_eq(s.get_setting("physics/3d/default_gravity"), 98.0, "gravity for 1 unit = 10 cm")
	check_eq(s.get_setting("display/window/stretch/mode"), "canvas_items", "stretch mode")
	check_eq(s.get_setting("display/window/stretch/aspect"), "expand", "stretch aspect")
	check_eq(s.get_setting("display/window/size/viewport_width"), 1080, "base width")
	check_eq(s.get_setting("display/window/size/viewport_height"), 1920, "base height")
	return true


func test_physics_layers() -> bool:
	var names := ["desk", "pens", "floor", "room"]
	for i in names.size():
		check_eq(ProjectSettings.get_setting("layer_names/3d_physics/layer_%d" % (i + 1)),
			names[i], "physics layer %d" % (i + 1))
	return true


func test_gravity_matches_world_scale() -> bool:
	# A sphere dropped for 0.5 s should fall about 0.5 * 98 * 0.5^2 = 12.25 units.
	var ticks := Engine.physics_ticks_per_second
	var body := RigidBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	body.add_child(shape)
	root.add_child(body)
	for i in ticks / 2:
		await physics_frame
	var fallen := -body.global_position.y
	check(fallen > 8.0 and fallen < 16.0, "sphere falls with gravity 98 (fell %.2f)" % fallen)
	body.queue_free()
	return true


func _new_app() -> Node:
	var app: Node = load("res://autoload/app.gd").new()
	root.add_child(app)
	return app


func test_app_switches_screens() -> bool:
	var app := _new_app()
	var seen: Array[StringName] = []
	app.screen_changed.connect(func(n: StringName) -> void: seen.append(n))
	check(app.show_screen(&"empty_screen"), "show empty_screen")
	var first: Control = app.current_screen
	check(is_instance_valid(first) and first.is_inside_tree(), "screen is in the tree")
	check(app.show_screen(&"empty_screen"), "show it again")
	check(app.current_screen != first, "a new screen replaces the old one")
	check(not first.is_inside_tree(), "old screen left the tree")
	check_eq(app.get_child(0).get_child_count(), 1, "only one screen on the layer")
	check_eq(seen, [&"empty_screen", &"empty_screen"] as Array[StringName], "signal fired twice")
	app.queue_free()
	await process_frame
	return true


func test_app_rejects_missing_screen() -> bool:
	var app := _new_app()
	check(not app.show_screen(&"no_such_screen"), "missing screen returns false")
	check(app.current_screen == null, "no screen shown")
	app.queue_free()
	await process_frame
	return true


func test_jolt_settings() -> bool:
	var s := ProjectSettings
	# The contact cache keeps a slowly rolling pen rolling forever (found on the Pen Physics page).
	check_eq(s.get_setting("physics/jolt_physics_3d/simulation/body_pair_contact_cache_enabled"), false, "contact cache off")
	check(s.get_setting("physics/jolt_physics_3d/limits/max_angular_velocity") >= PenPhysics.MAX_SPIN, "engine spin limit above ours")
	return true


func test_pen_data_files() -> bool:
	var found := 0
	for f in DirAccess.get_files_at("res://data/pens/"):
		if not f.ends_with(".tres"):
			continue
		var d := load("res://data/pens/" + f) as PenData
		check(d != null, "%s loads as PenData" % f)
		if d == null:
			continue
		found += 1
		check_eq(String(d.id), f.get_basename(), "%s id matches file name" % f)
		check_eq(d.display_name, PEN_NAMES.get(d.id, "?"), "%s name is from the Pens page" % f)
		check(is_equal_approx(d.length, 1.5), "%s is 1.5 long" % f)
		check(d.mass >= 0.7 and d.mass <= 1.6, "%s mass within 0.7 to 1.6" % f)
		check(d.bounce >= 0.1 and d.bounce <= 0.3, "%s bounce within 0.1 to 0.3" % f)
	check_eq(found, PEN_NAMES.size(), "one file per pen")
	return true


func _desk() -> Node:
	var desk: Node = load("res://match/desk_body.tscn").instantiate()
	root.add_child(desk)
	return desk


func _pen(id: String) -> Pen:
	var pen: Pen = PEN_SCENE.instantiate()
	pen.data = load("res://data/pens/%s.tres" % id)
	root.add_child(pen)
	return pen


func _wait(seconds: float) -> void:
	for i in int(seconds * Engine.physics_ticks_per_second):
		await physics_frame


func test_pen_rests_flat() -> bool:
	var desk := _desk()
	for id in ["first_bench", "triangle_crown", "top_heavy"]:
		var pen := _pen(id)
		pen.place(Vector2(0, 0), 0.3)
		await _wait(0.5)
		check(pen.is_still(), "%s is still on the desk" % id)
		check(not pen.is_out(), "%s is in" % id)
		check(pen.global_position.y > 0.0 and pen.global_position.y < 0.12, "%s rests on the desk top (y %.3f)" % [id, pen.global_position.y])
		pen.queue_free()
	desk.queue_free()
	await physics_frame
	return true


func test_pen_off_desk_is_out() -> bool:
	var desk := _desk()
	var pen := _pen("first_bench")
	pen.place(Vector2(PenPhysics.DESK_SIZE.x * 0.5 + 1.0, 0), 0.0)
	await _wait(0.5)
	check(pen.is_out(), "a pen beside the desk falls and is out")
	pen.queue_free()
	desk.queue_free()
	await physics_frame
	return true


func test_pen_over_edge_is_in() -> bool:
	# Balance point 0.2 inside the edge, with a third of the pen hanging over.
	var desk := _desk()
	var pen := _pen("first_bench")
	var edge := PenPhysics.DESK_SIZE.x * 0.5
	pen.place(Vector2(edge - 0.2 - pen.center_of_mass.x, 0), 0.0)
	await _wait(1.0)
	check(not pen.is_out(), "a pen hanging over the edge is still in")
	check(pen.axis_point(1.0).x > edge, "its cap end is past the edge")
	pen.queue_free()
	desk.queue_free()
	await physics_frame
	return true


func test_watch_stops_after_flick() -> bool:
	var desk := _desk()
	var pen := _pen("first_bench")
	pen.place(Vector2(0, 2), 0.0)
	await _wait(0.2)
	var watch := PenWatch.new([pen] as Array[Pen])
	pen.flick(pen.axis_point(0.5), Vector3(0, 0, -1) * PenPhysics.impulse_for_pull(2.0))
	var dt := 1.0 / Engine.physics_ticks_per_second
	await physics_frame
	watch.step(dt)
	check(not watch.is_stopped(), "not stopped right after a flick")
	var t := 0.0
	while not watch.is_stopped() and t < 6.0:
		await physics_frame
		watch.step(dt)
		t += dt
	check(watch.is_stopped(), "stopped within 6 s (took %.2f s)" % t)
	check(watch.out_pens.is_empty(), "the pen is still in")
	pen.queue_free()
	desk.queue_free()
	await physics_frame
	return true


func test_flick_calibration() -> bool:
	# Flick and Aim: a pull of 0.8 pen lengths slid the standard pen about a quarter
	# of a pen length (0.375 units). Allow some room either side.
	var desk := _desk()
	var pen := _pen("first_bench")
	pen.place(Vector2(0, 2), 0.0)
	await _wait(0.2)
	var start := pen.global_position
	pen.flick(pen.axis_point(0.0), Vector3(0, 0, -1) * PenPhysics.impulse_for_pull(1.2, pen.data.mass))
	await _wait(2.0)
	var slide := Vector2(pen.global_position.x - start.x, pen.global_position.z - start.z).length()
	check(slide > 0.25 and slide < 0.55, "a 0.8 pen-length pull slides 0.25 to 0.55 units (got %.2f)" % slide)
	pen.queue_free()
	desk.queue_free()
	await physics_frame
	return true


func test_random_shots() -> bool:
	var sim := ShotSim.new(self, 1234)
	await sim.run(30)
	for f in sim.failures:
		push_error(f)
	check_eq(sim.failed(), 0, "30 random shots with no pass-through and all at rest within 6 s")
	sim.free_desk()
	await physics_frame
	return true
