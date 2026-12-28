extends RefCounted
## Tests for the loading screen (Plan/Screens/Loading Screen.md).

var t: SceneTree

const MISSING := "res://no_such_scene_for_loading_test.tscn"


func _make(path: String) -> LoadingScreen:
	var s := LoadingScreen.new()
	s.target_path = path
	s.auto_enter = false
	t.root.add_child(s)
	return s


func test_layout_and_words() -> bool:
	var s := _make("res://screens/empty_screen.tscn")
	await t.process_frame
	t.check_eq(s.heading.text, LoadingScreen.HEADING, "heading in our own words")
	t.check(s.heading.text != "FINDING YOUR SEAT.", "not the site's words")
	t.check(not s.try_again.visible, "no Try again while loading")
	var view := s.root.size
	var r := Rect2(s.strip.position, s.strip.size)
	t.check(Rect2(Vector2.ZERO, view).encloses(r), "the strip is on screen")
	t.check(absf(r.get_center().x - view.x * 0.5) < 2.0 and absf(r.get_center().y - view.y * 0.5) < 2.0,
		"the strip sits in the middle")
	t.check(is_equal_approx(rad_to_deg(s.strip.offset_transform_rotation), -1.0) or Motion.reduce_motion,
		"the strip is tilted about 1 degree")
	t.check_eq((ProjectSettings.get_setting("application/boot_splash/bg_color") as Color).to_html(false), LoadingScreen.BG.to_html(false),
		"the boot splash has the loading background colour, so there is no flash")
	t.check_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://loading.tscn", "the game starts on the loading screen")
	s.free()
	return true


func test_pen_follows_loading_and_ends() -> bool:
	var s := _make("res://screens/empty_screen.tscn")
	var got := [null]
	s.loaded.connect(func(scene: PackedScene) -> void: got[0] = scene)
	await t.process_frame
	var start_x := s.pen.position.x
	var last := s.shown
	var never_back := true
	for i in 300:
		await t.process_frame
		never_back = never_back and s.shown >= last
		last = s.shown
		if got[0] != null:
			break
	t.check(got[0] is PackedScene, "the scene loads in the background and is handed over")
	t.check(never_back, "the pen never slides back")
	t.check(s.pen.position.x > start_x + s.strip.size.x * 0.5, "the pen slid along the strip to the end")
	t.check(not s.failed and not s.try_again.visible, "no error")
	s.free()
	return true


func test_error_shows_try_again() -> bool:
	var s := _make(MISSING)
	await t.process_frame
	await t.process_frame
	t.check(s.failed, "a missing scene fails")
	t.check(s.try_again.visible, "Try again is shown")
	t.check_eq(s.heading.text, LoadingScreen.FAIL_HEADING, "the strip says what happened")
	t.check(not s.pen.visible, "no pen while it has failed")
	# Try again with a scene that exists: loading starts again and the button goes.
	s.target_path = "res://screens/empty_screen.tscn"
	s.try_again.pressed.emit()
	t.check(not s.try_again.visible and not s.failed, "Try again starts loading again")
	t.check_eq(s.heading.text, LoadingScreen.HEADING, "the heading is back")
	var got := [null]
	s.loaded.connect(func(scene: PackedScene) -> void: got[0] = scene)
	for i in 300:
		await t.process_frame
		if got[0] != null:
			break
	t.check(got[0] is PackedScene, "after Try again the scene loads")
	s.free()
	return true
