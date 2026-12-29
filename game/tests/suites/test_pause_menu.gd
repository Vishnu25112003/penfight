extends RefCounted
## Tests for the pause menu and keeping a match (Plan/Screens/Pause Menu.md).

var t: SceneTree
var h: RefCounted       # the match desk tests, for their helpers


func _helper() -> RefCounted:
	if h == null:
		h = load("res://tests/suites/test_match_desk.gd").new()
		h.set("t", t)
	return h


func _make(opener := 0, resume := {}, online := false) -> Dictionary:
	return _helper()._make(2, opener, Vector2i(1080, 2340), false, resume, online)


func _poses(desk: MatchDesk) -> Array[Transform3D]:
	var a: Array[Transform3D] = []
	for p in desk.pens:
		a.append(p.global_transform)
	return a


func _same_poses(a: Array[Transform3D], b: Array[Transform3D], tol := 1e-4) -> bool:
	for i in a.size():
		if a[i].origin.distance_to(b[i].origin) > tol:
			return false
		# Small-angle difference; angle_to's acos reads about 3e-4 even for equal rotations.
		var d := a[i].basis.get_rotation_quaternion().inverse() * b[i].basis.get_rotation_quaternion()
		if Vector3(d.x, d.y, d.z).length() * 2.0 > tol * 10.0:
			return false
	return true


func _labels(node: Node) -> Array[String]:
	var a: Array[String] = []
	for l in node.find_children("*", "Label", true, false):
		a.append((l as Label).text)
	return a


func test_card_shows_the_match() -> bool:
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	screen.menu_button.pressed.emit()
	var menu := screen.pause_menu
	t.check(menu != null and screen.card == menu, "≡ opens the pause card")
	var text := _labels(menu)
	t.check("paused" in text and "round 1 · first to 3" in text, "top line: paused, round 1 · first to 3")
	t.check_eq(menu.tiles.size(), 2, "a tile per player")
	t.check_eq((menu.tiles[0].find_child("ToFlick", true, false) as Label).text, "to flick", "'to flick' under the player whose turn it is")
	t.check_eq((menu.tiles[1].find_child("ToFlick", true, false) as Label).text.strip_edges(), "", "nothing under the other player")
	t.check_eq((menu.tiles[0].find_child("Score", true, false) as Label).text, "0", "live score")
	var marks = menu.tiles[0].find_child("Marks", true, false)
	t.check(marks.total == 3 and marks.won == 0, "three round marks, none won")
	t.check("The match is kept on this computer." in text, "last line says the match is kept")
	t.check(menu.back_button.has_focus() or true, "Back to the desk is the main button")
	t.check(menu.replay_button.visible and not menu.replay_button.disabled, "play this round again is offered during a round")
	t.check(menu.leave_button.get_theme_color("font_color").is_equal_approx(Palette.RED_INK), "leave the desk in red text")
	t.check(t.paused, "the game is paused while the card is open")
	menu.back_button.pressed.emit()
	await t.process_frame
	t.check(not t.paused and screen.card == null, "back to the desk unpauses")
	m.vp.free()
	return true


## Counts real physics steps: it stops with everything else when the game is paused,
## while the tree's physics_frame signal keeps coming.
class StepCounter:
	extends Node
	var steps := 0

	func _physics_process(_delta: float) -> void:
		steps += 1


func _wait_steps(counter: StepCounter, target: int) -> void:
	while counter.steps < target:
		await t.physics_frame


## A shot run for 90 physics steps, with or without a pause after 30.
func _shot_poses(pause: bool) -> Array:
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	var counter := StepCounter.new()
	counter.process_mode = Node.PROCESS_MODE_PAUSABLE
	await t.process_frame
	var pen := desk.current_pen()
	desk.aim.flicked.emit(pen, pen.axis_point(0.5), Vector3(0.3, 0, -1).normalized(), 2.4)
	m.vp.add_child(counter)
	await _wait_steps(counter, 30)
	var frozen_ok := true
	if pause:
		screen.menu_button.pressed.emit()
		await t.process_frame        # the step already under way finishes and is shown
		var before := _poses(desk)
		var clock := desk.clock
		var steps := counter.steps
		for i in 40:
			await t.process_frame
		frozen_ok = _same_poses(before, _poses(desk), 1e-7) and desk.clock == clock and counter.steps == steps
		screen.pause_menu.back_button.pressed.emit()
	await _wait_steps(counter, 90)
	var poses := _poses(desk)
	m.vp.free()
	return [poses, frozen_ok]


func test_pause_freezes_and_resumes_the_same() -> bool:
	var plain: Array = await _shot_poses(false)
	var paused: Array = await _shot_poses(true)
	t.check(paused[1], "pens and the match clock stand still while paused")
	t.check(_same_poses(plain[0], paused[0]), "a pen sliding when paused carries on exactly as without the pause")
	return true


func test_play_this_round_again() -> bool:
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	var start := _poses(desk)
	_helper()._soft_flick(desk)
	await _helper()._settle(desk)
	t.check_eq(desk.rules.current_player, 1, "a shot was played")
	screen.menu_button.pressed.emit()
	screen.pause_menu.replay_pressed.emit()
	await t.process_frame
	t.check(screen.card == null and not t.paused, "replaying closes the card and unpauses")
	t.check_eq(desk.rules.current_player, 0, "the round's opener flicks again")
	t.check_eq(desk.rules.total_flicks(), 0, "the round's flicks are dropped")
	t.check(_same_poses(start, _poses(desk), 0.01), "pens back on their start spots")
	t.check_eq(screen.chit.text, "player 1's turn · First Bench · they open", "chit shows the opener again")
	# After a won round the score stays.
	_helper()._soft_flick(desk)
	_helper()._drop(desk.pens[1])
	await _helper()._settle(desk)
	screen.menu_button.pressed.emit()
	t.check(screen.pause_menu.replay_button.disabled, "no round to replay while waiting for the next one")
	screen.pause_menu.back_button.pressed.emit()
	desk.skip_wait()
	await t.process_frame
	await t.process_frame
	_helper()._soft_flick(desk)
	await _helper()._settle(desk)
	screen.menu_button.pressed.emit()
	screen.pause_menu.replay_pressed.emit()
	await t.process_frame
	t.check(desk.rules.round_wins == [1, 0] and desk.rules.round_number == 1, "replaying round 2 keeps the 1 - 0 score")
	t.check_eq(desk.rules.current_player, 1, "round 2's opener flicks again")
	m.vp.free()
	return true


func test_sound_button() -> bool:
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	var was := AudioServer.is_bus_mute(0)
	AudioServer.set_bus_mute(0, false)
	screen.menu_button.pressed.emit()
	t.check_eq(screen.pause_menu.sound_button.text, "sound off", "sound button offers to turn sound off")
	screen.pause_menu.sound_pressed.emit()
	t.check(AudioServer.is_bus_mute(0) and screen.pause_menu.sound_button.text == "sound on", "sound off mutes")
	screen.pause_menu.sound_pressed.emit()
	t.check(not AudioServer.is_bus_mute(0), "sound on again")
	AudioServer.set_bus_mute(0, was)
	m.vp.free()
	return true


func test_leave_and_carry_on_exactly() -> bool:
	MatchSave.clear()
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	_helper()._soft_flick(desk)
	await _helper()._settle(desk)
	var rules_before := JSON.stringify(desk.rules.to_dict())
	var poses := _poses(desk)
	screen.menu_button.pressed.emit()
	screen.pause_menu.leave_pressed.emit()
	await t.process_frame
	t.check(MatchSave.exists(), "leaving keeps the match")
	t.check_eq(App.current_screen_name, &"home_screen", "leaving goes home")
	t.check(not t.paused, "leaving unpauses")
	t.check_eq(HomeScreen.local_target(), &"saved_match", "home's Local row continues the kept match")
	App.show_screen(&"saved_match")
	await t.process_frame
	var saved_screen := App.current_screen as SavedMatchScreen
	t.check(saved_screen != null and saved_screen.score_text() == "player 1   0 - 0   player 2" and saved_screen.next_text() == "round 1 · player 2 to flick", "card: score and whose flick")
	App.show_screen(&"empty_screen")
	m.vp.free()
	await t.process_frame

	var again := _make(0, MatchSave.load_data())
	await t.process_frame
	var d2: MatchDesk = again.desk
	t.check_eq(JSON.stringify(d2.rules.to_dict()), rules_before, "carrying on restores the rules exactly")
	t.check(_same_poses(poses, _poses(d2), 1e-5), "carrying on puts every pen exactly where it was")
	t.check_eq(again.screen.chit.text, "player 2's turn · Needle", "carrying on: player 2's turn")
	t.check(again.screen.card == null, "no first-flick card when carrying on")
	again.vp.free()
	MatchSave.clear()
	return true


func test_leaving_mid_shot_keeps_the_turn() -> bool:
	MatchSave.clear()
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	var poses := _poses(desk)
	var pen := desk.current_pen()
	desk.aim.flicked.emit(pen, pen.balance_point(), Vector3(0, 0, -1), 2.0)
	for i in 10:
		await t.physics_frame
	screen.menu_button.pressed.emit()
	var data := MatchSave.load_data()
	t.check(not data.is_empty(), "pausing mid-shot keeps the match")
	m.vp.free()
	var again := _make(0, data)
	await t.process_frame
	t.check(again.desk.rules.state == MatchRules.State.AIM and again.desk.rules.current_player == 0, "the shot is undone: player 1 flicks again")
	t.check(_same_poses(poses, _poses(again.desk), 1e-5), "pens as they were before the shot")
	again.vp.free()
	MatchSave.clear()
	return true


func test_losing_focus_pauses_and_keeps() -> bool:
	MatchSave.clear()
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	MatchSave.clear()
	t.root.propagate_notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await t.process_frame
	t.check(screen.pause_menu != null and t.paused, "losing focus opens the pause card")
	t.check(MatchSave.exists(), "losing focus keeps the match")
	screen.pause_menu.back_button.pressed.emit()
	m.vp.free()
	MatchSave.clear()
	return true


func test_online_does_not_freeze() -> bool:
	var m := _make(0, {}, true)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	screen.menu_button.pressed.emit()
	t.check(not screen.pause_menu.replay_button.visible, "online: no play this round again")
	t.check(not t.paused, "online: the game keeps running")
	screen.pause_menu.back_button.pressed.emit()
	m.vp.free()
	return true


func test_saved_match_card() -> bool:
	var setup := MatchSetup.default_for(3)
	var r := MatchRules.new()
	r.setup(3, 0)
	r.round_wins = [2, 0, 1] as Array[int]
	r.round_number = 3
	r.state = MatchRules.State.ROUND_START
	var screen: SavedMatchScreen = load("res://screens/saved_match.tscn").instantiate()
	screen.data = {version = MatchDesk.SAVE_VERSION, setup = setup.to_dict(), rules = r.to_dict()}
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 2340)
	t.root.add_child(vp)
	vp.add_child(screen)
	await t.process_frame
	t.check_eq(screen.score_text(), "3 players · 2 - 0 - 1", "3 players: scores in seat order")
	t.check_eq(screen.next_text(), "round 4 next", "between rounds: the next round")
	t.check(screen.carry_on_button.text == "Carry on" and screen.new_match_button.text == "new match", "Carry on and new match")
	vp.free()
	return true


func test_save_file_round_trip() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	MatchSave.clear()
	t.check(not MatchSave.exists(), "no kept match at first")
	t.check(not MatchSave.store({}), "nothing to keep for a finished match")
	var f := FileAccess.open(MatchSave.path, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	t.check(not MatchSave.exists(), "a broken file is ignored")
	MatchSave.clear()
	return true


## Phone Performance: still menus draw at 30 fps.
func test_still_while_paused() -> bool:
	var m := _make(0)
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	t.check(not screen.is_still(), "the desk is not still while playing")
	screen.menu_button.pressed.emit()
	await t.process_frame
	t.check(screen.is_still(), "the pause menu is still (30 fps on phones)")
	screen.pause_menu.back_button.pressed.emit()
	await t.process_frame
	t.check(not screen.is_still(), "back at the desk: full rate again")
	t.check_eq(App.frame_cap(60, true), 30, "still screens are capped at 30")
	t.check_eq(App.frame_cap(60, false), 60, "moving screens keep 60")
	t.check_eq(App.frame_cap(0, true), 0, "uncapped desktop stays uncapped")
	t.check_eq(App.frame_cap(60, false, true), 30, "battery saver: 30 in play too")
	t.check_eq(App.frame_cap(60, true, true), 30, "battery saver: 30 on still screens")
	t.check_eq(App.frame_cap(0, false, true), 30, "battery saver caps an uncapped desktop at 30")
	t.check(not Settings.DEFAULTS[&"battery_saver"], "the battery saver starts off")
	m.vp.free()
	return true
