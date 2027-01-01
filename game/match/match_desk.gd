class_name MatchDesk
extends Node
## Runs a local match on the 3D desk (Plan/Screens/Match Desk.md): places the pens on
## their start spots, lets only the current player's pen be flicked, watches the pens
## stop and tells MatchRules what fell. It has no 2D parts; the match desk screen shows
## its signals. Give it the world (the main scene: Room and Desk), a FlickAim and a setup.

signal turn_started(player: int, opens: bool)
signal shot_started(player: int)
signal pen_knocked(player: int)
## A round was won or replayed. entry is the MatchRules history entry.
signal round_over(entry: Dictionary)
## The pens stopped after a flick; fell lists the players whose pens went off.
signal shot_finished(fell: Array[int])
signal match_over(winner: int)
signal aim_allowed_changed(allowed: bool)

const PEN_SCENE := preload("res://match/pen.tscn")
const SAVE_VERSION := 1
## The wait after a round before the pens are set out again (a tap skips it).
const NEXT_ROUND_DELAY := 2.0
## A shot that somehow never settles is ended after this long.
const MAX_SHOT_TIME := 15.0
## Players from this many up play on the wide desk.
const WIDE_FROM := 4
## Start spots lie on an oval round the middle of the desk.
const SPOT_DEPTH := 2.4         # half the oval's length along the desk (z)
const SPOT_SIDE_ROOM := 1.0     # gap from the oval to the desk's side edges (x)

var setup: MatchSetup
var rules: MatchRules
var pens: Array[Pen] = []        # one per player, in seat order
var world: Node3D
var room: Classroom
var camera: DeskCamera
var desk: Desk
var aim: FlickAim
var sounds: MatchSounds
## Seconds since the match began, not counting time when paused.
var clock := 0.0
var paused := false:
	set(v):
		paused = v
		if v and aim:
			aim.cancel()
		_update_aim()

var _pens_root: Node3D
var _watch: PenWatch
var _shot_time := 0.0
var _knocked: Array[Pen] = []
var _wait := -1.0
var _blocked := 0                # cards on screen that stop aiming
## The rules as the current round began, for "play this round again".
var _round_rules := {}
## The match as the current turn began (rules, pens, clock), for saving: a match can be
## kept at the start of any turn, so leaving mid-shot keeps the turn before the shot.
var _turn_state := {}
## The rival's thinking for this turn, and how long it still waits before flicking.
## Each seat's computer rival, or null for a person (from the setup; tests may swap them).
var rivals: Array[RivalData] = []
var _rival: RivalBrain
var _rival_wait := 0.0
## About a second to think: long enough to read as thinking, short enough not to bore.
const RIVAL_THINK := 1.0
## Most thinking in one frame, so 60 fps has time left for the rest.
const RIVAL_THINK_USEC := 3000


## Starts the match. world must hold Room (with Camera) and Desk/Desk, as main.tscn does.
## saved: data from build_save() to carry on a kept match instead of starting a new one.
func begin(the_world: Node3D, the_aim: FlickAim, the_setup: MatchSetup, saved := {}) -> void:
	assert(the_setup.is_valid(), "a match needs 2 to 6 players, each with a colour and a pen")
	world = the_world
	setup = the_setup
	aim = the_aim
	room = world.get_node("Room") as Classroom
	camera = room.get_node("Camera") as DeskCamera
	desk = world.get_node("Desk/Desk") as Desk
	var wide := setup.player_count() >= WIDE_FROM
	desk.wide = wide
	room.wide_desk = wide
	camera.wide = wide
	camera.yaw_degrees = 0.0
	# Deferred: the walk tween still counts as running while it sends walk_finished.
	camera.walk_finished.connect(_update_aim, CONNECT_DEFERRED)

	_pens_root = Node3D.new()
	_pens_root.name = "MatchPens"
	world.add_child(_pens_root)
	for p in setup.player_count():
		var pen: Pen = PEN_SCENE.instantiate()
		pen.name = "Pen%d" % (p + 1)
		pen.data = setup.pen_data(p)
		_pens_root.add_child(pen)
		pen.band_color = setup.colors[p]
		pen.sleeved = setup.pen_ids.count(setup.pen_ids[p]) > 1
		pens.append(pen)

	for p in setup.player_count():
		rivals.append(setup.rival_data(p))

	sounds = MatchSounds.new()
	sounds.name = "MatchSounds"
	add_child(sounds)
	sounds.setup(self)

	aim.camera = camera
	aim.pens = pens
	aim.auto_apply = false
	aim.flicked.connect(_on_flicked)

	if not saved.is_empty() and _restore(saved):
		return
	rules = MatchRules.new()
	var opener := setup.opener
	if opener < 0:
		opener = randi() % setup.player_count()
	rules.setup(setup.player_count(), opener)
	_start_round()


func _exit_tree() -> void:
	if is_instance_valid(_pens_root):
		_pens_root.queue_free()
	if is_instance_valid(desk):
		desk.wide = false
		room.wide_desk = false
		camera.wide = false
		camera.yaw_degrees = 0.0


## Where start spot `index` of `count` lies on a desk of `desk_size`: {pos: Vector2 (x, z), yaw}.
## Spot 0 is at the near end (in front of the camera), the others follow round an oval;
## with two players spot 1 is at the far end. Pens lie across the line to the middle, cap
## to the right, as in the reference.
static func spot(index: int, count: int, desk_size: Vector2) -> Dictionary:
	var rx := desk_size.x * 0.5 - SPOT_SIDE_ROOM
	var rz := SPOT_DEPTH
	var a := TAU * index / count
	var pos := Vector2(rx * sin(a), rz * cos(a))
	var yaw := atan2(rz * sin(a), rx * cos(a))
	if yaw > PI * 0.5 + 0.001:
		yaw -= PI
	elif yaw < -PI * 0.5 - 0.001:
		yaw += PI
	return {pos = pos, yaw = yaw}


## Cards and walking use this: while anything blocks, the pen cannot be picked.
func block_aim(on: bool) -> void:
	_blocked = maxi(_blocked + (1 if on else -1), 0)
	if on and aim:
		aim.cancel()
	_update_aim()


func can_aim() -> bool:
	return rules != null and rules.state == MatchRules.State.AIM and not paused and _blocked == 0 \
		and not camera.is_walking() and not is_rival(rules.current_player)


## True when the computer plays this seat.
func is_rival(player: int) -> bool:
	return player >= 0 and player < rivals.size() and rivals[player] != null


## True while a computer rival is thinking about its shot.
func rival_thinking() -> bool:
	return _rival != null


func walk_round() -> void:
	if camera.is_walking():
		return
	aim.cancel()
	camera.walk_round()
	_update_aim()


func current_pen() -> Pen:
	return pens[rules.current_player] if rules.current_player >= 0 else null


## True while the desk waits to set out the next round.
func is_waiting() -> bool:
	return _wait >= 0.0


## Ends the wait after a round straight away.
func skip_wait() -> void:
	if _wait >= 0.0:
		_wait = 0.0


## The chalkboard's one line: "first to 3", "player 1 needs one more", "player 1 takes the match".
func score_line() -> String:
	var needed := GameRules.rounds_to_win(setup.player_count())
	var winner := rules.match_winner()
	if winner >= 0:
		return "%s takes the match" % setup.names[winner]
	var close: Array[String] = []
	for p in match_point_players():
		close.append(setup.names[p])
	if close.size() == 1:
		return "%s needs one more" % close[0]
	if close.size() > 1:
		return "%s need one more" % " and ".join(close)
	return "first to %d" % needed


## Players one round away from winning the match (none once it is won).
func match_point_players() -> Array[int]:
	var a: Array[int] = []
	if rules == null or rules.match_winner() >= 0:
		return a
	var needed := GameRules.rounds_to_win(setup.player_count())
	for p in setup.player_count():
		if rules.round_wins[p] == needed - 1:
			a.append(p)
	return a


## True during a round (aiming or pens moving), when "play this round again" makes sense.
func can_restart_round() -> bool:
	return rules != null and not setup.online and not _round_rules.is_empty() \
		and (rules.state == MatchRules.State.AIM or rules.state == MatchRules.State.PENS_MOVING)


## Puts the match back as this round began: same score, same opener, pens on their spots.
## Flicks made in the round are dropped.
func restart_round() -> bool:
	if not can_restart_round():
		return false
	aim.cancel()
	rules = MatchRules.from_dict(_round_rules)
	_wait = -1.0
	_place_round_pens()
	_announce_turn(true)
	return true


## Everything needed to carry on later, as JSON-safe values, or {} when the match is over.
func build_save() -> Dictionary:
	if rules == null or rules.state == MatchRules.State.MATCH_WON or rules.state == MatchRules.State.SETUP:
		return {}
	var d := {version = SAVE_VERSION, setup = setup.to_dict(), round_rules = _round_rules}
	if rules.state == MatchRules.State.ROUND_WON or rules.state == MatchRules.State.ROUND_START:
		d.rules = rules.to_dict()      # between rounds: the next round starts on carrying on
		d.pens = []
		d.opens = true
		d.clock = clock
	else:
		d.merge(_turn_state, true)
	return d


## True when d is a usable build_save(): a good setup and rules, and pen poses that are
## seven numbers each.
static func check_save(d: Dictionary) -> bool:
	if not SaveFile.is_int(d, "version", SAVE_VERSION, SAVE_VERSION):
		return false
	if not d.get("setup") is Dictionary or not MatchSetup.check_dict(d.setup):
		return false
	if not d.get("rules") is Dictionary or not MatchRules.check_dict(d.rules):
		return false
	if int(d.rules.player_count) != d.setup.names.size():
		return false
	var rr: Variant = d.get("round_rules", {})
	if not rr is Dictionary or (not rr.is_empty() and not MatchRules.check_dict(rr)):
		return false
	var pens: Variant = d.get("pens", [])
	if not pens is Array or not (pens.is_empty() or pens.size() == d.setup.names.size()):
		return false
	for a: Variant in pens:
		if not a is Array or a.size() != 7 or not a.all(func(v: Variant) -> bool: return (v is float or v is int) and absf(float(v)) < 1000.0):
			return false
	return d.get("opens", false) is bool and (not d.has("clock") or SaveFile.is_num(d, "clock", 0.0))


func _restore(d: Dictionary) -> bool:
	var r := MatchRules.from_dict(d.get("rules", {}))
	if r == null or r.player_count != setup.player_count():
		return false
	rules = r
	_round_rules = d.get("round_rules", {})
	clock = float(d.get("clock", 0.0))
	match rules.state:
		MatchRules.State.ROUND_WON:
			rules.next_round()
			_start_round()
		MatchRules.State.ROUND_START:
			_start_round()
		_:
			var saved_pens: Array = d.get("pens", [])
			if saved_pens.size() != pens.size():
				_place_round_pens()
			else:
				for p in pens.size():
					pens[p].set_pose(_pose_from(saved_pens[p]))
			_announce_turn(bool(d.get("opens", false)))
	return true


# --- Inside -----------------------------------------------------------------

func _start_round() -> void:
	rules.start_round(clock)
	_round_rules = rules.to_dict()
	_place_round_pens()
	_announce_turn(true)


func _place_round_pens() -> void:
	var size := desk.size
	for p in pens.size():
		# Offset by the round-1 opener, so the opener starts at the near end. With two
		# players whoever opens a round is then always nearest the camera, as in the reference.
		var s := spot(posmod(rules.start_position(p) - rules.first_opener, pens.size()), pens.size(), size)
		pens[p].place(s.pos, s.yaw)


func _announce_turn(opens: bool) -> void:
	_turn_state = {
		rules = rules.to_dict(),
		pens = pens.map(func(pen: Pen) -> Array: return _pose_to(pen.global_transform)),
		opens = opens,
		clock = clock,
	}
	aim.active_pen = current_pen()
	_rival = null
	_rival_wait = RIVAL_THINK
	_update_aim()
	turn_started.emit(rules.current_player, opens)


func _on_flicked(pen: Pen, point: Vector3, direction: Vector3, pull: float) -> void:
	if pen != current_pen() or not rules.flick():
		return
	FlickAim.apply_flick(pen, point, direction, pull)
	var watched: Array[Pen] = []
	for p in pens.size():
		if rules.in_play[p]:
			watched.append(pens[p])
	_watch = PenWatch.new(watched)
	_knocked.clear()
	_shot_time = 0.0
	_update_aim()
	shot_started.emit(rules.current_player)


func _process(delta: float) -> void:
	if rules == null or paused:
		return
	clock += delta
	_rival_turn(delta)
	if _wait >= 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_wait = -1.0
			if rules.state == MatchRules.State.ROUND_WON:
				rules.next_round()
			if rules.state == MatchRules.State.ROUND_START:
				_start_round()


## A rival's turn: once nothing blocks play, think a little each frame for about a
## second, then flick, the same way a finger does (through aim.flicked).
func _rival_turn(delta: float) -> void:
	if rules.state != MatchRules.State.AIM or not is_rival(rules.current_player):
		return
	if _blocked > 0 or camera.is_walking():
		return
	var player := rules.current_player
	if _rival == null:
		var states := []
		for p in pens.size():
			states.append(RivalModel.pen_state(pens[p]) if rules.in_play[p] else null)
		var size := PenPhysics.DESK_SIZE_WIDE if desk.wide else PenPhysics.DESK_SIZE
		_rival = RivalBrain.new(rivals[player], states, player, size)
	_rival.think(RIVAL_THINK_USEC)
	_rival_wait -= delta
	if _rival_wait > 0.0 or not _rival.done():
		return
	var shot := _rival.chosen()
	_rival = null
	var pen := current_pen()
	var d: Vector2 = shot.dir
	aim.flicked.emit(pen, pen.balance_point(), Vector3(d.x, 0.0, d.y), float(shot.pull))


func _physics_process(delta: float) -> void:
	if rules == null or rules.state != MatchRules.State.PENS_MOVING:
		return
	_shot_time += delta
	_watch.step(delta)
	for pen in _watch.out_pens:
		if not pen in _knocked:
			_knocked.append(pen)
			camera.knock()
			pen_knocked.emit(pens.find(pen))
	if _watch.is_stopped() or _shot_time >= MAX_SHOT_TIME:
		_shot_finished()


func _shot_finished() -> void:
	var fell: Array[int] = []
	for p in pens.size():
		if rules.in_play[p] and pens[p].is_out():
			fell.append(p)
	var before := rules.history.size()
	rules.pens_stopped(fell, clock)
	shot_finished.emit(fell)
	match rules.state:
		MatchRules.State.AIM:
			_announce_turn(false)
		MatchRules.State.ROUND_WON, MatchRules.State.ROUND_START:
			_wait = NEXT_ROUND_DELAY
			_update_aim()
			round_over.emit(rules.history[before])
		MatchRules.State.MATCH_WON:
			_update_aim()
			round_over.emit(rules.history[before])
			match_over.emit(rules.match_winner())


static func _pose_to(t: Transform3D) -> Array:
	var q := t.basis.get_rotation_quaternion()
	return [t.origin.x, t.origin.y, t.origin.z, q.x, q.y, q.z, q.w]


static func _pose_from(a: Array) -> Transform3D:
	var q := Quaternion(float(a[3]), float(a[4]), float(a[5]), float(a[6])).normalized()
	return Transform3D(Basis(q), Vector3(float(a[0]), float(a[1]), float(a[2])))


func _update_aim() -> void:
	if aim == null:
		return
	var allowed := can_aim()
	if aim.enabled != allowed:
		aim.enabled = allowed
		if not allowed:
			aim.cancel()
		aim_allowed_changed.emit(allowed)
