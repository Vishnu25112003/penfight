class_name RivalBrain
extends RefCounted
## How a rival chooses a shot (Plan/Solo/Rivals.md): list possible shots, guess what each
## does with RivalModel (several times, with the rival's own wobble), score them, take the
## best, then add the rival's aiming error. plan() does the thinking in small steps
## (step() a few shots at a time), so the game never freezes while a rival thinks.

const PULLS: Array[float] = [1.75, 2.0, 2.25, 2.5, 2.75, 3.0]
const AIM_POINTS: Array[float] = [-0.6, -0.3, 0.0, 0.3, 0.6]
const TRIES := 6               # guesses per shot, each with the rival's wobble

var rival: RivalData
var pens: Array = []           # RivalModel.pen_state per player, null when out
var me := 0
var desk_size := PenPhysics.DESK_SIZE
var rng := RandomNumberGenerator.new()

var _shots: Array[Dictionary] = []
var _next := 0
var _best := {}
var _best_score := -INF


func _init(the_rival: RivalData, pen_states: Array, player: int, size: Vector2, seed_value := 0) -> void:
	rival = the_rival
	pens = pen_states
	me = player
	desk_size = size
	rng.seed = seed_value if seed_value != 0 else randi()
	_list_shots()


func done() -> bool:
	return _next >= _shots.size()


## Scores up to `count` more shots. Returns true when every shot has been scored.
func step(count := 8) -> bool:
	var end := mini(_next + count, _shots.size())
	while _next < end:
		var s := _shots[_next]
		var score := score_shot(s)
		if score > _best_score:
			_best_score = score
			_best = s
		_next += 1
	return done()


## Scores shots for about `usec` microseconds (at least one), so a slow phone thinks over more
## frames instead of dropping them. Returns true when every shot has been scored.
func think(usec: int) -> bool:
	var end := Time.get_ticks_usec() + usec
	while not step(1) and Time.get_ticks_usec() < end:
		pass
	return done()


## The chosen shot with the rival's aiming error added: {dir: Vector2, pull: float}.
func chosen() -> Dictionary:
	while not done():
		step(64)
	var shot: Dictionary = _best if not _best.is_empty() else _safe_shot()
	var angle := deg_to_rad(rng.randfn(0.0, rival.aim_error))
	var pull := clampf(float(shot.pull) * (1.0 + rng.randfn(0.0, rival.pull_error)), 0.6, PenPhysics.MAX_PULL)
	return {dir = (shot.dir as Vector2).rotated(angle), pull = pull, target = shot.get("target", -1), score = _best_score}


func best_score() -> float:
	return _best_score


## The shots this rival thinks about: at each other pen (several points along it, several
## pulls), and a few gentle moves towards the middle. A rival who considers fewer shots
## picks a random part of the list.
func _list_shots() -> void:
	var mine: Dictionary = pens[me]
	var targets: Array[int] = []
	for i in pens.size():
		if i != me and pens[i] != null:
			targets.append(i)
	if rival.habit == RivalData.Habit.NEAREST and targets.size() > 1:
		targets.sort_custom(func(a: int, b: int) -> bool: return mine.pos.distance_to(pens[a].pos) < mine.pos.distance_to(pens[b].pos))
		targets = [targets[0]]
	elif rival.habit == RivalData.Habit.EDGE_HUNTER and targets.size() > 1:
		targets.sort_custom(func(a: int, b: int) -> bool: return RivalModel.margin(pens[a].pos, desk_size) < RivalModel.margin(pens[b].pos, desk_size))
		targets = [targets[0]]
	var all: Array[Dictionary] = []
	for t in targets:
		var other: Dictionary = pens[t]
		var points := AIM_POINTS
		if rival.habit == RivalData.Habit.GLANCER:
			points = [-0.8, -0.6, 0.6, 0.8] as Array[float]
		for u in points:
			var aim_at: Vector2 = other.pos + other.axis * other.half * u
			var d: Vector2 = aim_at - mine.pos
			if d.length() < 0.05:
				continue
			for pull in PULLS:
				if rival.habit == RivalData.Habit.HARD_HITTER and pull < 2.25:
					continue
				all.append({dir = d.normalized(), pull = pull, target = t})
	var to_middle: Vector2 = -mine.pos
	if to_middle.length() > 0.3:
		for pull in [1.0, 1.4, 1.75]:
			all.append({dir = to_middle.normalized(), pull = pull, target = -1})
	if all.size() > rival.considered:
		# Keep a random part, but always one move to the middle if there is one.
		var keep: Array[Dictionary] = []
		var order := range(all.size())
		for i in range(order.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp: int = order[i]
			order[i] = order[j]
			order[j] = tmp
		for i in rival.considered:
			keep.append(all[order[i]])
		all = keep
	_shots = all


func _safe_shot() -> Dictionary:
	var mine: Dictionary = pens[me]
	var d: Vector2 = -mine.pos
	return {dir = d.normalized() if d.length() > 0.01 else Vector2.UP, pull = 1.0, target = -1}


## The shot's worth: knocking a pen off (most), not falling off (weighted by how careful
## the rival is), and where the pens end up. Averaged over TRIES guesses with the
## rival's own wobble, so a rival who aims badly prefers safer, simpler shots.
func score_shot(s: Dictionary) -> float:
	var total := 0.0
	# Going off yourself loses as much as knocking a pen off wins, so even a wild rival
	# weighs it nearly as much; careful ones weigh it more.
	var careful := lerpf(0.85, 1.6, rival.risk)
	for k in TRIES:
		var dir := (s.dir as Vector2).rotated(deg_to_rad(rng.randfn(0.0, rival.aim_error)))
		var pull := float(s.pull) * (1.0 + rng.randfn(0.0, rival.pull_error))
		var guess := RivalModel.predict(pens, me, dir, pull, rng.randf_range(0.75, 1.25))
		var v := 0.0
		var my_margin := RivalModel.margin(guess.me_end, desk_size)
		if guess.hit >= 0:
			var their_margin := RivalModel.margin(guess.target_end, desk_size)
			if their_margin < 0.0:
				v += 100.0
			else:
				# Closer to the edge sets up the next shot.
				v += 12.0 * (1.0 - clampf(their_margin / (desk_size.x * 0.5), 0.0, 1.0))
		if my_margin < 0.0:
			v -= 100.0 * careful
		else:
			var middle_weight := 6.0 if rival.habit == RivalData.Habit.MIDDLE else 2.0
			v += middle_weight * careful * clampf(my_margin / 1.5, 0.0, 1.0)
		# A full-power flick from very close makes the shooter jump, often off the desk.
		if guess.jump:
			v -= 60.0 * careful
		elif pull > 2.8:
			v -= 4.0 * careful
		total += v
	return total / TRIES
