extends RefCounted
## Tests for Match Review (Plan/Screens/Match Review.md).

var t: SceneTree
var r: RefCounted


func _results() -> RefCounted:
	if r == null:
		r = load("res://tests/suites/test_result_screen.gd").new()
		r.set("t", t)
	return r


## A finished match with real per-player counts and times.
func _finished(count: int, winners: Array, flicks: Array, window := Vector2i(1080, 2340)) -> Dictionary:
	var m: Dictionary = await _results()._finished(count, winners, flicks, window)
	var rules: MatchRules = m.desk.rules
	rules.flicks.fill(0)
	rules.knocked_off.fill(0)
	rules.went_off.fill(0)
	var clock := 0.0
	for e: Dictionary in rules.history:
		var by: Array[int] = []
		by.resize(count)
		by.fill(0)
		for i in int(e.flicks):
			by[i % count] += 1
		e.flicks_by = by
		for p in count:
			rules.flicks[p] += by[p]
		e.started_at = clock
		clock += 20.0 + 7.0 * int(e.flicks)
		e.ended_at = clock
		var loser := (int(e.winner) + 1) % count
		e.shooter = e.winner
		e.fell = [loser]
		rules.knocked_off[int(e.winner)] += 1
	return m


func test_review_opens_from_the_result() -> bool:
	var m: Dictionary = await _finished(2, [0, 0, 1, 1, 1], [20, 13, 7, 10, 27])
	var screen: MatchDeskScreen = m.screen
	t.check(App.has_screen(ResultSheet.REVIEW_SCREEN), "match_review.tscn exists")
	t.check(screen.result.review_button.visible, "the result sheet shows the Match Review button")
	screen.result.review_button.pressed.emit()
	await t.process_frame
	await t.process_frame
	var review := screen.review
	t.check(review != null and review.is_visible_in_tree(), "Match Review opens")
	t.check(not screen.result.visible, "in place of the result sheet")
	t.check(review.get_parent() == screen and screen.is_inside_tree(), "over the same desk (the chalkboard stays behind)")
	t.check_eq(review.heading_line.text, "5 rounds · 77 flicks", "heading: rounds and flicks")
	t.check_eq(review.round_rows.size(), 5, "a row per round")
	t.check(screen.get_viewport().gui_get_focus_owner() == review.back_button, "Back has focus")
	var r1 := review.round_rows[0] as MatchReview.RoundRow
	var texts := r1.line.get_children().map(func(l: Label) -> String: return l.text)
	t.check_eq(texts, ["1", "player 1", "20 flicks", "2:40", "player 1 knocked player 2 off"], "round 1: number, winner, flicks, time, what happened")
	t.check(review.rematch_pressed.is_connected(screen._rematch), "Rematch from the review starts the next match")
	screen.back()
	await t.process_frame
	t.check(screen.review == null and screen.result.visible, "back returns to the result sheet")
	t.check(screen.get_viewport().gui_get_focus_owner() == screen.result.review_button, "focus returns to Match Review")
	screen.open_review()
	await t.process_frame
	screen.review.back_button.pressed.emit()
	await t.process_frame
	t.check(screen.review == null and screen.result.visible, "the Back button too")
	m.vp.free()
	return true


func test_totals_equal_the_rounds() -> bool:
	for count in [2, 3, 6]:
		var winners := []
		var flicks := []
		for i in 3:
			winners.append(i % count)
		for i in 7:
			winners.append(0)
			flicks.append(3 + i * 5)
		flicks.append_array([4, 9, 11])
		winners = winners.slice(0, flicks.size())
		var m: Dictionary = await _finished(count, winners, flicks)
		var screen: MatchDeskScreen = m.screen
		screen.open_review()
		await t.process_frame
		var review := screen.review
		var rules: MatchRules = screen.desk.rules
		var sum_rounds := 0
		for e in rules.history:
			sum_rounds += int(e.flicks)
		var sum_players := 0
		for p in count:
			var per := 0
			for e in rules.history:
				per += int(e.flicks_by[p])
			t.check_eq(int(review.totals[p].flicks.text), per, "%d players: player %d's flicks = their flicks in every round" % [count, p + 1])
			sum_players += int(review.totals[p].flicks.text)
		t.check_eq(sum_players, sum_rounds, "%d players: the players' flicks add up to the rounds' flicks" % count)
		t.check(review.heading_line.text.ends_with("· %d flicks" % sum_rounds), "%d players: heading total = sum of rounds" % count)
		m.vp.free()
	return true


func test_long_text_cut_and_shown_on_tap() -> bool:
	var m: Dictionary = await _finished(3, [0, 0, 2, 2, 0], [4, 4, 4, 4, 4], Vector2i(1080, 2340))
	var screen: MatchDeskScreen = m.screen
	screen.setup.names[1] = "Someone With A Very Long Name Indeed"
	var e: Dictionary = screen.desk.rules.history[1]
	e.shooter = 0
	e.fell = [0, 1]
	e.winner = 2
	screen.open_review()
	await t.process_frame
	await t.process_frame
	var row := screen.review.round_rows[1] as MatchReview.RoundRow
	t.check(row.is_cut(), "a long line is cut with …: %s" % row.what.text)
	var h0 := row.size.y
	row.pressed.emit()
	await t.process_frame
	await t.process_frame
	t.check(not row.is_cut() and row.size.y > h0 + 10.0, "a tap shows the whole line (%d -> %d)" % [h0, row.size.y])
	row.pressed.emit()
	await t.process_frame
	await t.process_frame
	t.check(row.is_cut(), "another tap cuts it again")
	m.vp.free()
	return true


func test_readable_on_every_screen() -> bool:
	for window: Vector2i in [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(2340, 1080), Vector2i(1920, 1080), Vector2i(1536, 2048)]:
		for count in [2, 6]:
			var winners := []
			var flicks := []
			for i in 9:
				winners.append(i % count)
				flicks.append(12 + i)
			var m: Dictionary = await _finished(count, winners, flicks, window)
			var screen: MatchDeskScreen = m.screen
			screen.open_review()
			await t.process_frame
			await t.process_frame
			var review := screen.review
			var rr := Rect2(review.global_position, review.size)
			var view := Rect2(Vector2.ZERO, Vector2(window))
			t.check(view.grow(1.0).encloses(rr), "%s, %d players: the sheet fits %s" % [window, count, rr])
			var bad := []
			for l in review.find_children("*", "Label", true, false):
				var lab := l as Label
				if not lab.is_visible_in_tree():
					continue
				var lr := Rect2(lab.global_position, lab.size)
				if not rr.grow(1.0).encloses(lr):
					bad.append(lab.text)
				if lab.get_theme_font_size("font_size") < Palette.TEXT_TINY:
					bad.append("%s too small" % lab.text)
			t.check(bad.is_empty(), "%s, %d players: all text inside and readable %s" % [window, count, bad])
			m.vp.free()
	return true


func test_numbers() -> bool:
	t.check_eq(MatchReview.clock(0.0), "0:00", "0 s")
	t.check_eq(MatchReview.clock(394.4), "6:34", "6:34")
	t.check_eq(MatchReview.clock(62.0), "1:02", "1:02")
	var rules := MatchRules.new()
	rules.setup(2, 0)
	t.check_eq(MatchReview.heading_text(rules), "0 rounds · 0 flicks", "empty match")
	return true


func test_names_show_in_the_table() -> bool:
	for window: Vector2i in [Vector2i(1080, 2340), Vector2i(2340, 1080)]:
		var m: Dictionary = await _finished(2, [0, 1, 1, 1], [5, 6, 7, 8], window)
		var screen: MatchDeskScreen = m.screen
		screen.open_review()
		await t.process_frame
		await t.process_frame
		var grid := screen.review.find_child("Players", true, false)
		var names := grid.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.text.begins_with("player"))
		t.check_eq(names.size(), 2, "%s: a name per player" % window)
		for l: Label in names:
			var font := l.get_theme_font("font")
			var need := font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
			t.check(l.size.x >= need, "%s: '%s' shows in full (%d of %d px)" % [window, l.text, l.size.x, need])
		m.vp.free()
	return true
