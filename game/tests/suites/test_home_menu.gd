extends RefCounted
## Tests for the ≡ menu on the home screen and the saved switches
## (Plan/Screens/Home Menu.md).

var t: SceneTree


func _settings() -> Node:
	return t.root.get_node("Settings")


func _home(size := Vector2i(1080, 2340)) -> Dictionary:
	var vp := SubViewport.new()
	vp.size = size
	t.root.add_child(vp)
	var screen: HomeScreen = load("res://screens/home_screen.tscn").instantiate()
	vp.add_child(screen)
	return {vp = vp, screen = screen}


func test_switches_are_kept() -> bool:
	var s := _settings()
	s.call("use_file", "user://test_settings_keep.json")
	s.call("set_on", &"room", false)
	s.call("set_on", &"reduce_motion", true)
	s.call("set_on", &"vibration", false)
	# A restart: the defaults first, then the file.
	s.call("reset")
	t.check(s.call("is_on", &"room"), "reset puts room sound back on")
	s.call("load_file")
	t.check(not s.call("is_on", &"room"), "room off is kept after a restart")
	t.check(s.call("is_on", &"reduce_motion"), "reduce motion is kept")
	t.check(not s.call("is_on", &"vibration"), "vibration off is kept")
	t.check(s.call("is_on", &"game") and s.call("is_on", &"crowd"), "the other switches stay on")
	t.check(Motion.reduce_motion, "reduce motion is put to work at load")
	t.check(not Sound.is_bus_on(&"Room"), "room sound is muted at load")
	SaveFile.remove("user://test_settings_keep.json")
	s.call("use_file", "user://test_settings.json")
	t.check(not Motion.reduce_motion and Sound.is_bus_on(&"Room"), "back to defaults for the other tests")
	return true


func test_each_switch_changes_only_its_own_sounds() -> bool:
	var s := _settings()
	for key: StringName in [&"room", &"game", &"crowd"]:
		s.call("set_on", key, false)
		for other: StringName in [&"room", &"game", &"crowd"]:
			var bus: StringName = s.BUS_OF[other]
			t.check_eq(Sound.is_bus_on(bus), other != key, "%s off: %s bus %s" % [key, bus, "off" if other == key else "on"])
		t.check(Sound.is_all_on(), "%s off leaves all sound on" % key)
		s.call("set_on", key, true)
	s.call("set_on", &"sound", false)
	t.check(not Sound.is_all_on() and Sound.is_bus_on(&"Room"), "the pause menu's switch mutes everything, not one group")
	s.call("set_on", &"sound", true)
	return true


func test_menu_opens_and_closes() -> bool:
	var m := _home()
	var screen: HomeScreen = m.screen
	await t.process_frame
	await t.process_frame
	var button := screen.menu_button
	t.check(button.is_visible_in_tree(), "≡ is on the home screen")
	var br := Rect2(button.global_position, button.size)
	t.check(Rect2(Vector2.ZERO, Vector2(m.vp.size)).encloses(br), "≡ is on screen")
	t.check(not br.intersects(Rect2(screen.page.global_position, screen.page.size)), "≡ does not cover the page")
	button.pressed.emit()
	await t.process_frame
	await t.process_frame
	var menu := screen.menu
	t.check(menu != null, "≡ opens the menu")
	t.check(screen.is_still(), "the open menu is a still screen")
	t.check_eq(menu.switches.keys(), [&"room", &"game", &"crowd", &"reduce_motion", &"vibration", &"battery_saver"], "sound in three groups, reduce motion, vibration, battery saver")
	t.check_eq(menu.links.keys(), [&"privacy", &"terms"], "links to the pages that exist (not yet class ranking, feedback, support)")
	var pr := Rect2(menu.panel.global_position, menu.panel.size)
	t.check(Rect2(Vector2.ZERO, Vector2(m.vp.size)).encloses(pr), "the panel is on screen %s" % pr)
	t.check(m.vp.gui_get_focus_owner() == menu.switches[&"room"], "the first switch has focus")
	# Tapping a switch turns its sounds off at once.
	var room: Button = menu.switches[&"room"]
	room.toggled.emit(false)
	room.set_pressed_no_signal(false)
	t.check(not Sound.is_bus_on(&"Room") and not _settings().call("is_on", &"room"), "room switch mutes the Room bus and is kept")
	room.toggled.emit(true)
	t.check(Sound.is_bus_on(&"Room"), "and back on")
	# Back closes it, then back asks about leaving.
	screen.back()
	await t.process_frame
	t.check(screen.menu == null, "back closes the menu")
	t.check(screen.quit_card == null, "without asking to leave")
	# A tap outside closes it.
	button.pressed.emit()
	await t.process_frame
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = Vector2(20, m.vp.size.y - 20)
	screen.menu._gui_input(tap)
	await t.process_frame
	t.check(screen.menu == null, "a tap outside closes the menu")
	# Escape closes it.
	button.pressed.emit()
	await t.process_frame
	var esc := InputEventAction.new()
	esc.action = &"ui_cancel"
	esc.pressed = true
	screen.menu._unhandled_input(esc)
	await t.process_frame
	t.check(screen.menu == null, "Escape closes the menu")
	m.vp.free()
	return true


func test_menu_fits_every_screen() -> bool:
	for size: Vector2i in [Vector2i(1080, 2340), Vector2i(1170, 2532), Vector2i(2340, 1080), Vector2i(1280, 800)]:
		var m := _home(size)
		var screen: HomeScreen = m.screen
		await t.process_frame
		screen.open_menu()
		await t.process_frame
		await t.process_frame
		var pr := Rect2(screen.menu.panel.global_position, screen.menu.panel.size)
		t.check(Rect2(Vector2.ZERO, Vector2(size)).encloses(pr), "%s: the panel fits %s" % [size, pr])
		var bad := []
		for l in screen.menu.panel.find_children("*", "Label", true, false):
			var r := Rect2((l as Control).global_position, (l as Control).size)
			if r.position.x < pr.position.x - 1.0 or r.end.x > pr.end.x + 1.0:
				bad.append((l as Label).text)
		t.check(bad.is_empty(), "%s: no words stick out sideways %s" % [size, bad])
		var sc: ScrollContainer = screen.menu.scroll
		var hidden := screen.menu.box.size.y - sc.size.y
		t.check(hidden <= 1.0 or sc.get_v_scroll_bar().max_value >= screen.menu.box.size.y - 1.0, "%s: rows below the fold can be scrolled to" % size)
		m.vp.free()
	return true


func test_vibration_switch_reaches_the_aim() -> bool:
	var src := FileAccess.get_file_as_string("res://match/flick_aim.gd")
	t.check(src.contains("Settings.is_on(&\"vibration\")"), "the aim asks the vibration switch before buzzing")
	return true


## A finger on the screen, as the phone sends it.
func _touch(vp: SubViewport, at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = at
		e.pressed = down
		vp.push_input(e)
		await t.process_frame


func test_a_touch_on_the_paper_keeps_the_menu() -> bool:
	var m := _home(Vector2i(1080, 2340))
	var screen: HomeScreen = m.screen
	await t.process_frame
	screen.open_menu()
	for i in 240:
		await t.process_frame
	for key: StringName in screen.menu.switches:
		await _touch(m.vp, (screen.menu.switches[key] as Control).get_global_rect().get_center())
		t.check(screen.menu != null, "a touch on the %s switch does not close the menu" % key)
		if screen.menu == null:
			break
	if screen.menu:
		await _touch(m.vp, Vector2(40, 2300))
	t.check(screen.menu == null, "a touch outside does")
	screen.ask_quit()
	for i in 60:
		await t.process_frame
	await _touch(m.vp, screen.menu_button.get_global_rect().get_center())
	t.check(screen.menu == null and screen.quit_card == null, "the menu button cannot be reached behind Leave the game; a tap there stays")
	m.vp.free()
	return true
