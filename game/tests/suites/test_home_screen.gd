extends RefCounted
## Tests for the home screen (Plan/Screens/Home Screen.md).

var t: SceneTree

const SIZES := [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(1170, 2532),
	Vector2i(2340, 1080), Vector2i(1280, 800), Vector2i(1920, 1080)]


func _make(size := Vector2i(1080, 2340)) -> Dictionary:
	var vp := SubViewport.new()
	vp.size = size
	t.root.add_child(vp)
	var screen: HomeScreen = load("res://screens/home_screen.tscn").instantiate()
	vp.add_child(screen)
	return {vp = vp, screen = screen}


func _kept_match(wins: Array[int]) -> void:
	var setup := MatchSetup.default_for(2)
	var r := MatchRules.new()
	r.setup(2, 0)
	r.round_wins = wins
	r.round_number = 1
	r.state = MatchRules.State.AIM
	MatchSave.store({version = MatchDesk.SAVE_VERSION, setup = setup.to_dict(), rules = r.to_dict()})


func test_rows_and_words() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	MatchSave.clear()
	var m := _make()
	var screen: HomeScreen = m.screen
	await t.process_frame
	t.check(App.has_screen(&"home_screen"), "the home screen exists (the result sheet links to it)")
	t.check_eq(screen.rows.keys(), [&"local"], "only rows whose screens are built: Local")
	var texts: Array[String] = []
	for l in screen.find_children("*", "Label", true, false):
		texts.append((l as Label).text.to_upper())
	for theirs in ["PICK YOUR FIGHT", "PLAY WITH PEOPLE", "PEN FIGHT\n", "GET THE APP"]:
		t.check(not theirs.strip_edges() in texts, "not the site's words: %s" % theirs.strip_edges())
	var logo := screen.find_child("Logo", true, false).get_node_or_null("Picture") as TextureRect
	t.check(HomeScreen.HEADING in texts and logo != null and logo.accessibility_name == HomeScreen.GAME_NAME, "our heading and our game's logo")
	var local := screen.rows[&"local"] as HomeScreen.HomeRow
	t.check_eq(local.action_label.text, "play  →", "no kept match: play")
	t.check(not local.kept_label.visible, "no kept match line")
	t.check_eq(HomeScreen.local_target(), &"local_players", "Local asks who is playing")
	t.check(screen.dim.mouse_filter == Control.MOUSE_FILTER_STOP and screen.dim.color.a > 0.3, "the room is darkened and cannot be touched")
	m.vp.free()
	return true


func test_kept_match_shows_continue() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	_kept_match([1, 0] as Array[int])
	var m := _make()
	var screen: HomeScreen = m.screen
	await t.process_frame
	var local := screen.rows[&"local"] as HomeScreen.HomeRow
	t.check_eq(local.action_label.text, "continue  →", "a kept match: continue")
	t.check_eq(local.kept_label.text, "2-player match kept", "says which match is kept")
	t.check_eq(local.score_label.text, "score 1 - 0", "and its score")
	t.check(local.kept_label.get_theme_color("font_color").is_equal_approx(Palette.RED_INK), "kept line in red")
	t.check_eq(HomeScreen.local_target(), &"saved_match", "continue opens the not-over-yet card (Carry on or new match)")
	MatchSave.clear()
	m.vp.free()
	return true


func test_layout_on_six_screens() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	_kept_match([2, 1] as Array[int])
	for size: Vector2i in SIZES:
		var m := _make(size)
		var screen: HomeScreen = m.screen
		await t.process_frame
		await t.process_frame
		var view := Rect2(Vector2.ZERO, Vector2(size))
		var page := screen.page
		var pr := Rect2(page.global_position, page.size)
		t.check(pr.position.x >= -1.0 and pr.end.x <= size.x + 1.0, "%s: the page fits across, no sideways scrolling" % size)
		var most := HomeScreen.PAGE_MAX if screen.body.vertical else HomeScreen.PAGE_MAX_SIDE
		t.check(page.size.x <= most + 1.0, "%s: the page is at most %d wide" % [size, most])
		var bad := []
		for l in page.find_children("*", "Label", true, false):
			var lab := l as Label
			if not lab.is_visible_in_tree():
				continue
			var r := Rect2(lab.global_position, lab.size)
			if r.end.x > pr.end.x + 1.0 or r.position.x < pr.position.x - 1.0:
				bad.append(lab.text)
			var fs := lab.get_theme_font_size("font_size")
			if fs < Palette.TEXT_TINY:
				bad.append("%s too small" % lab.text)
		t.check(bad.is_empty(), "%s: all text inside the page and readable %s" % [size, bad])
		t.check_eq(screen.wide, size.x >= HomeScreen.WIDE_FROM, "%s: wide layout from %d" % [size, HomeScreen.WIDE_FROM])
		var focus: Control = m.vp.gui_get_focus_owner()
		t.check(focus == screen.solo_card.button, "%s: Start solo has focus for a gamepad" % size)
		t.check_eq(not screen.body.vertical, size.x >= 1920, "%s: the solo card beside the list only where there is room" % size)
		# The first way to play shows without scrolling; anything below says "scroll for more".
		var start := screen.solo_card.button
		t.check(view.encloses(start.get_global_rect()), "%s: Start solo is on screen" % size)
		var local_seen := view.encloses(Rect2(screen.rows[&"local"].global_position, screen.rows[&"local"].size))
		screen._process(0.0)
		t.check(local_seen or screen.scroll_hint.visible, "%s: Local is on screen, or the page says scroll for more" % size)
		m.vp.free()
	MatchSave.clear()
	return true


func test_back_asks_before_closing() -> bool:
	var m := _make()
	var screen: HomeScreen = m.screen
	await t.process_frame
	t.check(screen.quit_card == null and not screen.is_still(), "no question at first")
	screen.back()
	await t.process_frame
	t.check(screen.quit_card != null, "back asks before closing the game")
	t.check(screen.is_still(), "the question is a still screen (30 fps)")
	t.check(m.vp.gui_get_focus_owner() != null and m.vp.gui_get_focus_owner().name == "Stay", "Stay has focus, so a second slip does not close the game")
	screen.back()
	await t.process_frame
	t.check(screen.quit_card == null, "back again closes the question")
	t.check(not ProjectSettings.get_setting("application/config/quit_on_go_back"), "the back button does not close the game by itself")
	m.vp.free()
	return true


func test_one_back_press_is_one_step() -> bool:
	var m := _make()
	var screen: HomeScreen = m.screen
	await t.process_frame
	var old: Control = App.current_screen
	App.current_screen = screen
	App._last_back_ms = -1
	# One press of the back button that arrives twice, as it did on the phone.
	App._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	App._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await t.process_frame
	t.check(screen.quit_card != null, "a doubled back request asks once and leaves the question up")
	App._last_back_ms -= App.BACK_GAP_MS + 1
	App._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await t.process_frame
	t.check(screen.quit_card == null, "a later press closes the question")
	App.current_screen = old
	App._last_back_ms = -1
	m.vp.free()
	return true


## A screen whose back() takes longer than BACK_GAP_MS, as opening the ladder can on a phone.
class SlowScreen:
	extends Control
	var steps := 0
	func back() -> void:
		steps += 1
		OS.delay_msec(App.BACK_GAP_MS + 60)


func test_one_back_press_is_one_step_on_a_slow_screen() -> bool:
	var slow := SlowScreen.new()
	var old: Control = App.current_screen
	App.current_screen = slow
	App._last_back_ms = -1
	App._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	App._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	t.check_eq(slow.steps, 1, "a doubled back request is one step even when the step is slow")
	App.current_screen = old
	App._last_back_ms = -1
	slow.free()
	return true


func test_starts_on_home() -> bool:
	var main_script: GDScript = load("res://main.gd")
	t.check_eq(main_script.get_script_constant_map().get("FIRST_SCREEN"), &"home_screen", "the game opens on the home screen")
	return true


func test_row_holds_its_words() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	_kept_match([1, 0] as Array[int])
	var m := _make(Vector2i(1080, 2340))
	var screen: HomeScreen = m.screen
	await t.process_frame
	await t.process_frame
	var row := screen.rows[&"local"] as HomeScreen.HomeRow
	var rr := Rect2(row.global_position, row.size)
	var outside := []
	for l in row.find_children("*", "Label", true, false):
		var lab := l as Label
		if lab.visible and not rr.grow(1.0).encloses(Rect2(lab.global_position, lab.size)):
			outside.append(lab.text)
	t.check(outside.is_empty(), "the row's words sit inside the row %s" % [outside])
	t.check(row.action_label.get_line_count() == 1, "'continue →' on one line")
	t.check(row.size.y < 300.0, "the row is a sensible height (%d)" % row.size.y)
	MatchSave.clear()
	m.vp.free()
	return true
