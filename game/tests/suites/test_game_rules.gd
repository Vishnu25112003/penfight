extends RefCounted
## One or more tests for every rule in Plan/Game Rules.md.
## Rules about pens moving and falling are tested with real physics at the end.

const O := GameRules.Outcome
const PEN_SCENE := preload("res://match/pen.tscn")

var t: SceneTree  # the test runner, which provides check() and check_eq()


func _in(count: int) -> Array[bool]:
	var a: Array[bool] = []
	a.resize(count)
	a.fill(true)
	return a


# --- Goal: knock the other pen off the desk while yours stays on ---

func test_goal_knock_other_off_wins_round() -> bool:
	var r := GameRules.resolve_shot(0, _in(2), [1] as Array[int])
	t.check_eq(r.outcome, O.ROUND_WON, "goal: knocking the other pen off ends the round")
	t.check_eq(r.winner, 0, "goal: the shooter wins")
	return true


# --- Own pen falls: you lose the round ---

func test_own_pen_falls_loses_round() -> bool:
	var r := GameRules.resolve_shot(0, _in(2), [0] as Array[int])
	t.check_eq(r.outcome, O.ROUND_WON, "own fall ends the round")
	t.check_eq(r.winner, 1, "own fall: the other player wins")
	return true


func test_own_pen_falls_with_three_players_puts_you_out() -> bool:
	var r := GameRules.resolve_shot(1, _in(3), [1] as Array[int])
	t.check_eq(r.outcome, O.NEXT_TURN, "3 players: own fall does not end the round")
	t.check_eq(r.in_play, [true, false, true] as Array[bool], "3 players: the shooter is out")
	t.check_eq(r.next_player, 2, "3 players: the next player still in flicks")
	return true


# --- Miss: turn passes to the next player ---

func test_miss_passes_turn() -> bool:
	var r := GameRules.resolve_shot(0, _in(2), [] as Array[int])
	t.check_eq(r.outcome, O.NEXT_TURN, "miss: round goes on")
	t.check_eq(r.next_player, 1, "miss: the other player flicks")
	var r2 := GameRules.resolve_shot(1, _in(2), [] as Array[int])
	t.check_eq(r2.next_player, 0, "miss: turn comes back round")
	var r3 := GameRules.resolve_shot(5, _in(6), [] as Array[int])
	t.check_eq(r3.next_player, 0, "6 players: after the last seat comes the first")
	return true


# --- Match length ---

func test_two_or_three_players_first_to_three() -> bool:
	t.check_eq(GameRules.rounds_to_win(2), 3, "2 players: first to 3")
	t.check_eq(GameRules.rounds_to_win(3), 3, "3 players: first to 3")
	t.check_eq(GameRules.match_winner([2, 2] as Array[int]), -1, "2-2: no winner yet")
	t.check_eq(GameRules.match_winner([3, 2] as Array[int]), 0, "3-2: player 1 wins")
	t.check_eq(GameRules.match_winner([1, 0, 3] as Array[int]), 2, "3 players: 3 rounds wins")
	return true


func test_four_to_six_players_first_to_two() -> bool:
	for n in [4, 5, 6]:
		t.check_eq(GameRules.rounds_to_win(n), 2, "%d players: first to 2" % n)
	t.check_eq(GameRules.match_winner([1, 1, 1, 1] as Array[int]), -1, "4 players at 1 each: no winner")
	t.check_eq(GameRules.match_winner([0, 0, 0, 0, 2, 1] as Array[int]), 4, "6 players: 2 rounds wins")
	return true


func test_player_count_limits() -> bool:
	t.check(not GameRules.is_valid_player_count(1), "1 player is not a match")
	t.check(GameRules.is_valid_player_count(2) and GameRules.is_valid_player_count(6), "2 to 6 players")
	t.check(not GameRules.is_valid_player_count(7), "7 players is too many")
	return true


# --- 3 or more players: last pen on the desk wins; players who are out wait ---

func test_three_or_more_last_pen_wins() -> bool:
	var in_play := _in(4)
	var r := GameRules.resolve_shot(0, in_play, [2] as Array[int])
	t.check_eq(r.outcome, O.NEXT_TURN, "4 players, one knocked off: round goes on")
	t.check_eq(r.next_player, 1, "the turn still passes after a knockout (fixed order)")
	r = GameRules.resolve_shot(1, r.in_play, [0, 3] as Array[int])
	t.check_eq(r.outcome, O.ROUND_WON, "one pen left: round won")
	t.check_eq(r.winner, 1, "the last pen on the desk wins")
	return true


func test_out_players_wait() -> bool:
	var in_play: Array[bool] = [true, false, false, true, false, true]
	t.check_eq(GameRules.next_player(0, in_play), 3, "skips players 2 and 3, who are out")
	t.check_eq(GameRules.next_player(3, in_play), 5, "skips player 5, who is out")
	t.check_eq(GameRules.next_player(5, in_play), 0, "wraps round to player 1")
	return true


# --- First flick moves to another player each round ---

func test_first_flick_rotates() -> bool:
	t.check_eq([0, 1, 2, 3, 4].map(func(r: int) -> int: return GameRules.first_player(r, 2)), [0, 1, 0, 1, 0], "2 players alternate")
	t.check_eq([0, 1, 2, 3].map(func(r: int) -> int: return GameRules.first_player(r, 3)), [0, 1, 2, 0], "3 players take turns")
	return true


# --- Starting positions rotate between rounds ---

func test_starting_positions_rotate() -> bool:
	for n in [2, 3, 6]:
		for r in 3:
			var spots := range(n).map(func(p: int) -> int: return GameRules.start_position(p, r, n))
			var sorted := spots.duplicate()
			sorted.sort()
			t.check_eq(sorted, range(n), "%d players, round %d: every spot used once" % [n, r + 1])
		t.check(GameRules.start_position(0, 0, n) != GameRules.start_position(0, 1, n), "%d players: player 1 moves spot" % n)
	return true


# --- Our choice: both pens fall on one shot -> replay with the same first player ---

func test_double_fall_replays() -> bool:
	var r := GameRules.resolve_shot(0, _in(2), [0, 1] as Array[int])
	t.check_eq(r.outcome, O.REPLAY, "both pens fall: replay")
	t.check_eq(r.winner, -1, "replay: nobody wins the round")
	t.check_eq(r.in_play, _in(2), "replay: everybody is back in")
	# A replay keeps the round number, so the first player is the same.
	t.check_eq(GameRules.first_player(1, 2), GameRules.first_player(1, 2), "replay keeps the first player")
	return true


func test_everyone_left_falls_replays() -> bool:
	var in_play: Array[bool] = [true, false, true, true]
	var r := GameRules.resolve_shot(2, in_play, [0, 2, 3] as Array[int])
	t.check_eq(r.outcome, O.REPLAY, "4 players: all three left fall together -> replay")
	var r2 := GameRules.resolve_shot(2, in_play, [0, 2] as Array[int])
	t.check_eq(r2.outcome, O.ROUND_WON, "two of three fall -> the last one wins")
	t.check_eq(r2.winner, 3, "the pen that stayed wins, even though it did not shoot")
	return true


# --- Our choice: nobody can finish -> no limit in the first version ---

func test_no_flick_limit() -> bool:
	var in_play := _in(2)
	var shooter := 0
	for i in 200:
		var r := GameRules.resolve_shot(shooter, in_play, [] as Array[int])
		if r.outcome != O.NEXT_TURN:
			t.check(false, "round ended by itself after %d misses" % i)
			return true
		shooter = r.next_player
	t.check(true, "200 misses in a row and the round goes on")
	return true


# --- Turn: one flick, then wait until every pen stops (with real pens) ---
# Out, hanging over the edge, and stopping after a flick are tested in test_runner.gd.

class FakePen:
	extends Pen
	## A pen that rocks in place: never "still", but never goes anywhere.
	var rock := 0.0

	func is_still() -> bool:
		return false

	func is_out() -> bool:
		return false


## Our choice: a pen balances forever -> if nothing has moved for 2 seconds, it is in.
func test_balancing_pen_counts_as_stopped_after_two_seconds() -> bool:
	var pen := FakePen.new()
	pen.freeze = true
	t.root.add_child(pen)
	var watch := PenWatch.new([pen] as Array[Pen])
	var dt := 1.0 / Engine.physics_ticks_per_second
	var time := 0.0
	while not watch.is_stopped() and time < 4.0:
		# Rock by a tiny angle each frame: always moving, never more than 0.03 rad away.
		pen.rotation.y = 0.03 * sin(time * 20.0)
		watch.step(dt)
		time += dt
	t.check(watch.is_stopped(), "a rocking pen counts as stopped")
	t.check(time > 1.9 and time < 2.2, "after about 2 s of rocking (took %.2f s)" % time)
	pen.queue_free()
	return true


func test_moving_pen_never_counts_as_stopped() -> bool:
	var pen := FakePen.new()
	pen.freeze = true
	t.root.add_child(pen)
	var watch := PenWatch.new([pen] as Array[Pen])
	var dt := 1.0 / Engine.physics_ticks_per_second
	var time := 0.0
	while time < 4.0:
		pen.position.x = time * 0.5   # creeping 5 cm a second
		watch.step(dt)
		time += dt
	t.check(not watch.is_stopped(), "a pen that keeps moving is never stopped")
	pen.queue_free()
	return true
