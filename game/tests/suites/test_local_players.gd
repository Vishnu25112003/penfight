extends RefCounted
## Tests for Local Players (Plan/Screens/Local Players.md).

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


func test_group_is_remembered() -> bool:
	_fresh()
	t.check_eq(LocalGroup.count(), 2, "two players at first")
	t.check_eq([LocalGroup.display_name(0), LocalGroup.display_name(1)], ["player 1", "player 2"], "with default names")
	LocalGroup.put(1, "Kavya", Faces.PLAYERS[0])
	LocalGroup.put(2, "player 3", &"")
	LocalGroup.put(3, "கார்த்திகேயன்", Faces.PLAYERS[1])
	LocalGroup.use_file(LocalGroup.path)              # as after a restart
	t.check_eq(LocalGroup.count(), 4, "after a restart: all four")
	t.check(LocalGroup.display_name(1) == "Kavya" and LocalGroup.face(1) == Faces.PLAYERS[0], "with names and faces")
	LocalGroup.remove(0)
	t.check_eq([LocalGroup.display_name(0), LocalGroup.display_name(1), LocalGroup.display_name(2)], ["Kavya", "player 2", "கார்த்திகேயன்"], "default names count again when somebody leaves")
	LocalGroup.put(3, "A", &"")
	LocalGroup.put(4, "B", &"")
	LocalGroup.put(5, "C", &"")
	LocalGroup.put(6, "D", &"")
	t.check_eq(LocalGroup.count(), 6, "never more than six")
	for i in 9:
		LocalGroup.remove(0)
	t.check_eq(LocalGroup.count(), 2, "never fewer than two")
	for bad in ["{not json", '{"version":1,"players":[{"name":"x","face":""}]}', '{"version":1,"players":[1,2]}', '{"version":1,"players":[{"name":7,"face":""},{"name":"a","face":""}]}']:
		SaveFile.remove(LocalGroup.path)
		var f := FileAccess.open(LocalGroup.path, FileAccess.WRITE)
		f.store_string(bad)
		f.close()
		LocalGroup.use_file(LocalGroup.path)
		t.check_eq(LocalGroup.count(), 2, "a broken file gives two new players: %s" % bad.left(30))
	_fresh()
	return true


func test_setup_for_the_match() -> bool:
	_fresh()
	LocalGroup.put(0, "Arun", Faces.PLAYERS[0])
	for i in range(2, 6):
		LocalGroup.put(i, "p%d" % i, &"")
	for chosen: StringName in MatchSetup.DEFAULT_PENS:
		PenCollection.add(chosen)
		t.check(PenCollection.choose(chosen), "chose %s" % chosen)
		var s := LocalGroup.to_setup()
		var seen := {}
		for id in s.pen_ids:
			seen[id] = true
		t.check(s.is_valid() and seen.size() == 6 and s.pen_ids[0] == PenCollection.chosen(), "six different pens, player 1 with the chosen one")
	var s := LocalGroup.to_setup()
	var back := MatchSetup.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	t.check(back != null and back.faces == s.faces and back.names == s.names, "faces are kept with the match")
	t.check(back.face(0) != null and back.face(1) == null, "a face, and the silhouette")
	t.check(s.same_players().faces == s.faces, "and go on to a rematch")
	var old := s.to_dict()
	old.erase("faces")
	t.check(MatchSetup.from_dict(old) != null and MatchSetup.from_dict(old).face(0) == null, "a match kept before faces existed still opens")
	old.faces = [1, 2]
	t.check(MatchSetup.from_dict(old) == null, "broken faces are refused")
	_fresh()
	return true


func test_add_change_remove_and_start() -> bool:
	_fresh()
	App.show_screen(&"local_players")
	await t.process_frame
	var s := App.current_screen as LocalPlayersScreen
	t.check_eq(s.count_label.text, "2 players · first to 3", "two players, first to 3")
	t.check(s.tiles.size() == 2 and s.add_tile != null, "two seats and the dashed card")
	s.add_tile.pressed.emit()
	await t.process_frame
	t.check(s.player_card != null and s.player_card.adding and s.player_card.remove_link == null and not s.card.visible, "the dashed card opens a new player card")
	s.player_card.name_field.text = "Meena"
	s.player_card.accept()
	t.check(s.player_card == null and s.card.visible and s.tiles.size() == 3, "a third seat")
	t.check_eq(s.tiles[2].portrait.player_name, "Meena", "with the name")
	s.tiles[2].pressed.emit()
	await t.process_frame
	t.check(s.player_card.name_field.text == "Meena" and s.player_card.remove_link != null, "tapping a player changes them; with three, one may leave")
	App.go_back()
	t.check(s.player_card == null and App.current_screen == s and LocalGroup.count() == 3, "back closes only the card")
	for i in 3:
		s.edit(LocalGroup.count())
		s.player_card.accept()
	t.check(s.tiles.size() == 6 and s.add_tile == null, "six seats, no more to add")
	t.check_eq(s.count_label.text, "6 players · first to 2", "six players, first to 2")
	s.edit(5)
	s.player_card.remove_link.pressed.emit()
	t.check_eq(s.tiles.size(), 5, "take them off")
	s.new_link.pressed.emit()
	t.check(s.tiles.size() == 2 and LocalGroup.display_name(0) == "player 1", "new players: two empty seats")
	s.edit(0)
	t.check(s.player_card.remove_link == null, "two must stay")
	s.player_card.name_field.text = "Arun"
	s.player_card.face_buttons[0].button_pressed = true
	s.player_card.accept()
	App.next_match = null
	s.start_button.pressed.emit()
	t.check(App.current_screen is PenPickerScreen and App.next_match == null, "the red button goes on to the pens")
	PenPickerScreen.match_screen = &"empty_screen"
	(App.current_screen as PenPickerScreen).start_button.pressed.emit()
	PenPickerScreen.match_screen = &"match_desk"
	t.check_eq(App.current_screen_name, &"empty_screen", "and from there the match starts")
	var m: Dictionary = load("res://tests/suites/test_full_match.gd").new().make_desk(t, App.next_match)
	App.next_match = null
	var desk: MatchDeskScreen = m.screen
	await t.process_frame
	t.check(desk != null and desk.setup.names[0] == "Arun" and desk.portraits[0].face != null, "the match has the name and the face")
	desk._show_menu()
	t.check(desk.pause_menu.players_button.visible, "the pause card can change players")
	desk.pause_menu.players_pressed.emit()
	await t.process_frame
	t.check(App.current_screen is LocalPlayersScreen and MatchSave.exists() and not t.paused, "the match is kept meanwhile")
	m.vp.free()
	App.go_back()
	await t.process_frame
	t.check_eq(HomeScreen.local_target(), &"saved_match", "and home still finds it")
	App.show_screen(&"saved_match")
	await t.process_frame
	var kept := App.current_screen as SavedMatchScreen
	kept.new_match_button.pressed.emit()
	await t.process_frame
	t.check(App.current_screen is LocalPlayersScreen and MatchSave.exists(), "new match asks who is playing, and lets go of nothing yet")
	App.show_screen(&"empty_screen")
	await t.process_frame
	_fresh()
	return true


func test_all_seats_fit() -> bool:
	_fresh()
	for i in range(2, 6):
		LocalGroup.put(i, "Player name", &"")
	for w: String in WINDOWS:
		for n in [6, 3, 2]:
			while LocalGroup.count() > n:
				LocalGroup.remove(n)
			while LocalGroup.count() < n:
				LocalGroup.put(LocalGroup.count(), "Player name", &"")
			var vp := SubViewport.new()
			vp.size = Vector2i(ScreenFit.canvas_for(WINDOWS[w]))
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			t.root.add_child(vp)
			var s: LocalPlayersScreen = load("res://screens/local_players.tscn").instantiate()
			vp.add_child(s)
			for i in 200:
				await t.process_frame
			var view := Rect2(Vector2.ZERO, Vector2(vp.size))
			t.check(view.encloses(s.card.get_global_rect()), "%s: %d players fit" % [w, n])
			for c: Control in s.tiles:
				t.check(s.card.get_global_rect().encloses(c.get_global_rect()) and c.size.x >= 180.0, "%s: a seat is on the card and big enough to tap" % w)
			vp.free()
	_fresh()
	return true


# --- Colours that differ for colour-blind players ---------------------------------
# Colour blindness simulated in linear RGB (Machado, Oliveira and Fernandes 2009, full
# strength), then the distance between colours in CIE Lab.

const SIM := {
	"full colour": [1, 0, 0, 0, 1, 0, 0, 0, 1],
	"no red cones": [0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998],
	"no green cones": [0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881],
	"no blue cones": [1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900],
}


func _lab(c: Color, m: Array) -> Vector3:
	var l := c.srgb_to_linear()
	var v := [0.0, 0.0, 0.0]
	for i in 3:
		v[i] = clampf(m[i * 3] * l.r + m[i * 3 + 1] * l.g + m[i * 3 + 2] * l.b, 0.0, 1.0)
	var xyz := [(0.4124 * v[0] + 0.3576 * v[1] + 0.1805 * v[2]) / 0.9505, 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2],
		(0.0193 * v[0] + 0.1192 * v[1] + 0.9505 * v[2]) / 1.089]
	var f := xyz.map(func(x: float) -> float: return pow(x, 1.0 / 3.0) if x > 0.008856 else 7.787 * x + 16.0 / 116.0)
	return Vector3(116.0 * f[1] - 16.0, 500.0 * (f[0] - f[1]), 200.0 * (f[1] - f[2]))


func test_player_colours_differ_for_everyone() -> bool:
	for kind: String in SIM:
		var worst := INF
		var pair := ""
		for i in 6:
			for j in range(i + 1, 6):
				var d := _lab(Palette.PLAYER_COLORS[i], SIM[kind]).distance_to(_lab(Palette.PLAYER_COLORS[j], SIM[kind]))
				if d < worst:
					worst = d
					pair = "%d and %d" % [i + 1, j + 1]
		t.check(worst >= 20.0, "%s: players %s differ enough (%.0f)" % [kind, pair, worst])
	return true
