extends RefCounted
## Tests for Solo Entry (Plan/Screens/Solo Entry.md): the name check, the saved name and the page.

var t: SceneTree


func test_name_check() -> bool:
	for good in ["Arun", "Priya K", "  Meena   R ", "rk_07", "S.Kumar", "அருண்", "प्रिया", "Grapes", "Kutti", "Sunni Ali"]:
		t.check_eq(NameCheck.problem(good), "", "fine: %s" % good)
	t.check_eq(NameCheck.clean("  Meena   R "), "Meena R", "spaces tidied")
	t.check_eq(NameCheck.problem("A"), "Write at least 2 letters.", "too short")
	t.check_eq(NameCheck.problem("Abcdefghijklmnopq"), "Keep it to 16 letters or fewer.", "too long")
	t.check_eq(NameCheck.problem("1234"), "Put at least one letter in it.", "numbers only")
	t.check_eq(NameCheck.problem("arun<3"), "Use letters, numbers, spaces and . _ - only.", "odd signs")
	t.check_eq(NameCheck.problem("www.x.com"), "No links in names, please.", "no links")
	for rude in ["fuck", "F.U.C.K", "fuuuck", "sh1t", "big dick", "mc", "Chutiya", "b1tch boy"]:
		t.check_eq(NameCheck.problem(rude), "Pick a kinder name.", "caught: %s" % rude)
	return true


func test_name_is_kept() -> bool:
	PlayerProfile.use_file("user://test_profile.json")
	SaveFile.remove(PlayerProfile.path)
	PlayerProfile.load_file()
	t.check(not PlayerProfile.has_name(), "a new player has no name")
	t.check_eq(PlayerProfile.set_player_name("x"), "Write at least 2 letters.", "a bad name is refused")
	t.check(not PlayerProfile.has_name(), "and not kept")
	t.check_eq(PlayerProfile.set_player_name(" Kavya "), "", "a good name is kept")
	PlayerProfile.load_file()
	t.check_eq(PlayerProfile.player_name(), "Kavya", "after a restart too")
	SaveFile.remove(PlayerProfile.path)
	PlayerProfile.load_file()
	return true


const SIZES := [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(2340, 1080), Vector2i(1280, 800), Vector2i(1920, 1080)]


func _no_name() -> void:
	PlayerProfile.use_file("user://test_profile.json")
	SaveFile.remove(PlayerProfile.path)
	PlayerProfile.load_file()


func test_sheet_fits_and_says_where_the_name_goes() -> bool:
	_no_name()
	for size in SIZES:
		var vp := SubViewport.new()
		vp.size = size
		t.root.add_child(vp)
		var screen: SoloEntryScreen = load("res://screens/solo_entry.tscn").instantiate()
		vp.add_child(screen)
		await t.process_frame
		await t.process_frame
		var view := Rect2(Vector2.ZERO, Vector2(size))
		for c: Control in [screen.name_field, screen.deal_button]:
			t.check(view.encloses(c.get_global_rect()), "%s: %s shows without scrolling" % [size, c.name])
		t.check(vp.gui_get_focus_owner() == screen.name_field, "%s: the name field is ready to type in" % size)
		t.check_eq(screen.note.text, SoloEntryScreen.NOTE_LOCAL, "says the name stays on this phone")
		t.check(screen.sign_in_link == null, "no sign in until Sign In is built")
		t.check(screen.box_button != null and view.encloses(screen.box_button.get_global_rect()), "%s: the tin in the corner" % size)
		var texts: Array[String] = []
		for l in screen.find_children("*", "Label", true, false):
			texts.append((l as Label).text.to_upper())
		for theirs in ["THE CLASS CHAMPIONSHIP", "DEAL ME IN", "THE PRIZE", "YOUR NAME"]:
			t.check(not theirs in texts and screen.deal_button.text.to_upper() != theirs, "not the site's words: %s" % theirs)
		vp.free()
	return true


func test_name_then_first_rival() -> bool:
	_no_name()
	PenCollection.use_file("user://test_pens.json")
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()
	App.show_screen(App.HOME)
	await t.process_frame
	var home := App.current_screen as HomeScreen
	t.check(home.solo_card != null, "the home screen has the solo card")
	t.check(home.solo_card.stamp_view.text == "0 OF 11 BEATEN", "nobody beaten yet")
	home.solo_card.button.pressed.emit()              # tap 1
	await t.process_frame
	t.check(App.current_screen is SoloEntryScreen, "a new player gets the sign-up sheet")
	var screen := App.current_screen as SoloEntryScreen
	screen.name_field.text = "f.u.c.k"
	screen.deal_button.pressed.emit()
	await t.process_frame
	t.check(App.current_screen == screen and screen.note.text == "Pick a kinder name.", "a rude name is refused, and the sheet says why")
	screen.name_field.text_changed.emit("Kav")
	t.check_eq(screen.note.text, SoloEntryScreen.NOTE_LOCAL, "typing again clears the message")
	screen.name_field.text = "Kavya"
	screen.deal_button.pressed.emit()                  # tap 2
	await t.process_frame
	t.check_eq(App.current_screen_name, &"solo_ladder", "I'm in: on to the ladder")
	await t.process_frame
	var ladder := App.current_screen as SoloLadderScreen
	t.check(ladder.card != null and ladder.card.find_child("RivalName", true, false).text == "LUNCHBOX LATA", "with the first rival's card open")
	SoloLadderScreen.match_screen = &"empty_screen"
	ladder.flick_off_button.pressed.emit()             # tap 3
	t.check_eq(App.current_screen_name, &"empty_screen", "Flick off: the match against the first rival")
	var setup := App.next_match as MatchSetup
	t.check(setup != null and setup.names[0] == "Kavya" and setup.pen_ids[0] == &"first_bench", "the player, with their name and chosen pen")
	t.check(setup != null and setup.rivals[1] == RivalData.LADDER[0] and setup.names[1] == "Lunchbox Lata", "against the first rival, who plays her own pen")
	t.check(setup != null and setup.pen_ids[1] == &"needle" and setup.solo, "Lata's pen; a solo match")
	SoloProgress.give_up()
	# Next time the sheet is skipped.
	App.show_screen(App.HOME)
	await t.process_frame
	(App.current_screen as HomeScreen).start_solo()
	await t.process_frame
	t.check_eq(App.current_screen_name, &"solo_ladder", "a player with a name skips the sheet")
	t.check((App.current_screen as SoloLadderScreen).card == null, "and no card opens by itself then")
	App.next_match = null
	SoloLadderScreen.match_screen = &"match_desk"
	App.show_screen(App.HOME)
	await t.process_frame
	_no_name()
	return true


func test_the_tin_opens_from_the_sheet() -> bool:
	_no_name()
	App.show_screen(&"solo_entry")
	await t.process_frame
	(App.current_screen as SoloEntryScreen).box_button.pressed.emit()
	await t.process_frame
	t.check(App.current_screen is PenBoxScreen, "the tin opens the Pen Box")
	(App.current_screen as PenBoxScreen).shut()
	for i in 900:
		if App.current_screen_name == &"solo_entry":
			break
		await t.process_frame
	t.check_eq(App.current_screen_name, &"solo_entry", "shutting the box comes back to the sheet")
	App.show_screen(App.HOME)
	await t.process_frame
	return true
