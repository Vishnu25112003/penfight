# Runs every test and exits with 1 if any fail.
# godot --headless --path game --script res://tests/test_runner.gd
extends SceneTree

const TESTS: Array[String] = [
	"test_project_settings",
	"test_physics_layers",
	"test_gravity_matches_world_scale",
	"test_app_switches_screens",
	"test_app_rejects_missing_screen",
]

var passed := 0
var failed := 0


func _initialize() -> void:
	await process_frame
	for t: String in TESTS:
		if await call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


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
	check_eq(s.get_setting("physics/common/physics_ticks_per_second"), 120, "physics rate")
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
	var body := RigidBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	body.add_child(shape)
	root.add_child(body)
	for i in 60:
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
