extends RefCounted
## Tests for the Solo Championship (Plan/Screens/Solo Championship.md): points, stakes,
## pens moving, closing the app mid-match, the title and its defence, the ladder screen
## and the certificate.

var t: SceneTree


func _fresh() -> void:
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()
	SaveFile.remove(SoloProgress.path)
	MatchSave.clear(true)
	SoloProgress.load_file()


## Plays (on paper) the next match: start with a stake, then win or lose.
func _play(stake: StringName, won: bool) -> Dictionary:
	var s := SoloProgress.start(stake)
	t.check(s != null, "the match starts with the %s at stake" % stake)
	return SoloProgress.finish(won)


func test_points_in_one_file() -> bool:
	var rules := SoloRules.get_rules()
	t.check(rules != null, "data/solo/solo_rules.tres loads")
	var last := 0
	for id in RivalData.LADDER:
		var p := rules.points_for(id)
		t.check(p > last, "%s pays more than the rival before (%d)" % [id, p])
		last = p
	t.check_eq(rules.loss_for(&"sleepy_siddhu"), 8, "a loss costs half a win, rounded up")
	t.check_eq(rules.points_for(&"silent_sam", true), 30, "a defence pays half")
	t.check_eq(rules.challengers().size(), 6, "the top six challenge the champion")
	t.check(not "points" in RivalData.new(), "points are no longer kept in each rival's file")
	return true


func test_stake_win_and_lose() -> bool:
	_fresh()
	t.check_eq(SoloProgress.next_rival(), &"lunchbox_lata", "first up: Lunchbox Lata")
	t.check_eq(SoloProgress.state(0), SoloProgress.State.NEXT, "she is next")
	t.check_eq(SoloProgress.state(1), SoloProgress.State.LOCKED, "the rest are locked")
	t.check(SoloProgress.start(&"needle") == null, "a pen not in the box cannot be staked")
	var s := SoloProgress.start(&"first_bench")
	t.check(s.solo and s.pen_ids[0] == &"first_bench" and s.rivals[1] == &"lunchbox_lata" and s.opener == 0, "a solo match with the staked pen")
	var r := SoloProgress.finish(true)
	t.check(r.won and r.pen_won == &"needle" and r.points == 10, "win: her Needle and 10 points")
	t.check(PenCollection.owns(&"needle"), "the Needle is in the box")
	t.check_eq(SoloProgress.beaten(), 1, "one beaten")
	t.check_eq(SoloProgress.state(0), SoloProgress.State.BEATEN, "Lata is beaten")
	t.check_eq(SoloProgress.result_lines(r), ["You beat Lunchbox Lata!", "The Needle goes in your box. +10 points"] as Array[String], "the result sheet says so")
	r = _play(&"needle", false)
	t.check(not r.won and r.pen_lost == &"needle" and r.points == -8, "lose: the staked Needle goes, and 8 points")
	t.check(not PenCollection.owns(&"needle") and PenCollection.chosen() == &"first_bench", "the Needle has left the box")
	t.check_eq(SoloProgress.points(), 2, "10 - 8 = 2 points")
	t.check_eq(SoloProgress.beaten(), 1, "a loss does not move the ladder")
	t.check_eq(SoloProgress.result_lines(r)[1], "The Needle leaves your box. -8 points", "the sheet says what left")
	r = _play(&"first_bench", false)
	t.check(r.pen_lost == &"" and PenCollection.owns(&"first_bench"), "the starting pen can never be lost")
	t.check_eq(SoloProgress.points(), 0, "points never go below 0")
	t.check_eq(SoloProgress.result_lines(r)[1], "Your First Bench is safe. -2 points", "the sheet says the pen is safe")
	SoloProgress.load_file()
	t.check(SoloProgress.beaten() == 1 and SoloProgress.points() == 0, "kept after a restart")
	_fresh()
	return true


func test_closing_the_app_cannot_copy_or_lose_a_pen() -> bool:
	_fresh()
	PenCollection.add(&"gel_gundu")
	# Started but closed before the match was ever kept: called off, nothing lost.
	SoloProgress.start(&"gel_gundu")
	SoloProgress.load_file()
	t.check(SoloProgress.pending().is_empty() and PenCollection.owns(&"gel_gundu"), "a match never kept is called off")
	# Kept half way: it waits to be carried on.
	SoloProgress.start(&"gel_gundu")
	MatchSave.store({version = 1}, true)          # not a real match: refused
	t.check(not MatchSave.exists(true), "a broken kept match is not a kept match")
	SoloProgress.load_file()
	t.check(SoloProgress.pending().is_empty(), "so the match is called off")
	# Closed after the result was written but before the pens and points were.
	SoloProgress.start(&"gel_gundu")
	var f := FileAccess.open(SoloProgress.path, FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	f.close()
	d.pending.result = "lost"
	f = FileAccess.open(SoloProgress.path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	SoloProgress.load_file()
	t.check(not PenCollection.owns(&"gel_gundu") and SoloProgress.pending().is_empty(), "the loss is finished on the next start")
	# Closed after the pen moved but before points: finishing again moves nothing twice.
	SoloProgress.start(&"first_bench")
	f = FileAccess.open(SoloProgress.path, FileAccess.READ)
	d = JSON.parse_string(f.get_as_text())
	f.close()
	d.pending.result = "won"
	f = FileAccess.open(SoloProgress.path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	PenCollection.add(&"needle")                  # the pen had already moved
	SoloProgress.load_file()
	t.check_eq(PenCollection.owned().count(&"needle"), 1, "one Needle, never two")
	t.check(SoloProgress.points() == 10 and SoloProgress.beaten() == 1, "points and the ladder once")
	SoloProgress.load_file()
	t.check(SoloProgress.points() == 10 and SoloProgress.beaten() == 1, "and not again on the next start")
	t.check(SoloProgress.finish(true).is_empty(), "no match, nothing to finish")
	_fresh()
	return true


func test_kept_solo_match_has_its_own_file() -> bool:
	_fresh()
	t.check(MatchSave.solo_path != MatchSave.path and MatchSave.solo_path.begins_with("user://test_"), "solo matches keep to their own (test) file")
	var s := SoloProgress.start(&"first_bench")
	var data := {version = MatchDesk.SAVE_VERSION, setup = s.to_dict(), rules = _rules_dict()}
	MatchSave.store(data, true)
	t.check(MatchSave.exists(true) and SoloProgress.has_kept_match(), "the solo match is kept")
	t.check_eq(MatchSetup.from_dict(MatchSave.load_data(true).setup).solo, true, "and stays a solo match")
	MatchSave.clear(true)
	_fresh()
	return true


func _rules_dict() -> Dictionary:
	var r := MatchRules.new()
	r.setup(2, 0)
	r.round_number = 1
	r.state = MatchRules.State.AIM
	return r.to_dict()


func test_champion_and_title_defence() -> bool:
	_fresh()
	for i in RivalData.LADDER.size():
		var r := _play(&"first_bench", true)
		if i == RivalData.LADDER.size() - 1:
			t.check(r.new_champion and r.crown_won, "beating the eleventh: champion, and the Triangle Crown")
			t.check_eq(SoloProgress.result_lines(r)[0], "CLASS CHAMPION! The Triangle Crown is yours.", "the sheet says so")
	t.check(SoloProgress.is_champion() and SoloProgress.ever_champion(), "champion")
	t.check(PenCollection.owns(&"triangle_crown"), "the Triangle Crown is in the box")
	t.check(SoloProgress.champion_on() != "", "the date is kept for the certificate")
	t.check(SoloProgress.next_rival() in SoloRules.get_rules().challengers(), "a challenger from the top of the ladder")
	t.check_eq(SoloProgress.state(10), SoloProgress.State.BEATEN, "everyone beaten")
	var before := SoloProgress.points()
	var ch := SoloProgress.next_rival()
	var r := _play(&"triangle_crown", true)
	t.check(r.defence and SoloProgress.defences() == 1, "a defence won")
	t.check_eq(SoloProgress.points() - before, SoloRules.get_rules().points_for(ch, true), "pays half the challenger's points")
	t.check(SoloProgress.next_rival() != ch, "a new challenger next time")
	r = _play(&"triangle_crown", false)
	t.check(r.title_lost and not SoloProgress.is_champion(), "a defence lost: the title goes")
	t.check(not PenCollection.owns(&"triangle_crown"), "and the staked Crown with it")
	t.check(SoloProgress.ever_champion(), "the certificate stays")
	t.check_eq(SoloProgress.next_rival(), &"champion_chitra", "beat the eleventh again to win the title back")
	r = _play(&"first_bench", true)
	t.check(r.new_champion and r.crown_won and SoloProgress.is_champion(), "title and Crown won back")
	_fresh()
	return true


func test_ladder_screen() -> bool:
	_fresh()
	SoloLadderScreen.match_screen = &"empty_screen"
	App.show_screen(&"solo_ladder")
	await t.process_frame
	var ladder := App.current_screen as SoloLadderScreen
	t.check_eq(ladder.rows.size(), 11, "eleven rivals")
	t.check(not ladder.rows[0].disabled and ladder.rows[1].disabled, "only the next rival can be played")
	t.check_eq(ladder.rows[1].state_label.text, "locked", "the rest are locked")
	t.check(ladder.summary.text == "0 points · 0 of 11 beaten", "the summary")
	t.check(ladder.card == null, "no card by itself")
	ladder.rows[3].pressed.emit()
	t.check(ladder.card == null, "a locked rival has no card")
	ladder.rows[0].pressed.emit()
	t.check(ladder.card != null, "the next rival's card")
	t.check_eq((ladder.card.find_child("RivalLine", true, false) as Label).text, RivalData.load_rival(&"lunchbox_lata").line, "one line about her")
	t.check_eq((ladder.card.find_child("WinLine", true, false) as Label).text, "WIN: +10 points and the Needle", "what a win pays")
	t.check_eq(ladder.stake_buttons.keys(), [&"first_bench"] as Array, "stake: only pens in the box")
	t.check(ladder.warning.text.contains("can never be lost"), "the reserve: only points at risk")
	ladder.back()
	t.check(ladder.card_layer == null, "back closes the card")
	PenCollection.add(&"gel_gundu")
	ladder.rows[0].pressed.emit()
	(ladder.stake_buttons[&"gel_gundu"] as Button).button_pressed = true
	t.check_eq(ladder.warning.text, "Lose, and the Gel Gundu leaves your box for good.", "a clear warning for a real stake")
	ladder.flick_off_button.pressed.emit()
	t.check_eq(App.current_screen_name, &"empty_screen", "Flick off starts the match")
	t.check((App.next_match as MatchSetup).pen_ids[0] == &"gel_gundu", "played with the staked pen")
	t.check_eq(PenCollection.chosen(), &"gel_gundu", "which becomes the chosen pen")
	# Left half way: the ladder offers carry on or give up.
	var data := {version = MatchDesk.SAVE_VERSION, setup = (App.next_match as MatchSetup).to_dict(), rules = _rules_dict()}
	App.next_match = null
	MatchSave.store(data, true)
	App.show_screen(&"solo_ladder")
	await t.process_frame
	ladder = App.current_screen as SoloLadderScreen
	t.check(ladder.carry_on_button != null and ladder.give_up_button != null, "a kept match: carry on or give up")
	t.check((ladder.kept_box.find_child("KeptLine", true, false) as Label).text.contains("Gel Gundu is at stake"), "says what is at stake")
	t.check(ladder.rows[0].disabled, "no new match while one is kept")
	ladder.carry_on_button.pressed.emit()
	t.check(App.next_match != null and not App.resume_match.is_empty(), "carry on resumes the kept match")
	App.next_match = null
	App.resume_match = {}
	App.show_screen(&"solo_ladder")
	await t.process_frame
	ladder = App.current_screen as SoloLadderScreen
	ladder.give_up_button.pressed.emit()
	t.check(not PenCollection.owns(&"gel_gundu"), "giving up is a loss: the stake goes")
	t.check(not MatchSave.exists(true) and ladder.carry_on_button == null, "and the kept match is gone")
	SoloLadderScreen.match_screen = &"match_desk"
	App.show_screen(App.HOME)
	await t.process_frame
	_fresh()
	return true


func test_ladder_fits_every_screen() -> bool:
	_fresh()
	for size in [Vector2i(1080, 2340), Vector2i(2340, 1080), Vector2i(1280, 800)]:
		var vp := SubViewport.new()
		vp.size = size
		t.root.add_child(vp)
		var screen: SoloLadderScreen = load("res://screens/solo_ladder.tscn").instantiate()
		vp.add_child(screen)
		await t.process_frame
		await t.process_frame
		screen.open_card(&"lunchbox_lata")
		await t.process_frame
		await t.process_frame
		var view := Rect2(Vector2.ZERO, Vector2(size))
		t.check(view.encloses(screen.card.get_global_rect()), "%s: the rival card fits %s" % [size, screen.card.get_global_rect()])
		t.check(view.encloses(screen.flick_off_button.get_global_rect()), "%s: Flick off on screen" % size)
		vp.free()
	return true


func test_certificate() -> bool:
	_fresh()
	App.show_screen(&"certificate")
	await t.process_frame
	await t.process_frame
	t.check_eq(App.current_screen_name, &"solo_ladder", "no certificate before the title")
	for i in RivalData.LADDER.size():
		_play(&"first_bench", true)
	App.show_screen(App.HOME)
	await t.process_frame
	t.check_eq((App.current_screen as HomeScreen).solo_card.stamp_view.text, "CHAMPION", "the home card says champion")
	App.show_screen(&"certificate")
	await t.process_frame
	var c := App.current_screen as CertificateScreen
	t.check(c != null and c.sheet != null, "the certificate")
	t.check_eq(c.ladder_button.text, "Defend your title", "then defend the title")
	t.check_eq(CertificateScreen.CertificateSheet._nice_date("2026-12-28"), "28 December 2026", "a written date")
	t.check(view_fits(c), "the sheet and buttons fit")
	c.back()
	t.check_eq(App.current_screen_name, &"solo_ladder", "back to the ladder")
	var ladder := App.current_screen as SoloLadderScreen
	t.check(ladder.certificate_link.visible and ladder.summary.text.begins_with("CLASS CHAMPION"), "the ladder shows the title and the certificate link")
	t.check(ladder.kept_box.find_child("Defend", true, false) != null, "and the challenger")
	App.show_screen(App.HOME)
	await t.process_frame
	_fresh()
	return true


## The words must say where the picture really is: the game's folder is private on a phone.
func test_certificate_picture_place() -> bool:
	t.check(not CertificateScreen._add_to_gallery("/nowhere.png"), "no gallery on this computer")
	t.check(not CertificateScreen.saved_words(false).contains("gallery"), "it does not claim the gallery when it is not there")
	t.check(CertificateScreen.saved_words(true).contains("gallery"), "and says the gallery when it is")
	return true


func view_fits(c: CertificateScreen) -> bool:
	var view := Rect2(Vector2.ZERO, c.size)
	var sheet := Rect2(c.sheet.position, CertificateScreen.SHEET * c.sheet.scale)
	return view.encloses(sheet) and view.encloses(c.buttons.get_global_rect())
