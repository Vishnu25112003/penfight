extends RefCounted
## Tests for Player Card (Plan/Screens/Player Card.md).

var t: SceneTree

const WINDOWS := {
	"small phone": Vector2i(720, 1280),
	"tall phone": Vector2i(1080, 2340),
	"tablet": Vector2i(1600, 2560),
	"phone on its side": Vector2i(2340, 1080),
}
const TAMIL := "கார்த்திகேயன்"
const HINDI := "प्रियंका"


func _open(window: Vector2i, seat := 2, player_name := "", face: StringName = &"", adding := true) -> PlayerCard:
	var vp := SubViewport.new()
	vp.size = Vector2i(ScreenFit.canvas_for(window))
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(vp)
	var c := PlayerCard.open(seat, player_name, face, adding)
	c.keyboard_override = 0.0
	vp.add_child(c)
	for i in 240:
		await t.process_frame
	return c


func test_names_are_cut_by_letters() -> bool:
	t.check_eq(NameCheck.shorten("Abcdefghijklmn"), "Abcdefghijkl", "12 letters, no more")
	t.check_eq(NameCheck.shorten("Kavya"), "Kavya", "a short name stays")
	t.check_eq(NameCheck.shorten(""), "", "empty stays empty")
	t.check_eq(NameCheck.shorten(TAMIL), TAMIL, "a Tamil name of 13 characters but fewer letters stays whole")
	t.check_eq(NameCheck.shorten(HINDI), HINDI, "a Hindi name stays whole")
	t.check_eq(NameCheck.letter_ends("காகி").size(), 2, "a vowel sign is part of its letter")
	t.check_eq(NameCheck.letter_ends(TAMIL).size(), 7, "the Tamil name is 7 letters")
	t.check(not FileAccess.get_file_as_string("res://match/name_check.gd").contains("TextServerManager"), "letters are counted without the text server, which lacks its data on phones")
	var long := NameCheck.shorten("கா".repeat(20))
	t.check_eq(long, "கா".repeat(12), "a long Tamil name is cut between letters")
	for n in [TAMIL.repeat(4), HINDI.repeat(5), "x".repeat(99)]:
		t.check(NameCheck.shorten(n).length() <= NameCheck.KEPT_MAX, "never too long for a kept match")
	return true


func test_name_face_and_portrait() -> bool:
	var c := await _open(WINDOWS["tall phone"])
	t.check_eq(c.portrait.player_name, "player 3", "an empty name shows the default")
	t.check(c.portrait.face == null, "no face yet: the silhouette")
	t.check_eq(c.portrait.color, Palette.PLAYER_COLORS[2], "in the player's colour")
	var got: Array = []
	c.accepted.connect(func(n: String, f: StringName) -> void: got.append([n, f]))
	c.accept_button.pressed.emit()
	t.check_eq(got, [["player 3", &""]], "an empty name gives the default")
	for n in ["Kavya", TAMIL, HINDI]:
		c.name_field.text = n
		c.name_field.text_changed.emit(n)
		t.check_eq(c.portrait.player_name, n, "the portrait follows the typing: %s" % n)
	c.name_field.text = "Abcdefghijklmnop"
	c.name_field.text_changed.emit(c.name_field.text)
	t.check_eq(c.name_field.text, "Abcdefghijkl", "typing stops at 12 letters")
	c.face_buttons[0].button_pressed = true
	t.check(c.portrait.face == c.face_buttons[0].face and c.portrait.face != null, "a face shows at once")
	c.face_buttons[1].button_pressed = true
	t.check(c.face_buttons[1].button_pressed and not c.face_buttons[0].button_pressed, "one face at a time")
	got.clear()
	c.accept()
	t.check_eq(got, [["Abcdefghijkl", Faces.PLAYERS[1]]], "gives back the name and the face")
	c.face_buttons[1].button_pressed = false
	t.check(c.face_id == &"" and c.portrait.face == null, "tapping it again takes it off")
	got.clear()
	c.name_field.text = "sh1t"
	c.accept()
	t.check(got.is_empty() and c.note.text == "Pick a kinder name.", "a rude name is refused, and the card says why")
	var shut := [0]
	c.closed.connect(func() -> void: shut[0] += 1)
	c.back_link.pressed.emit()
	t.check_eq(shut[0], 1, "back closes it")
	c.get_parent().free()
	return true


func test_change_a_player() -> bool:
	var c := await _open(WINDOWS["tall phone"], 0, "Arun", Faces.PLAYERS[0], false)
	t.check_eq(c.name_field.text, "Arun", "opens with the name")
	t.check_eq(c.name_field.caret_column, 4, "ready to type at its end")
	t.check(c.face_buttons[0].button_pressed and c.portrait.face != null, "and the face")
	c.get_parent().free()
	c = await _open(WINDOWS["tall phone"], 1, "player 2", &"gone_face", false)
	t.check_eq(c.name_field.text, "", "a default name is not something to delete first")
	t.check_eq(c.face_id, &"", "a face that is gone falls back to the silhouette")
	c.get_parent().free()
	return true


func test_all_faces_can_be_reached() -> bool:
	for w: String in WINDOWS:
		var c := await _open(WINDOWS[w])
		t.check(c.face_strip is TouchScroll and c.face_buttons.all(func(b: FaceButton) -> bool: return b.mouse_filter == Control.MOUSE_FILTER_PASS), "%s: a swipe on a face moves the strip" % w)
		var view := c.face_strip.get_global_rect()
		var cut := c.face_buttons.filter(func(b: FaceButton) -> bool:
			var r := b.get_global_rect()
			return r.position.x < view.end.x - 30 and r.end.x > view.end.x + 30)
		t.check_eq(cut.size(), 1, "%s: a half face at the edge shows there are more" % w)
		c.face_strip.scroll_horizontal = 99999
		await t.process_frame
		await t.process_frame
		t.check(view.grow(1).encloses(c.face_buttons[-1].get_global_rect()), "%s: the last face comes into view" % w)
		c.get_parent().free()
	return true


func test_stays_above_the_keyboard() -> bool:
	for w: String in WINDOWS:
		var c := await _open(WINDOWS[w])
		var view := c.size
		t.check(c.face_strip.is_visible_in_tree() and c.portrait.visible, "%s: everything shows without the keyboard" % w)
		for part in [0.0, 0.4, 0.5, 0.58]:
			c.keyboard_override = view.y * part
			for i in 3:
				await t.process_frame
			var free := Rect2(0, 0, view.x, view.y - c.keyboard_override)
			for item: Control in [c.name_field, c.accept_button]:
				t.check(item.is_visible_in_tree() and free.encloses(item.get_global_rect()), "%s: %s is above a keyboard of %d%%" % [w, item.name, part * 100])
			t.check(free.encloses(c.card.get_global_rect()), "%s: the whole card is above a keyboard of %d%%" % [w, part * 100])
		c.keyboard_override = 0.0
		for i in 3:
			await t.process_frame
		t.check(c.face_strip.is_visible_in_tree(), "%s: the faces come back" % w)
		c.get_parent().free()
	return true
