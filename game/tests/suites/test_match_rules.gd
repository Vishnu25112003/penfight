extends RefCounted
## Tests for MatchRules (Plan/Systems/Turn and Round Flow.md).

const S := MatchRules.State

var t: SceneTree  # the test runner, which provides check() and check_eq()


## Saves and restores through JSON text, as the Save page will.
func _round_trip(m: MatchRules) -> MatchRules:
	var text := JSON.stringify(m.to_dict())
	return MatchRules.from_dict(JSON.parse_string(text))


func _miss(m: MatchRules, at: float) -> void:
	m.flick()
	m.pens_stopped([] as Array[int], at)


func test_two_player_match_flow() -> bool:
	var m := MatchRules.new()
	var states: Array[int] = []
	var turns: Array[int] = []
	m.state_changed.connect(func(s: int) -> void: states.append(s))
	m.turn_changed.connect(func(p: int) -> void: turns.append(p))
	m.setup(2)
	t.check_eq(m.state, S.ROUND_START, "setup leads to round start")
	m.start_round(0.0)
	t.check_eq(m.state, S.AIM, "round start leads to aim")
	t.check_eq(m.current_player, 0, "player 1 opens round 1 by default")
	t.check(m.flick(), "flick allowed while aiming")
	t.check_eq(m.state, S.PENS_MOVING, "flick leads to pens moving")
	t.check(not m.flick(), "no second flick while pens move")
	m.pens_stopped([] as Array[int], 2.0)
	t.check_eq(m.state, S.AIM, "nobody fell: next player's aim")
	t.check_eq(m.current_player, 1, "player 2's turn")
	m.flick()
	m.pens_stopped([0] as Array[int], 4.0)
	t.check_eq(m.state, S.ROUND_WON, "one pen left: round won")
	t.check_eq(m.round_wins, [0, 1] as Array[int], "player 2 has a round")
	t.check_eq(m.knocked_off, [0, 1] as Array[int], "player 2 knocked one pen off")
	m.next_round()
	m.start_round(5.0)
	t.check_eq(m.current_player, 1, "player 2 opens round 2")
	t.check_eq(turns, [0, 1, 1] as Array[int], "turn signals in order")
	t.check(states.has(S.ROUND_WON), "state signals include round won")
	return true


func test_first_player_changes_each_round_and_opener_setting() -> bool:
	var m := MatchRules.new()
	m.setup(3, 1)
	var openers: Array[int] = []
	for r in 3:
		m.start_round(0.0)
		openers.append(m.current_player)
		# The opener knocks both others off.
		var others: Array[int] = []
		for p in 3:
			if p != m.current_player:
				others.append(p)
		m.flick()
		m.pens_stopped(others, 1.0)
		if m.state == S.ROUND_WON:
			m.next_round()
	t.check_eq(openers, [1, 2, 0] as Array[int], "opener setting, then the first flick moves each round")
	return true


func test_three_players_own_fall_and_turn_skips_out() -> bool:
	var m := MatchRules.new()
	m.setup(3)
	m.start_round(0.0)
	m.flick()                                       # player 1 knocks player 2 off
	m.pens_stopped([1] as Array[int], 1.0)
	t.check_eq(m.current_player, 2, "player 3 next; player 2 is out and waits")
	m.flick()                                       # player 3 goes off by itself
	m.pens_stopped([2] as Array[int], 2.0)
	t.check_eq(m.state, S.ROUND_WON, "only player 1 left")
	var e: Dictionary = m.history[-1]
	t.check_eq(e.winner, 0, "player 1 wins without shooting last")
	t.check_eq(m.went_off, [0, 0, 1] as Array[int], "player 3 went off")
	t.check_eq(m.knocked_off, [1, 0, 0] as Array[int], "player 1 knocked one off")
	t.check_eq(MatchRules.describe(e), "player 3 went off, so player 1 won", "reason text")
	return true


func test_six_players_first_to_two() -> bool:
	var m := MatchRules.new()
	m.setup(6)
	var winners: Array[int] = []
	m.match_won.connect(func(p: int) -> void: winners.append(p))
	for r in 2:
		m.start_round(0.0)
		# Everyone misses once, then player 4 knocks all four others off on its turn.
		while m.current_player != 3:
			_miss(m, 1.0)
		m.flick()
		m.pens_stopped([0, 1, 2, 4, 5] as Array[int], 2.0)
		if m.state == S.ROUND_WON:
			m.next_round()
	t.check_eq(m.state, S.MATCH_WON, "6 players: 2 rounds win the match")
	t.check_eq(winners, [3] as Array[int], "match_won signal for player 4")
	t.check_eq(m.match_winner(), 3, "match winner is player 4")
	t.check(not m.flick(), "no flicks after the match")
	return true


func test_double_fall_replays_same_round() -> bool:
	var m := MatchRules.new()
	m.setup(2, 1)
	var replays: Array[Dictionary] = []
	m.round_replayed.connect(func(e: Dictionary) -> void: replays.append(e))
	m.start_round(0.0)
	_miss(m, 1.0)
	m.flick()                                      # player 1 sends both pens off
	m.pens_stopped([0, 1] as Array[int], 3.0)
	t.check_eq(m.state, S.ROUND_START, "double fall: back to round start")
	t.check_eq(m.round_number, 0, "still round 1")
	t.check_eq(m.round_wins, [0, 0] as Array[int], "nobody scores")
	t.check_eq(replays.size(), 1, "replay signal")
	t.check(m.history[-1].replay, "replay kept in the history")
	t.check_eq(m.went_off, [1, 0] as Array[int], "the shooter's own pen went off")
	m.start_round(4.0)
	t.check_eq(m.current_player, 1, "replay keeps the same first player")
	t.check_eq(m.in_play, [true, true] as Array[bool], "both pens back in")
	t.check_eq(m.decided_rounds().size(), 0, "a replay is not a decided round")
	return true


func test_save_refused_while_pens_move() -> bool:
	var m := MatchRules.new()
	m.setup(2)
	m.start_round(0.0)
	t.check(m.can_save(), "can save while aiming")
	m.flick()
	t.check(not m.can_save(), "cannot save while pens move")
	return true


func test_restore_rejects_bad_data() -> bool:
	t.check(MatchRules.from_dict({}) == null, "empty data is rejected")
	t.check(MatchRules.from_dict({version = 99, player_count = 2}) == null, "unknown version is rejected")
	t.check(MatchRules.from_dict({version = 1, player_count = 9}) == null, "9 players is rejected")
	return true


## The match played on the reference site on 25 December (Result and Match Review
## reference images): player 2 won 3-2.
## Rounds: winner, flicks, time. Worked out from the flick totals, player 2 opened round 1.
const RECORDED := [
	[0, 20, 394.0],   # 6:34, player 1 knocked player 2 off
	[0, 13, 62.0],    # 1:02
	[1, 7, 21.0],     # 0:21, player 2 knocked player 1 off
	[1, 10, 31.0],    # 0:31
	[1, 27, 75.0],    # 1:15
]


func test_recorded_match_replays_with_save_at_every_turn() -> bool:
	var m := MatchRules.new()
	m.setup(2, 1)
	var clock := 0.0
	var saves := 0
	for r in RECORDED:
		var winner: int = r[0]
		var n: int = r[1]
		var duration: float = r[2]
		m.start_round(clock)
		for i in n:
			# Save and restore at the start of every turn.
			m = _round_trip(m)
			saves += 1
			m.flick()
			var at := clock + duration * float(i + 1) / n
			if i < n - 1:
				m.pens_stopped([] as Array[int], at)
			else:
				t.check_eq(m.current_player, winner, "round %d: the winner takes the last flick" % (m.round_number + 1))
				m.pens_stopped([1 - winner] as Array[int], at)
		clock += duration + 10.0
		if m.state == S.ROUND_WON:
			m = _round_trip(m)
			m.next_round()
	var rounds := m.decided_rounds()
	t.check_eq(saves, 77, "saved and restored before each of the 77 flicks")
	t.check_eq(m.state, S.MATCH_WON, "match over")
	t.check_eq(m.match_winner(), 1, "player 2 takes the match")
	t.check_eq(m.round_wins, [2, 3] as Array[int], "won 3-2")
	t.check_eq(rounds.map(func(e: Dictionary) -> int: return e.winner), [0, 0, 1, 1, 1], "round winners")
	t.check_eq(rounds.map(func(e: Dictionary) -> int: return e.flicks), [20, 13, 7, 10, 27], "flicks per round")
	t.check_eq(rounds.map(func(e: Dictionary) -> int: return roundi(e.ended_at - e.started_at)), [394, 62, 21, 31, 75], "time per round")
	t.check_eq(m.total_flicks(), 77, "5 rounds, 77 flicks")
	t.check_eq(m.flicks, [38, 39] as Array[int], "flicks: player 1 38, player 2 39")
	t.check_eq(m.knocked_off, [2, 3] as Array[int], "knocked off: 2 and 3")
	t.check_eq(m.went_off, [0, 0] as Array[int], "went off: 0 and 0")
	t.check_eq(MatchRules.describe(rounds[0]), "player 1 knocked player 2 off", "round 1 reason")
	t.check_eq(MatchRules.describe(rounds[4]), "player 2 knocked player 1 off", "round 5 reason")
	t.check_eq(rounds.map(func(e: Dictionary) -> int: return e.flicks_by[0] + e.flicks_by[1]), [20, 13, 7, 10, 27], "per-player flicks add up")
	return true
