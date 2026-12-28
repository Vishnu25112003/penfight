class_name MatchRules
extends RefCounted
## The order of a match, as plain code with no 3D nodes (Plan/Systems/Turn and Round Flow.md).
## The match desk calls flick() when a pen is released and pens_stopped() when
## every pen has stopped. Times are seconds since the match began, given by the caller.
##
##   SETUP > ROUND_START > AIM > PENS_MOVING > (check) > AIM          nobody fell, or not decided
##                                                     > ROUND_WON    one pen left
##                                                     > ROUND_START  everyone left fell: replay
##   ROUND_WON > ROUND_START   nobody has enough rounds
##   ROUND_WON > MATCH_WON

signal state_changed(state: State)
signal turn_changed(player: int)
signal round_won(entry: Dictionary)
signal round_replayed(entry: Dictionary)
signal match_won(player: int)

enum State { SETUP, ROUND_START, AIM, PENS_MOVING, ROUND_WON, MATCH_WON }

const SAVE_VERSION := 1

var state := State.SETUP
var player_count := 0
var first_opener := 0
## Rounds that were decided, from 0. A replay does not count.
var round_number := 0
var round_wins: Array[int] = []
var current_player := -1
var in_play: Array[bool] = []

## Per player, for the whole match.
var flicks: Array[int] = []
var knocked_off: Array[int] = []    # other pens this player knocked off
var went_off: Array[int] = []       # times this player's own shot sent their own pen off

## One entry per round, including replays:
## { number, winner (-1 for a replay), replay, flicks, flicks_by (per player),
##   started_at, ended_at, shooter, fell }
var history: Array[Dictionary] = []

var _round_flicks := 0
var _round_flicks_by: Array[int] = []
var _round_started_at := 0.0


## Starts a new match. opener is who flicks first in round 1.
func setup(count: int, opener: int = 0) -> void:
	assert(GameRules.is_valid_player_count(count), "2 to 6 players")
	player_count = count
	first_opener = posmod(opener, count)
	round_number = 0
	round_wins = _zeros(count)
	flicks = _zeros(count)
	knocked_off = _zeros(count)
	went_off = _zeros(count)
	history.clear()
	current_player = -1
	in_play.clear()
	_set_state(State.ROUND_START)


## Begins the round (also after a replay). Pens go to their start spots.
func start_round(at: float) -> void:
	assert(state == State.ROUND_START, "start_round only from ROUND_START")
	in_play = []
	in_play.resize(player_count)
	in_play.fill(true)
	_round_flicks = 0
	_round_flicks_by = _zeros(player_count)
	_round_started_at = at
	current_player = GameRules.first_player(round_number, player_count, first_opener)
	_set_state(State.AIM)
	turn_changed.emit(current_player)


## Where each player's pen starts this round (see GameRules.start_position).
func start_position(player: int) -> int:
	return GameRules.start_position(player, round_number, player_count)


## The current player released their pen. Returns false if a flick is not allowed now.
func flick() -> bool:
	if state != State.AIM:
		return false
	_round_flicks += 1
	_round_flicks_by[current_player] += 1
	flicks[current_player] += 1
	_set_state(State.PENS_MOVING)
	return true


## Every pen has stopped. fell = players whose pens went out on this shot.
func pens_stopped(fell: Array[int], at: float) -> void:
	assert(state == State.PENS_MOVING, "pens_stopped only after a flick")
	var shooter := current_player
	var newly_out: Array[int] = []
	for p in fell:
		if in_play[p] and not p in newly_out:
			newly_out.append(p)
	for p in newly_out:
		if p == shooter:
			went_off[shooter] += 1
		else:
			knocked_off[shooter] += 1

	var result := GameRules.resolve_shot(shooter, in_play, newly_out)
	match result.outcome:
		GameRules.Outcome.NEXT_TURN:
			in_play = result.in_play
			current_player = result.next_player
			_set_state(State.AIM)
			turn_changed.emit(current_player)
		GameRules.Outcome.ROUND_WON:
			in_play = result.in_play
			var entry := _close_round(result.winner, false, shooter, newly_out, at)
			round_wins[result.winner] += 1
			round_number += 1
			round_won.emit(entry)
			var winner := GameRules.match_winner(round_wins)
			if winner >= 0:
				_set_state(State.MATCH_WON)
				match_won.emit(winner)
			else:
				_set_state(State.ROUND_WON)
		GameRules.Outcome.REPLAY:
			var entry := _close_round(-1, true, shooter, newly_out, at)
			_set_state(State.ROUND_START)
			round_replayed.emit(entry)


## After a round is won, go to the next round.
func next_round() -> void:
	assert(state == State.ROUND_WON, "next_round only from ROUND_WON")
	_set_state(State.ROUND_START)


func match_winner() -> int:
	return GameRules.match_winner(round_wins) if player_count > 0 else -1


func total_flicks() -> int:
	var n := 0
	for f in flicks:
		n += f
	return n


func decided_rounds() -> Array[Dictionary]:
	return history.filter(func(e: Dictionary) -> bool: return not e.replay)


## A short line for the round list, e.g. "player 1 knocked player 2 off".
## names: one display name per player; defaults to "player 1", "player 2", ...
static func describe(entry: Dictionary, names: Array = []) -> String:
	var n := func(p: int) -> String: return names[p] if p < names.size() else "player %d" % (p + 1)
	var shooter: int = entry.shooter
	var fell: Array = entry.fell
	var others := fell.filter(func(p: int) -> bool: return p != shooter).map(n)
	if entry.replay:
		return "every pen went off, so the round was replayed"
	var winner: int = entry.winner
	if winner == shooter:
		return "%s knocked %s off" % [n.call(shooter), " and ".join(others)]
	if shooter in fell:
		if others.is_empty():
			return "%s went off, so %s won" % [n.call(shooter), n.call(winner)]
		return "%s went off with %s, so %s won" % [n.call(shooter), " and ".join(others), n.call(winner)]
	return "%s knocked %s off, leaving %s" % [n.call(shooter), " and ".join(others), n.call(winner)]


# --- Saving -----------------------------------------------------------------

## A match can be saved at the start of any turn, between rounds, or when it is over.
## While pens are moving the shot is not finished, so it cannot be saved.
func can_save() -> bool:
	return state != State.PENS_MOVING and state != State.SETUP


## Everything needed to carry on later, as JSON-safe values.
func to_dict() -> Dictionary:
	assert(can_save(), "cannot save while pens are moving")
	return {
		version = SAVE_VERSION,
		state = state,
		player_count = player_count,
		first_opener = first_opener,
		round_number = round_number,
		round_wins = round_wins.duplicate(),
		current_player = current_player,
		in_play = in_play.duplicate(),
		flicks = flicks.duplicate(),
		knocked_off = knocked_off.duplicate(),
		went_off = went_off.duplicate(),
		history = history.duplicate(true),
		round_flicks = _round_flicks,
		round_flicks_by = _round_flicks_by.duplicate(),
		round_started_at = _round_started_at,
	}


## Restores a match from to_dict(), also after a trip through JSON (where every
## number comes back as a float). Returns null if the data is not usable.
static func from_dict(d: Dictionary) -> MatchRules:
	if not check_dict(d):
		return null
	var count := int(d.get("player_count", 0))
	var m := MatchRules.new()
	m.player_count = count
	m.state = int(d.state) as State
	m.first_opener = int(d.first_opener)
	m.round_number = int(d.round_number)
	m.round_wins = _ints(d.round_wins)
	m.current_player = int(d.current_player)
	m.in_play = _bools(d.in_play)
	m.flicks = _ints(d.flicks)
	m.knocked_off = _ints(d.knocked_off)
	m.went_off = _ints(d.went_off)
	m._round_flicks = int(d.round_flicks)
	m._round_flicks_by = _ints(d.round_flicks_by)
	m._round_started_at = float(d.round_started_at)
	for e: Dictionary in d.history:
		m.history.append({
			number = int(e.number), winner = int(e.winner), replay = bool(e.replay),
			flicks = int(e.flicks), flicks_by = _ints(e.flicks_by),
			started_at = float(e.started_at), ended_at = float(e.ended_at),
			shooter = int(e.shooter), fell = _ints(e.fell),
		})
	if m.round_wins.size() != count or m.flicks.size() != count:
		return null
	return m


## True when d has every value to_dict() writes, each of the right kind and in range, so
## a damaged or edited file is refused instead of breaking the match.
static func check_dict(d: Dictionary) -> bool:
	var S := SaveFile
	if not S.is_int(d, "version", SAVE_VERSION, SAVE_VERSION) or not S.is_int(d, "player_count", GameRules.MIN_PLAYERS, GameRules.MAX_PLAYERS):
		return false
	var n := int(d.player_count)
	if not (S.is_int(d, "state", State.ROUND_START, State.MATCH_WON) and int(d.state) != State.PENS_MOVING
			and S.is_int(d, "first_opener", 0, n - 1) and S.is_int(d, "round_number", 0, 1000)
			and S.is_int(d, "current_player", -1, n - 1) and S.is_int(d, "round_flicks", 0, 100000)
			and S.is_num(d, "round_started_at", 0.0)):
		return false
	var need := GameRules.rounds_to_win(n)
	# in_play and round_flicks_by are empty until the first round is set out.
	var empty := func(key: String) -> bool: return d.get(key) is Array and d[key].is_empty()
	if not (S.is_int_list(d, "round_wins", n, 0, need) and (S.is_bool_list(d, "in_play", n) or empty.call("in_play"))
			and S.is_int_list(d, "flicks", n) and S.is_int_list(d, "knocked_off", n)
			and S.is_int_list(d, "went_off", n) and (S.is_int_list(d, "round_flicks_by", n) or empty.call("round_flicks_by"))):
		return false
	var h: Variant = d.get("history")
	if not h is Array or h.size() > 1000:
		return false
	for e: Variant in h:
		if not e is Dictionary:
			return false
		if not (S.is_int(e, "number", 1, 1000) and S.is_int(e, "winner", -1, n - 1) and S.is_bool(e, "replay")
				and S.is_int(e, "flicks", 0, 100000) and S.is_int_list(e, "flicks_by", n)
				and S.is_num(e, "started_at", 0.0) and S.is_num(e, "ended_at", 0.0)
				and S.is_int(e, "shooter", 0, n - 1) and S.is_int_list(e, "fell", -1, 0, n - 1)):
			return false
	return true


# --- Inside -----------------------------------------------------------------

func _close_round(winner: int, replay: bool, shooter: int, fell: Array[int], at: float) -> Dictionary:
	var entry := {
		number = round_number + 1,
		winner = winner,
		replay = replay,
		flicks = _round_flicks,
		flicks_by = _round_flicks_by.duplicate(),
		started_at = _round_started_at,
		ended_at = at,
		shooter = shooter,
		fell = fell.duplicate(),
	}
	history.append(entry)
	return entry


func _set_state(s: State) -> void:
	state = s
	state_changed.emit(s)


static func _zeros(count: int) -> Array[int]:
	var a: Array[int] = []
	a.resize(count)
	a.fill(0)
	return a


static func _ints(values: Array) -> Array[int]:
	var a: Array[int] = []
	for v in values:
		a.append(int(v))
	return a


static func _bools(values: Array) -> Array[bool]:
	var a: Array[bool] = []
	for v in values:
		a.append(bool(v))
	return a
