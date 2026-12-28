extends RefCounted
## Tests for the result sheet after a match (Plan/Screens/Result Screen.md).

var t: SceneTree
var h: RefCounted

const WINDOWS: Array[Vector2i] = [Vector2i(1080, 2340), Vector2i(2340, 1080), Vector2i(1080, 1920),
	Vector2i(1920, 1080), Vector2i(1536, 2048), Vector2i(2048, 1536)]


func _helper() -> RefCounted:
	if h == null:
		h = load("res://tests/suites/test_match_desk.gd").new()
		h.set("t", t)
	return h


func _entry(number: int, winner: int, flicks: int, count := 2) -> Dictionary:
	var by: Array[int] = []
	by.resize(count)
	by.fill(0)
	return {number = number, winner = winner, replay = false, flicks = flicks, flicks_by = by,
		started_at = 0.0, ended_at = 0.0, shooter = winner, fell = []}


func _history(winners: Array, flicks: Array, count := 2) -> Array:
	var a := []
	for i in winners.size():
		a.append(_entry(i + 1, winners[i], flicks[i], count))
	return a


## A finished match on a real desk with the given round winners and flicks.
func _finished(count: int, winners: Array, flicks: Array, window := Vector2i(1080, 2340)) -> Dictionary:
	var m: Dictionary = _helper()._make(count, 0, window)
	await t.process_frame
	var desk: MatchDesk = m.desk
	var rules := desk.rules
	rules.history.clear()
	rules.round_wins.fill(0)
	for e in _history(winners, flicks, count):
		rules.history.append(e)
		rules.round_wins[e.winner] += 1
	rules.state = MatchRules.State.MATCH_WON
	m.screen._on_match_over(rules.match_winner())
	m.screen.moments.skip()
	await t.process_frame
	await t.process_frame
	return m


func test_badges() -> bool:
	var names := ["player 1", "player 2"]
	var b: Dictionary = ResultSheet.pick_badge(_history([0, 0, 1, 1, 1], [20, 13, 7, 10, 27]), names, 1, 2)
	t.check_eq(b.title, "CAME FROM BEHIND", "the recorded 3-2 match: came from behind")
	t.check_eq(b.line, "player 2 was losing this one and still won it.", "with the reference's line")
	b = ResultSheet.pick_badge(_history([0, 1, 0, 1, 0], [9, 9, 9, 9, 9]), names, 0, 2)
	t.check_eq(b.id, &"last_round", "3-2 without being behind: last-round win")
	b = ResultSheet.pick_badge(_history([0, 0, 0], [9, 9, 9]), names, 0, 2)
	t.check_eq(b.id, &"clean_sweep", "3-0: clean sweep")
	t.check_eq(b.line, "player 1 took every round. player 2 did not get one.", "clean sweep line")
	b = ResultSheet.pick_badge(_history([0, 1, 0, 0], [3, 4, 2, 5]), names, 0, 2)
	t.check_eq(b.id, &"quick_finish", "few flicks a round: quick finish")
	t.check_eq(b.line, "player 1 won it in 14 flicks.", "quick finish line counts the flicks")
	b = ResultSheet.pick_badge(_history([0, 1, 0, 0], [12, 9, 10, 15]), names, 0, 2)
	t.check_eq(b.id, &"steady_win", "none of those: a plain win")
	b = ResultSheet.pick_badge(_history([2, 2], [8, 8], 4), ["a", "b", "c", "d"], 2, 4)
	t.check_eq(b.id, &"clean_sweep", "4 players, 2-0-0-0: clean sweep")
	return true


func test_recorded_match_matches_reference() -> bool:
	var m: Dictionary = await _finished(2, [0, 0, 1, 1, 1], [20, 13, 7, 10, 27], Vector2i(2340, 1080))
	var screen: MatchDeskScreen = m.screen
	var sheet := screen.result
	t.check(sheet != null, "the sheet is up")
	t.check_eq((sheet.find_child("BadgeTitle", true, false) as Label).text, "CAME FROM BEHIND", "badge title")
	var rows := sheet.find_child("Table", true, false).get_children().filter(func(c: Node) -> bool: return c is PanelContainer)
	t.check_eq(rows.size(), 2, "a row per player")
	t.check_eq(rows[0].name, &"Row2", "the winner's row first")
	t.check_eq((rows[0].find_child("Score", true, false) as Label).text, "3", "winner 3")
	t.check_eq((rows[1].find_child("Score", true, false) as Label).text, "2", "loser 2")
	var rounds := sheet.find_child("Rounds", true, false)
	var flicks: Array[String] = []
	var colors: Array[Color] = []
	for col in rounds.get_children():
		flicks.append((col.get_child(1) as Label).text)
		colors.append(col.get_child(0).color)
	t.check(flicks == (["20", "13", "7", "10", "27"] as Array[String]), "flicks under each round: 20 13 7 10 27")
	var c := screen.setup.colors
	t.check(colors == ([c[0], c[0], c[1], c[1], c[1]] as Array[Color]), "each round in its winner's colour")
	t.check(screen.get_viewport().gui_get_focus_owner() == sheet.rematch_button, "Rematch has focus: one tap or key starts it")
	t.check(sheet.rematch_pressed.is_connected(screen._rematch), "Rematch starts the match straight away")
	var next := screen.rematch_setup()
	t.check(next.names == screen.setup.names and next.pen_ids == screen.setup.pen_ids, "rematch keeps players and pens")
	t.check(next.opener != screen.desk.rules.first_opener, "rematch changes who starts")
	m.vp.free()
	return true


func test_links_wait_for_their_pages() -> bool:
	var m: Dictionary = await _finished(2, [0, 0, 0], [5, 5, 5])
	var sheet: ResultSheet = m.screen.result
	var expected := ResultSheet.LINKS.filter(func(l: Array) -> bool: return App.has_screen(l[1])).size()
	t.check_eq(sheet.links.size(), expected, "a link shows only once its screen is built")
	t.check_eq(sheet.review_button.visible, App.has_screen(ResultSheet.REVIEW_SCREEN), "Match Review shows once its screen is built")
	m.vp.free()
	return true


func test_layout_three_to_six_players() -> bool:
	for n in [2, 3, 6]:
		for w in WINDOWS:
			var winners := []
			for i in GameRules.rounds_to_win(n):
				winners.append(n - 1)
			winners.push_front(0)
			var m: Dictionary = await _finished(n, winners, winners.map(func(_x: int) -> int: return 11), w)
			var screen: MatchDeskScreen = m.screen
			var sheet := screen.result
			var view := Rect2(Vector2.ZERO, screen.size)
			var inside := view.grow(1).encloses(sheet.get_global_rect())
			t.check(inside, "%d players at %s: the sheet fits the screen (%s in %s)" % [n, w, sheet.get_global_rect(), view.size])
			var rows := sheet.find_child("Table", true, false).get_children().filter(func(c: Node) -> bool: return c is PanelContainer)
			t.check_eq(rows.size(), n, "%d players at %s: a row each" % [n, w])
			var title := screen.moments.banner
			var tr := title.get_global_rect()
			var bottom := tr.get_center().y + tr.size.y * title.offset_transform_scale.y * 0.5
			t.check(bottom <= sheet.get_global_rect().position.y + 4 and title.offset_transform_scale.y > 0.3, "%d players at %s: the winner's name stays above the sheet (bottom %.0f, sheet %.0f, scale %.2f)" % [n, w, bottom, sheet.get_global_rect().position.y, title.offset_transform_scale.y])
			m.vp.free()
	return true


## Phone Performance: the settled result sheet is a still screen (30 fps on phones).
func test_result_sheet_goes_still() -> bool:
	var m: Dictionary = await _finished(2, [0, 0, 0], [3, 3, 3])
	t.check(not m.screen.is_still(), "not still while the sheet slides up")
	await t.create_timer(1.7).timeout
	t.check(m.screen.is_still(), "still once the sheet has settled")
	m.vp.free()
	return true
