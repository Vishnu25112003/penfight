extends RefCounted
## Tests for the big moments of a match (Plan/Screens/Match Moments.md).

var t: SceneTree
var h: RefCounted


func _helper() -> RefCounted:
	if h == null:
		h = load("res://tests/suites/test_match_desk.gd").new()
		h.set("t", t)
	return h


## Player 1 wins a round: player 2 misses on their turn, then player 1 knocks them off.
func _win_round_for_p1(desk: MatchDesk) -> void:
	if desk.rules.current_player == 1:
		_helper()._soft_flick(desk)
		await _helper()._settle(desk)
	_helper()._soft_flick(desk)
	_helper()._drop(desk.pens[1])
	await _helper()._settle(desk)


func _next_round(desk: MatchDesk) -> void:
	desk.skip_wait()
	await t.process_frame
	await t.process_frame


func _frames(seconds: float) -> void:
	for i in int(seconds * 240.0):
		await t.process_frame


func _banner_text(moments: MatchMoments) -> Array[String]:
	var a: Array[String] = []
	if moments.banner:
		for l in moments.banner.find_children("*", "Label", true, false):
			a.append((l as Label).text)
	return a


func test_every_moment_is_short() -> bool:
	for d in [MatchMoments.ROUND_TIME, MatchMoments.MATCH_POINT_TIME, MatchMoments.MATCH_WON_TIME, MatchMoments.SLOW_TIME]:
		t.check(d <= 2.0, "no moment holds up play for more than 2 seconds (%.1f)" % d)
	t.check(MatchDesk.NEXT_ROUND_DELAY <= 2.0, "the wait between rounds is 2 seconds at most")
	return true


func test_knockout_slows_time_briefly() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	_helper()._soft_flick(desk)
	_helper()._drop(desk.pens[1])
	var slowed := false
	for i in 240:
		await t.process_frame
		if screen.moments.slowed:
			slowed = true
			t.check(is_equal_approx(Engine.time_scale, MatchMoments.SLOW), "time runs slow as the pen goes off")
			break
	t.check(slowed, "a knockout slows time")
	t.check(screen.portraits[1].out, "the fallen player's portrait is stamped OUT")
	await _frames(MatchMoments.SLOW_TIME + 0.1)
	t.check(not screen.moments.slowed and is_equal_approx(Engine.time_scale, 1.0), "time is back to normal within half a second")
	m.vp.free()
	t.check(is_equal_approx(Engine.time_scale, 1.0), "leaving never leaves time slowed")
	return true


func test_round_won_banner_and_board() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	await _win_round_for_p1(desk)
	t.check_eq(screen.moments.playing, &"round", "the round's score comes up")
	await _frames(0.5)
	var text := _banner_text(screen.moments)
	t.check("1" in text and "0" in text and "PLAYER 1 TAKES IT" in text, "1 - 0 and PLAYER 1 TAKES IT %s" % [text])
	var score1 := screen.moments.banner.find_child("Score1", true, false) as Label
	t.check_eq(score1.get_theme_color("font_color"), screen.setup.colors[0], "each number in its player's colour")
	var board := desk.room.get_node("Chalkboard") as Chalkboard
	t.check(board.match_crossed == [1], "the loser's score is struck through on the board")
	t.check(screen.portraits[1].out, "the loser is stamped OUT")
	await _frames(MatchMoments.ROUND_TIME)
	t.check_eq(screen.moments.playing, &"", "the score goes by itself within 2 seconds")
	await _next_round(desk)
	t.check(board.match_crossed.is_empty() and not screen.portraits[1].out, "next round: no cross, no OUT")
	m.vp.free()
	return true


func test_tap_skips() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	await _win_round_for_p1(desk)
	t.check_eq(screen.moments.playing, &"round", "round moment on")
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	screen._unhandled_input(tap)
	await t.process_frame
	t.check_eq(screen.moments.playing, &"", "a tap skips the moment")
	m.vp.free()
	return true


func test_match_point() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	for r in 2:
		await _win_round_for_p1(desk)
		await _next_round(desk)
	t.check_eq(screen.moments.playing, &"match_point", "2 - 0: MATCH POINT as the round starts")
	var text := _banner_text(screen.moments)
	t.check("MATCH POINT" in text and "PLAYER 1" in text, "MATCH POINT and the name %s" % [text])
	t.check(desk.can_aim(), "match point does not stop the flick")
	t.check(absf(screen.moments.banner.offset_transform_rotation) > 0.01, "the banner is tilted")
	await _frames(MatchMoments.MATCH_POINT_TIME + 0.1)
	t.check_eq(screen.moments.playing, &"", "and it leaves by itself")
	m.vp.free()
	return true


func test_match_won() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	for r in 3:
		await _win_round_for_p1(desk)
		if r < 2:
			await _next_round(desk)
	t.check_eq(screen.moments.playing, &"match_won", "match won moment")
	t.check("PLAYER 1" in _banner_text(screen.moments) and "WON 3-0" in _banner_text(screen.moments), "PLAYER 1 / WON 3-0")
	var title := screen.moments.banner.find_child("Title", true, false) as Label
	t.check_eq(title.get_theme_color("font_color"), screen.setup.colors[0], "the winner's name in their colour")
	t.check(screen.moments.find_child("PaperPlanes", false, false) != null, "paper planes fly")
	t.check(not screen.left_column.visible and not screen.right_column.visible and not screen.chit.visible, "the desk clears: no portraits, buttons or chit")
	var board := desk.room.get_node("Chalkboard") as Chalkboard
	t.check(board.match_circled == 0 and board.match_line == "player 1 takes the match", "the winner's score is circled: player 1 takes the match")
	var start_y := desk.pens[0].global_position.y
	await _frames(1.0)
	var pen := desk.pens[0]
	var to_cam := desk.camera.global_position.distance_to(pen.global_position)
	t.check(pen.global_position.y > start_y + 1.0 and to_cam < 9.0, "the winner's pen rises up to the camera")
	t.check(screen.result == null, "no result sheet yet")
	await _frames(MatchMoments.MATCH_WON_TIME)
	t.check(screen.result != null, "the result sheet follows within 2 seconds")
	t.check("PLAYER 1" in _banner_text(screen.moments), "the winner's name stays up over the sheet")
	m.vp.free()
	return true


func test_reduce_motion() -> bool:
	Motion.reduce_motion = true
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	_helper()._soft_flick(desk)
	_helper()._drop(desk.pens[1])
	var slowed := false
	while desk.rules.state == MatchRules.State.PENS_MOVING:
		await t.process_frame
		slowed = slowed or screen.moments.slowed or Engine.time_scale < 1.0
	t.check(not slowed, "reduce motion: no slow motion")
	await t.process_frame
	t.check(screen.moments.banner != null and absf(screen.moments.banner.offset_transform_rotation) < 0.001, "reduce motion: no tilt")
	t.check(is_equal_approx(screen.moments.banner.offset_transform_scale.x, 1.0), "reduce motion: no slam (no growing or shrinking)")
	for r in 2:
		await _next_round(desk)
		await _win_round_for_p1(desk)
	t.check_eq(screen.moments.playing, &"match_won", "match won")
	t.check(screen.moments.find_child("PaperPlanes", false, false) == null, "reduce motion: no flying paper")
	m.vp.free()
	Motion.reduce_motion = false
	return true
