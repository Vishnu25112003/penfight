extends RefCounted
## Tests for Pen Picker (Plan/Screens/Pen Picker.md).

var t: SceneTree

const WINDOWS := {
	"small phone": Vector2i(720, 1280), "tall phone": Vector2i(1080, 2340),
	"tablet": Vector2i(1600, 2560), "phone on its side": Vector2i(2340, 1080),
}


func _fresh() -> void:
	LocalGroup.use_file("user://test_local_group.json")
	SaveFile.remove(LocalGroup.path)
	MatchSave.path = "user://test_saved_match.json"
	MatchSave.clear()
	PenCollection.use_file("user://test_pens.json")
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()


func test_pens_come_from_the_files() -> bool:
	_fresh()
	var files := Array(DirAccess.get_files_at("res://data/pens/")).filter(func(f: String) -> bool: return f.ends_with(".tres"))
	t.check_eq(PenCollection.all_pens().size(), files.size(), "every file in data/pens is a pen on offer")
	t.check(not PenCollection.PRIZE in PenCollection.local_pens(), "the prize pen has to be won first")
	PenCollection.add(PenCollection.PRIZE)
	t.check(PenCollection.PRIZE in PenCollection.local_pens(), "once won, it is there")
	# The bars put the pens in the order they really behave (measured slides, Pen Physics).
	var slide := func(id: StringName) -> float: return PenCollection.pen_data(id).slide_bar()
	for pair in [[&"needle", &"first_bench"], [&"first_bench", &"gel_gundu"], [&"top_heavy", &"steel_sir"], [&"steel_sir", &"rubber_dada"]]:
		t.check(slide.call(pair[0]) > slide.call(pair[1]), "%s slides further than %s" % pair)
	for id in PenCollection.all_pens():
		var d := PenCollection.pen_data(id)
		for v: float in [d.weight_bar(), d.grip_bar(), d.slide_bar()]:
			t.check(v >= 0.05 and v < 1.0, "%s: its bars fit the scale" % id)
	_fresh()
	return true


func test_last_pens_are_remembered() -> bool:
	_fresh()
	LocalGroup.put(2, "Kavya", &"")
	var before := LocalGroup.pens()
	t.check(before[0] != before[1] and before[1] != before[2] and before[0] != before[2], "different pens to begin with")
	LocalGroup.set_pen(1, before[0])
	t.check_eq(LocalGroup.pens(), [before[0], before[0], before[2]] as Array[StringName], "two may have the same pen, and the third keeps theirs")
	LocalGroup.put(1, "Arun", &"")
	LocalGroup.use_file(LocalGroup.path)
	t.check_eq(LocalGroup.pens()[1], before[0], "the pen stays through a new name and a restart")
	LocalGroup.set_pen(2, &"steel_sir")
	LocalGroup.remove(0)
	t.check_eq(LocalGroup.pens()[1], &"steel_sir", "and goes with its player when seats move up")
	LocalGroup.set_pen(0, PenCollection.PRIZE)
	t.check(LocalGroup.pens()[0] != PenCollection.PRIZE, "a pen not on offer is swapped for one that is")
	_fresh()
	return true


func test_pick_and_start() -> bool:
	_fresh()
	App.show_screen(&"pen_picker")
	await t.process_frame
	var s := App.current_screen as PenPickerScreen
	t.check_eq(s.seats.size(), 2, "both players with their pens")
	s.seats[1].pressed.emit()
	t.check(s.picking == 1 and s.pen_tiles.size() == PenCollection.local_pens().size(), "tapping one shows the pens")
	t.check_eq(s.pen_tiles.filter(func(p: PenTile) -> bool: return p.chosen).size(), 1, "one is ticked")
	App.go_back()
	t.check(s.picking == -1 and App.current_screen == s, "back goes to everybody")
	s.pick_for(1)
	var mine := LocalGroup.pens()[0]
	for tile in s.pen_tiles:
		if tile.pen.id == mine:
			tile.pressed.emit()
			break
	t.check(s.picking == -1 and s.seats[1].pen.id == mine and s.seats[0].pen.id == mine, "both have the same pen")
	MatchSave.store({version = 1}, false)
	App.next_match = null
	PenPickerScreen.match_screen = &"empty_screen"
	s.start_button.pressed.emit()
	PenPickerScreen.match_screen = &"match_desk"
	var setup := App.next_match as MatchSetup
	App.next_match = null
	t.check(setup != null and setup.pen_ids[0] == mine and setup.pen_ids[1] == mine, "the match gets the pens")
	t.check(setup.colors[0] != setup.colors[1], "and the players' colours for the bands")
	App.show_screen(&"pen_picker")
	App.go_back()
	t.check(App.current_screen is LocalPlayersScreen, "back from the first card: who is playing")
	App.show_screen(&"empty_screen")
	await t.process_frame
	_fresh()
	return true


func test_solo_result_has_no_local_links() -> bool:
	var setup := MatchSetup.default_for(2)
	setup.solo = true
	var m: Dictionary = load("res://tests/suites/test_full_match.gd").new().make_desk(t, setup)
	await t.process_frame
	var desk: MatchDesk = m.screen.desk
	desk.rules.round_wins = [3, 0] as Array[int]
	var sheet := ResultSheet.new()
	sheet.build(desk, 1000.0)
	t.check_eq(sheet.links.map(func(l: LinkButton) -> String: return l.text), ["LEAVE THE DESK"], "after a solo match: no change pens or players")
	sheet.free()
	m.vp.free()
	return true


func test_cards_fit() -> bool:
	_fresh()
	PenCollection.add(PenCollection.PRIZE)
	for i in range(2, 6):
		LocalGroup.put(i, "Player name", &"")
	for w: String in WINDOWS:
		var vp := SubViewport.new()
		vp.size = Vector2i(ScreenFit.canvas_for(WINDOWS[w]))
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		t.root.add_child(vp)
		var s: PenPickerScreen = load("res://screens/pen_picker.tscn").instantiate()
		vp.add_child(s)
		var view := Rect2(Vector2.ZERO, Vector2(vp.size))
		for i in 200:
			await t.process_frame
		t.check(view.encloses(s.card.get_global_rect()), "%s: six players and their pens fit" % w)
		s.pick_for(5)
		for i in 10:
			await t.process_frame
		t.check(view.encloses(s.card.get_global_rect()), "%s: all seven pens fit" % w)
		vp.free()
	_fresh()
	return true
