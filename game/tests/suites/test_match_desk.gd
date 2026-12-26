extends RefCounted
## Tests for the match desk (Plan/Screens/Match Desk.md): MatchDesk and its screen.

var t: SceneTree

const FIRST_TIME := "user://test_first_time.cfg"
const PORTRAIT := Vector2i(1080, 2340)


## A world like main.tscn (Room and Desk) and a match desk screen, in their own viewport.
## window: a phone window size; the viewport gets the canvas size the UI really has.
func _make(count := 2, opener := 1, window := PORTRAIT, first_time := false, resume := {}, online := false) -> Dictionary:
	MatchDeskScreen.first_time_path = FIRST_TIME
	MatchSave.path = "user://test_saved_match.json"
	if not first_time:
		MatchDeskScreen.mark_seen(MatchDeskScreen.FIRST_CARD)
		MatchDeskScreen.mark_seen(MatchDeskScreen.CANCEL_TIP)
	var vp := SubViewport.new()
	vp.size = Vector2i(ScreenFit.canvas_for(window))
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(vp)
	var world := Node3D.new()
	world.name = "Main"
	var room: Node3D = load("res://room/classroom.tscn").instantiate()
	room.name = "Room"
	world.add_child(room)
	var desk_body: Node3D = load("res://match/desk_body.tscn").instantiate()
	desk_body.name = "Desk"
	world.add_child(desk_body)
	vp.add_child(world)
	var screen: MatchDeskScreen = load("res://screens/match_desk.tscn").instantiate()
	screen.world = world
	var setup := MatchSetup.default_for(count)
	setup.opener = opener
	setup.online = online
	screen.setup = setup
	screen.resume = resume
	vp.add_child(screen)
	return {vp = vp, screen = screen, desk = screen.desk}


func _clear_first_time() -> void:
	if FileAccess.file_exists(FIRST_TIME):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(FIRST_TIME))


## Waits until the shot is over (or a few seconds of game time pass).
func _settle(desk: MatchDesk) -> void:
	for i in 240 * 12:
		await t.physics_frame
		if desk.rules.state != MatchRules.State.PENS_MOVING:
			return


## A gentle flick of the current pen straight along the desk.
func _soft_flick(desk: MatchDesk) -> void:
	var pen := desk.current_pen()
	desk.aim.flicked.emit(pen, pen.balance_point(), Vector3(0, 0, -1), 0.5)


## Drops a pen off the desk, as if knocked off, while a shot is running.
func _drop(pen: Pen) -> void:
	var tr := Transform3D(Basis(), Vector3(0, -4, 6))
	PhysicsServer3D.body_set_state(pen.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, tr)
	pen.global_transform = tr


func test_start_spots() -> bool:
	var two := [MatchDesk.spot(0, 2, PenPhysics.DESK_SIZE), MatchDesk.spot(1, 2, PenPhysics.DESK_SIZE)]
	t.check(two[0].pos.y > 2.0 and two[1].pos.y < -2.0, "two players: spot 0 at the near end, spot 1 at the far end")
	t.check(absf(two[0].yaw) < 0.01 and absf(two[1].yaw) < 0.01, "two players: pens lie across the desk, cap to the right")
	for n in range(2, 7):
		var size := PenPhysics.DESK_SIZE_WIDE if n >= MatchDesk.WIDE_FROM else PenPhysics.DESK_SIZE
		var ok_inside := true
		var closest := 99.0
		for i in n:
			var s: Dictionary = MatchDesk.spot(i, n, size)
			var tip := Vector2(cos(s.yaw), -sin(s.yaw)) * 0.75
			for e in [s.pos + tip, s.pos - tip]:
				if absf(e.x) > size.x * 0.5 - 0.25 or absf(e.y) > size.y * 0.5 - 0.25:
					ok_inside = false
			for j in i:
				closest = minf(closest, s.pos.distance_to(MatchDesk.spot(j, n, size).pos))
		t.check(ok_inside, "%d players: every pen starts well inside the desk" % n)
		t.check(closest >= 2.0, "%d players: start spots at least 2 units apart (%.2f)" % [n, closest])
	return true


func test_match_starts() -> bool:
	var m := _make(2, 1)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	t.check_eq(desk.pens.size(), 2, "one pen per player")
	t.check_eq(desk.rules.current_player, 1, "the chosen opener flicks first")
	var near := desk.pens[1].global_position
	t.check(near.z > 2.0 and desk.pens[0].global_position.z < -2.0, "the opener starts at the near end (z %.2f)" % near.z)
	t.check(absf(desk.pens[1].global_position.y - desk.pens[1].rest_height()) < 0.01, "pen lies on the desk")
	t.check_eq(screen.chit.text, "player 2's turn · Needle · they open", "chit says whose turn, their pen and that they open")
	t.check(screen.portraits[1].active and not screen.portraits[0].active, "the player to flick is bright, the other dim")
	t.check(desk.aim.active_pen == desk.pens[1] and desk.aim.enabled, "only player 2's pen can be picked")
	t.check(desk.pens[0].band_color.is_equal_approx(Palette.PLAYER_COLORS[0]) and desk.pens[1].band_color.is_equal_approx(Palette.PLAYER_COLORS[1]), "bands in the players' colours")
	var board := desk.room.get_node("Chalkboard") as Chalkboard
	t.check(board.is_showing_match(), "chalkboard shows the match")
	t.check(board.match_names == PackedStringArray(["player 1", "player 2"]) and board.match_scores == [0, 0] and board.match_line == "first to 3", "board: names, 0 - 0, first to 3 (%s)" % [board.match_line])
	screen._layout()
	t.check(screen.flick_label.visible and screen.flick_label.text == "player 2's flick", "label over the pen: player 2's flick")
	var world := desk.world
	screen.queue_free()
	await t.process_frame
	await t.process_frame
	t.check(not board.is_showing_match(), "leaving the match puts the board back")
	t.check(world.get_node_or_null("MatchPens") == null, "leaving the match removes the pens")
	m.vp.free()
	return true


func test_shot_passes_turn() -> bool:
	var m := _make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	_soft_flick(desk)
	t.check_eq(desk.rules.state, MatchRules.State.PENS_MOVING, "flick starts the shot")
	t.check(not desk.aim.enabled, "no aiming while pens move")
	await _settle(desk)
	t.check_eq(desk.rules.state, MatchRules.State.AIM, "after the pens stop, the next turn")
	t.check_eq(desk.rules.current_player, 1, "turn passed to player 2")
	t.check_eq(screen.chit.text, "player 2's turn · Needle", "no 'they open' after the first flick")
	t.check(screen.portraits[1].active and not screen.portraits[0].active, "portraits follow the turn")
	t.check(desk.aim.active_pen == desk.pens[1] and desk.aim.enabled, "player 2 may aim now")
	# A flick of the wrong pen is ignored.
	desk.aim.flicked.emit(desk.pens[0], desk.pens[0].balance_point(), Vector3(0, 0, -1), 1.0)
	t.check_eq(desk.rules.state, MatchRules.State.AIM, "the other player's pen cannot be flicked")
	m.vp.free()
	return true


func test_knockout_wins_round_and_next_round_rotates() -> bool:
	var m := _make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	_soft_flick(desk)
	_drop(desk.pens[1])
	await _settle(desk)
	t.check_eq(desk.rules.state, MatchRules.State.ROUND_WON, "the other pen fell: round won")
	t.check(desk.is_waiting(), "a short wait before the next round")
	t.check_eq(screen.chit.text, "player 1 knocked player 2 off", "chit says what happened")
	var board := desk.room.get_node("Chalkboard") as Chalkboard
	t.check(board.match_scores == [1, 0], "chalk score 1 - 0")
	t.check(not desk.aim.enabled, "no aiming during the wait")
	desk.skip_wait()
	await t.process_frame
	await t.process_frame
	t.check_eq(desk.rules.state, MatchRules.State.AIM, "next round started after the wait")
	t.check_eq(desk.rules.current_player, 1, "the first flick moves to player 2 in round 2")
	t.check(desk.pens[1].global_position.z > 2.0 and desk.pens[0].global_position.z < -2.0, "start spots swapped: round 2's opener is now nearest")
	t.check(not desk.pens[1].is_out(), "the fallen pen is back on the desk")
	t.check(screen.chit.text.ends_with("they open"), "chit says who opens round 2")
	m.vp.free()
	return true


func test_full_match_ends_with_card() -> bool:
	var m := _make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	var winners: Array[int] = []
	desk.match_over.connect(func(p: int) -> void: winners.append(p))
	await t.process_frame
	for r in 3:
		# Player 1 wins every round: on their turn they knock player 2 off; on player 2's
		# turn player 2 misses first.
		if desk.rules.current_player == 1:
			_soft_flick(desk)
			await _settle(desk)
		_soft_flick(desk)
		_drop(desk.pens[1])
		await _settle(desk)
		if r < 2:
			desk.skip_wait()
			await t.process_frame
			await t.process_frame
	t.check_eq(desk.rules.state, MatchRules.State.MATCH_WON, "first to 3 wins the match")
	t.check(not MatchSave.exists(), "a finished match is not kept")
	t.check(winners == [0], "match_over names player 1")
	t.check(screen.card == null and screen.moments.playing == &"match_won", "the match-won moment plays first")
	for i in 240 * 3:
		if screen.card != null:
			break
		await t.process_frame
	t.check(screen.card != null and screen.card.find_child("MainButton", true, false) != null, "a card shows the winner")
	var heading := screen.card.find_children("*", "Label", true, false)[0] as Label
	t.check_eq(heading.text, "player 1 wins", "card heading")
	var board := desk.room.get_node("Chalkboard") as Chalkboard
	t.check(board.match_scores == [3, 0] and board.match_line == "player 1 takes the match", "board shows 3 - 0 and the winner")
	m.vp.free()
	return true


func test_score_line() -> bool:
	var m := _make(3, 0)
	var desk: MatchDesk = m.desk
	await t.process_frame
	t.check_eq(desk.score_line(), "first to 3", "start of a 3-player match")
	desk.rules.round_wins = [2, 0, 1] as Array[int]
	t.check_eq(desk.score_line(), "player 1 needs one more", "one player at match point")
	desk.rules.round_wins = [2, 2, 1] as Array[int]
	t.check_eq(desk.score_line(), "player 1 and player 2 need one more", "two players at match point")
	m.vp.free()
	return true


func test_first_match_card_and_tip_shown_once() -> bool:
	_clear_first_time()
	var m := _make(2, 1, PORTRAIT, true)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	t.check(screen.card != null, "first match: a card says who goes first")
	var heading := screen.card.find_children("*", "Label", true, false)[0] as Label
	t.check_eq(heading.text, "player 2 goes first", "card names the opener")
	t.check(not desk.aim.enabled, "no aiming behind the card")
	(screen.card.find_child("MainButton", true, false) as Button).pressed.emit()
	await t.process_frame
	t.check(screen.card == null and desk.aim.enabled, "Got it closes the card and allows aiming")
	desk.aim.aim_started.emit(desk.pens[1])
	t.check(screen.tip != null, "first pull: the take-it-back tip appears")
	desk.aim.aim_cancelled.emit()
	await t.process_frame
	t.check(screen.tip == null, "taking a pull back closes the tip")
	m.vp.free()
	var again := _make(2, 1, PORTRAIT, true)
	await t.process_frame
	t.check(again.screen.card == null, "second match: no first-flick card")
	again.desk.aim.aim_started.emit(again.desk.pens[1])
	t.check(again.screen.tip == null, "second match: no tip")
	again.vp.free()
	_clear_first_time()
	return true


func test_menu_pauses() -> bool:
	var m := _make(2, 0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	screen.menu_button.pressed.emit()
	t.check(desk.paused and screen.card != null and not desk.aim.enabled, "menu: paused, card shown, no aiming")
	screen.pause_menu.back_button.pressed.emit()
	await t.process_frame
	t.check(not desk.paused and screen.card == null and desk.aim.enabled, "back to the desk carries on")
	t.check(not t.paused, "game no longer paused")
	m.vp.free()
	return true


func test_camera_button_walks_round() -> bool:
	var m := _make(2, 0)
	var screen: MatchDeskScreen = m.screen
	var desk: MatchDesk = m.desk
	await t.process_frame
	screen.camera_button.pressed.emit()
	await t.process_frame
	t.check(desk.camera.is_walking(), "camera button walks round the desk")
	t.check(not desk.aim.enabled, "no aiming while the camera moves")
	await desk.camera.walk_finished
	await t.process_frame
	t.check(absf(desk.camera.yaw_degrees - 180.0) < 0.01, "camera at the other end")
	t.check(desk.aim.enabled, "aiming allowed again after the walk")
	m.vp.free()
	return true


func test_more_players_use_wide_desk() -> bool:
	for n in [3, 4, 6]:
		var m := _make(n, 0)
		var screen: MatchDeskScreen = m.screen
		var desk: MatchDesk = m.desk
		await t.process_frame
		var wide: bool = n >= MatchDesk.WIDE_FROM
		t.check(desk.desk.wide == wide and desk.camera.wide == wide and desk.room.wide_desk == wide,
			"%d players: %s desk" % [n, "wide" if wide else "standard"])
		t.check_eq(screen.portraits.size(), n, "%d players: %d portraits" % [n, n])
		t.check_eq(screen.left_column.get_child_count(), (n + 1) / 2, "%d players: odd seats on the left" % n)
		var on_desk := true
		for pen in desk.pens:
			var p := pen.global_position
			if absf(p.x) > desk.desk.size.x * 0.5 or absf(p.z) > desk.desk.size.y * 0.5:
				on_desk = false
		t.check(on_desk, "%d players: every pen starts on the desk" % n)
		m.vp.free()
		await t.process_frame
	return true


func test_buttons_never_cover_the_desk() -> bool:
	var windows := [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(720, 1600),
		Vector2i(1536, 2048), Vector2i(2340, 1080), Vector2i(1920, 1080)]
	for n in [2, 6]:
		for w in windows:
			var m := _make(n, 0, w)
			var screen: MatchDeskScreen = m.screen
			var desk: MatchDesk = m.desk
			await t.process_frame
			await t.process_frame
			screen._show_tip()
			screen._layout()
			var rect := desk.camera.desk_screen_rect(desk.camera.desk_size())
			var view := Rect2(Vector2.ZERO, Vector2(m.vp.size))
			var clear := true
			var inside := true
			for c in screen.hud_controls():
				var r := c.get_global_rect()
				if r.intersects(rect):
					clear = false
					push_error("%s covers the desk at %s: %s vs %s" % [c.name, w, r, rect])
				if not view.encloses(r):
					inside = false
					push_error("%s off screen at %s: %s" % [c.name, w, r])
			t.check(clear, "%d players, %s: no button, portrait, chit or tip covers the desk" % [n, w])
			t.check(inside, "%d players, %s: all buttons on screen" % [n, w])
			t.check(screen.menu_button.size.y >= ScreenFit.min_touch_px(w) and screen.camera_button.size.y >= ScreenFit.min_touch_px(w), "%d players, %s: side buttons at least 48 dp" % [n, w])
			m.vp.free()
	return true
