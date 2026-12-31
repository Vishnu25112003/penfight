extends RefCounted
## Tests for the faces (Plan/Art/Faces.md): the whole set is there, and the right mood shows.

var t: SceneTree


func test_every_face_has_every_mood() -> bool:
	t.check_eq(Faces.PLAYERS.size(), 12, "12 player faces")
	var seen := {}
	for id: StringName in Faces.PLAYERS + RivalData.LADDER:
		for mood: StringName in [Faces.NORMAL, Faces.HAPPY, Faces.UPSET]:
			var tex := Faces.texture(id, mood)
			t.check(tex != null and tex.get_size() == Vector2(512, 512), "%s %s is a 512 square" % [id, mood])
			if tex:
				seen[tex] = true
				var img := tex.get_image()
				t.check(img.has_mipmaps(), "%s %s has smaller copies, for small portraits" % [id, mood])
				t.check(img.get_pixel(0, 0).a == 0.0, "%s %s has a clear background" % [id, mood])
	t.check_eq(seen.size(), 69, "23 faces in 3 moods, no picture used twice")
	t.check(Faces.texture(&"style_test_a") == null and Faces.texture(&"") == null, "an old or empty id shows the silhouette")
	return true


func test_rivals_and_moods_in_a_match() -> bool:
	var s := MatchSetup.default_for(2)
	s.faces = [&"player_03", &""] as Array[StringName]
	s.rivals = [&"", &"silent_sam"] as Array[StringName]
	t.check(s.face(1) == Faces.texture(&"silent_sam"), "a rival has their own face")
	t.check(s.end_face(0, 0) == Faces.texture(&"player_03", Faces.HAPPY), "the winner is happy")
	t.check(s.end_face(1, 0) == Faces.texture(&"silent_sam", Faces.UPSET), "the loser is upset")
	t.check(s.end_face(0, -1) == s.face(0), "nobody has won: normal")
	return true


func test_desk_portraits_change_mood() -> bool:
	var h: RefCounted = load("res://tests/suites/test_match_moments.gd").new()
	h.set("t", t)
	var m: Dictionary = h._helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	for p in 2:
		for mood: StringName in screen._moods[p]:
			screen._moods[p][mood] = Faces.texture(Faces.PLAYERS[p], mood)
	await t.process_frame
	await h._win_round_for_p1(desk)
	t.check(screen.portraits[0].face == Faces.texture(&"player_01", Faces.HAPPY), "the round's winner looks happy")
	t.check(screen.portraits[1].face == Faces.texture(&"player_02", Faces.UPSET), "the fallen player looks upset")
	await h._next_round(desk)
	t.check(screen.portraits[0].face == Faces.texture(&"player_01") and screen.portraits[1].face == Faces.texture(&"player_02"), "next round: normal again")
	m.vp.free()
	return true


func test_whole_face_fits_the_card() -> bool:
	for area in [Rect2(6, 6, 100, 140), Rect2(6, 6, 140, 100), Rect2(0, 0, 50, 50)]:
		var r := Portrait.fit_in(area)
		t.check(area.encloses(r) and is_equal_approx(r.size.x, r.size.y), "whole and not stretched in %s" % area)
	return true
