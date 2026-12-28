extends RefCounted
## Tests for the Pen Box (Plan/Screens/Pen Box.md) and the player's pens.

var t: SceneTree

const SIZES := [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(2340, 1080), Vector2i(1280, 800), Vector2i(1920, 1080)]


func _fresh() -> void:
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()


func _make(size := Vector2i(1080, 2340)) -> Dictionary:
	var vp := SubViewport.new()
	vp.size = size
	t.root.add_child(vp)
	var screen: PenBoxScreen = load("res://screens/pen_box.tscn").instantiate()
	vp.add_child(screen)
	return {vp = vp, screen = screen}


func _wait_open(screen: PenBoxScreen) -> void:
	for i in 900:
		if screen.box.is_open():
			break
		await t.process_frame
	await t.process_frame


## A tap on the screen, as a finger gives it, at a point of the screen.
func _tap(screen: PenBoxScreen, at: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at - screen.view.position
		e.global_position = at
		screen.view.gui_input.emit(e)


func test_collection_starts_with_the_reserve() -> bool:
	_fresh()
	t.check_eq(PenCollection.owned(), [&"first_bench"] as Array[StringName], "a new player has the First Bench only")
	t.check_eq(PenCollection.chosen(), &"first_bench", "and plays with it")
	t.check(not PenCollection.choose(&"needle"), "a pen not in the box cannot be chosen")
	t.check(not PenCollection.remove(&"first_bench"), "the reserve can never be lost")
	PenCollection.add(&"needle")
	t.check(PenCollection.choose(&"needle"), "a won pen can be chosen")
	PenCollection.load_file()
	t.check(PenCollection.owns(&"needle") and PenCollection.chosen() == &"needle", "kept after a restart")
	t.check(PenCollection.remove(&"needle"), "a staked pen can be lost")
	t.check_eq(PenCollection.chosen(), &"first_bench", "losing the chosen pen falls back to the reserve")
	PenCollection.add(&"not_a_pen")
	t.check(not PenCollection.owns(&"not_a_pen"), "only real pens go in the box")
	# A broken or odd file gives a fresh box, never an error.
	var f := FileAccess.open(PenCollection.path, FileAccess.WRITE)
	f.store_string("{\"version\": 1, \"owned\": \"everything\", \"chosen\": 5}")
	f.close()
	SaveFile.remove(PenCollection.path + ".bak")
	PenCollection.load_file()
	t.check_eq(PenCollection.owned(), [&"first_bench"] as Array[StringName], "a broken file gives a fresh box")
	_fresh()
	return true


func test_locked_pens_say_how_to_win_them() -> bool:
	_fresh()
	t.check_eq(PenCollection.status_line(&"first_bench"), "The reserve. It can never be lost.\nPlaying this next match.", "the reserve's card")
	t.check_eq(PenCollection.how_to_win(&"triangle_crown"), "Win the championship to earn it.", "the prize")
	t.check_eq(PenCollection.how_to_win(&"top_heavy"), "Beat Backbench Babu to win it.", "the first rival who has it")
	for id in PenCollection.ORDER:
		if id != PenCollection.RESERVE:
			t.check(PenCollection.how_to_win(id) != "Not in play yet.", "%s can be won" % id)
	return true


func test_box_opens_with_the_chosen_pen() -> bool:
	_fresh()
	PenCollection.add(&"gel_gundu")
	var m := _make()
	var screen: PenBoxScreen = m.screen
	await _wait_open(screen)
	t.check_eq(screen.pens.size(), 7, "a slot for every pen")
	t.check_eq(screen.selected, 0, "the chosen pen is picked")
	t.check_eq(screen.name_label.text, "FIRST BENCH", "its card")
	t.check(screen.status_label.text.contains("never be lost"), "the reserve's line")
	t.check(screen.choose_button.disabled and screen.choose_button.text == "Your pen", "already your pen")
	var bright := func(i: int) -> bool:
		for mi: MeshInstance3D in screen.pens[i].find_children("*", "MeshInstance3D", true, false):
			if mi.material_override != null:
				return false
		return true
	t.check(bright.call(0) and bright.call(PenCollection.ORDER.find(&"gel_gundu")), "pens in the box are bright")
	t.check(not bright.call(PenCollection.ORDER.find(&"steel_sir")), "the others are dark shapes")
	m.vp.free()
	_fresh()
	return true


func test_tap_to_see_then_tap_to_choose() -> bool:
	_fresh()
	PenCollection.add(&"steel_sir")
	var m := _make()
	var screen: PenBoxScreen = m.screen
	await _wait_open(screen)
	var steel := PenCollection.ORDER.find(&"steel_sir")
	var top := PenCollection.ORDER.find(&"top_heavy")
	_tap(screen, screen.slot_screen_point(top))
	t.check_eq(screen.selected, top, "a tap on a pen shows its card")
	t.check(screen.status_label.text.begins_with("Beat "), "a locked pen says how to win it")
	t.check(screen.choose_button.disabled, "a locked pen cannot be chosen")
	_tap(screen, screen.slot_screen_point(top))
	t.check_eq(PenCollection.chosen(), &"first_bench", "tapping a locked pen again chooses nothing")
	_tap(screen, screen.slot_screen_point(steel))
	t.check_eq(screen.selected, steel, "tap the steel pen")
	t.check(not screen.choose_button.disabled and screen.choose_button.text == "This is your pen", "it can be chosen")
	_tap(screen, screen.slot_screen_point(steel))
	t.check_eq(PenCollection.chosen(), &"steel_sir", "a second tap chooses it")
	t.check(screen.status_label.text.contains("Playing this next match"), "the card says so")
	t.check_eq(MatchDeskScreen.default_setup().pen_ids[0], &"steel_sir", "the next match uses it")
	# Buttons and keys do the same.
	screen.select(0)
	screen.choose_button.pressed.emit()
	t.check_eq(PenCollection.chosen(), &"first_bench", "This is your pen")
	t.check(screen.slot_spacing_px() >= 60.0, "a pen is big enough to tap (%.0f px apart)" % screen.slot_spacing_px())
	m.vp.free()
	_fresh()
	return true


func test_shut_goes_back() -> bool:
	_fresh()
	App.show_screen(App.HOME)
	await t.process_frame
	(App.current_screen as HomeScreen).open_pen_box()
	await t.process_frame
	t.check(App.current_screen is PenBoxScreen, "the small tin on the home screen opens the box")
	var screen := App.current_screen as PenBoxScreen
	await _wait_open(screen)
	App.go_back()
	for i in 900:      # frames: the suite may run at 240 a second
		if App.current_screen_name == App.HOME:
			break
		await t.process_frame
	t.check_eq(App.current_screen_name, App.HOME, "back shuts the box and returns home")
	(App.current_screen as HomeScreen).open_pen_box()
	await t.process_frame
	screen = App.current_screen as PenBoxScreen
	screen.shut_button.pressed.emit()
	for i in 900:      # frames: the suite may run at 240 a second
		if App.current_screen_name == App.HOME:
			break
		await t.process_frame
	t.check_eq(App.current_screen_name, App.HOME, "Shut the box returns home")
	return true


func test_fits_every_screen() -> bool:
	_fresh()
	for size in SIZES:
		var m := _make(size)
		var screen: PenBoxScreen = m.screen
		await t.process_frame
		await t.process_frame
		var rect := Rect2(Vector2.ZERO, Vector2(size))
		for c: Control in [screen.view, screen.card, screen.choose_button, screen.shut_button]:
			t.check(rect.encloses(c.get_global_rect().grow(-1)), "%s inside the screen at %s: %s" % [c.name, size, c.get_global_rect()])
		t.check(not screen.view.get_global_rect().intersects(screen.card.get_global_rect()), "the card does not cover the tin at %s" % size)
		var wide: bool = size.x > size.y
		var under := screen.card.get_global_rect().position.y >= screen.view.get_global_rect().end.y - 1
		t.check(wide != under, "card %s the tin at %s" % ["beside" if wide else "under", size])
		m.vp.free()
	return true
