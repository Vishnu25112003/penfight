class_name GameRules
extends RefCounted
## The rules from Plan/Game Rules.md as plain code, with no 3D nodes.
## Players are numbered 0 to count-1 in seat order. Turn and Round Flow uses these.

enum Outcome {
	NEXT_TURN,    ## two or more pens are still in: the next player flicks
	ROUND_WON,    ## exactly one pen is left: its player wins the round
	REPLAY,       ## no pen is left (everyone still in fell on one shot): replay the round
}

const MIN_PLAYERS := 2
const MAX_PLAYERS := 6


static func is_valid_player_count(count: int) -> bool:
	return count >= MIN_PLAYERS and count <= MAX_PLAYERS


## 2 or 3 players: first to 3 rounds. 4 to 6 players: first to 2.
static func rounds_to_win(count: int) -> int:
	assert(is_valid_player_count(count))
	return 3 if count <= 3 else 2


## The first flick moves to the next player each round. round_number counts
## rounds that were decided, from 0. A replayed round keeps its number, so it
## keeps the same first player. first_opener is who opens round 1 (chosen when
## the match is set up; in the recorded reference match it was player 2).
static func first_player(round_number: int, count: int, first_opener: int = 0) -> int:
	return posmod(first_opener + round_number, count)


## Starting positions rotate between rounds: in round r, player p starts at
## position (p + r) mod count. Position 0 is the first starting spot on the desk.
static func start_position(player: int, round_number: int, count: int) -> int:
	return posmod(player + round_number, count)


## The next player after `current` whose pen is still in, in seat order.
## Returns -1 if no other player is still in.
static func next_player(current: int, in_play: Array[bool]) -> int:
	var count := in_play.size()
	for step in range(1, count + 1):
		var p := posmod(current + step, count)
		if in_play[p] and p != current:
			return p
	return -1


## Decides what a shot means once every pen has stopped.
## shooter: who flicked. in_play: who was still in before the shot.
## fell: the players whose pens went out on this shot.
## Returns { outcome: Outcome, in_play: Array[bool], winner: int, next_player: int }.
## winner is -1 unless ROUND_WON; next_player is -1 unless NEXT_TURN.
static func resolve_shot(shooter: int, in_play: Array[bool], fell: Array[int]) -> Dictionary:
	var after: Array[bool] = in_play.duplicate()
	for p in fell:
		after[p] = false
	var left: Array[int] = []
	for p in after.size():
		if after[p]:
			left.append(p)
	var result := {outcome = Outcome.NEXT_TURN, in_play = after, winner = -1, next_player = -1}
	if left.is_empty():
		result.outcome = Outcome.REPLAY
		result.in_play = in_play.duplicate()
	elif left.size() == 1:
		result.outcome = Outcome.ROUND_WON
		result.winner = left[0]
	else:
		# Hit or miss, the turn passes in fixed seat order, skipping players who are out.
		result.next_player = next_player(shooter, after)
	return result


## The player who has won the match, or -1 if nobody has enough rounds yet.
static func match_winner(round_wins: Array[int]) -> int:
	var needed := rounds_to_win(round_wins.size())
	for p in round_wins.size():
		if round_wins[p] >= needed:
			return p
	return -1
