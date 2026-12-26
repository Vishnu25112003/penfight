class_name MatchSounds
extends Node
## The sounds of a match: pens hitting pens, the desk and the floor, the slide of a pen
## across the desk, the flick, and the class reacting. MatchDesk adds one as a child.

## Impact strength (change of speed, units/s) at which a hit is at full loudness.
const HIT_FULL := 8.0
## Pen on pen from this strength up uses the hard click.
const HARD_FROM := 3.5
## The same two things hitting again within this long is the same hit.
const SAME_HIT := 0.06
## One floor fall per pen within this long (it bounces on the tiles).
const SAME_FALL := 1.2
## A pen sliding at this speed (units/s) slides at full loudness; below SLIDE_FROM it is quiet.
const SLIDE_FULL := 6.0
const SLIDE_FROM := 0.4
## A pen that ends a shot this close to a desk edge (units) after moving is a close call.
const CLOSE_EDGE := 0.35
const CLOSE_MOVED := 0.5

var desk: MatchDesk
var _recent := {}                # key -> time of the last hit
var _time := 0.0
var _start_pos := {}             # Pen -> position when the shot began
var _slide := 0.0


func setup(the_desk: MatchDesk) -> void:
	desk = the_desk
	for pen in desk.pens:
		pen.report_impacts = true
		pen.impact.connect(_on_impact.bind(pen))
	desk.shot_started.connect(_on_shot_started)
	desk.pen_knocked.connect(_on_pen_knocked)
	desk.shot_finished.connect(_on_shot_finished)
	desk.match_over.connect(func(_w: int) -> void: Sound.play(&"cheer"))


## Loudness 0..1 of a hit of this strength.
static func hit_level(strength: float) -> float:
	return clampf((strength - Pen.IMPACT_MIN) / (HIT_FULL - Pen.IMPACT_MIN), 0.0, 1.0) * 0.9 + 0.1


## Loudness 0..1 of the slide for the fastest pen sliding on the desk.
static func slide_level(speed: float) -> float:
	return clampf((speed - SLIDE_FROM) / (SLIDE_FULL - SLIDE_FROM), 0.0, 1.0)


## The sound a hit on other makes: pen_hit_soft or _hard, desk_tap, floor_fall, or &"".
static func hit_sound(other: Object, strength: float) -> StringName:
	if other is Pen:
		return &"pen_hit_hard" if strength >= HARD_FROM else &"pen_hit_soft"
	if other is CollisionObject3D:
		var layer := (other as CollisionObject3D).collision_layer
		if layer & PenPhysics.LAYER_DESK:
			return &"desk_tap"
		if layer & PenPhysics.LAYER_FLOOR:
			return &"floor_fall"
	return &""


func _on_impact(other: Object, strength: float, _at: Vector3, pen: Pen) -> void:
	var sound := hit_sound(other, strength)
	if sound == &"":
		return
	var key: Variant
	var gap := SAME_HIT
	if other is Pen:
		# Both pens report the same hit; count it once.
		var a := pen.get_instance_id()
		var b := (other as Pen).get_instance_id()
		key = [mini(a, b), maxi(a, b)]
	elif sound == &"floor_fall":
		key = [pen.get_instance_id(), &"floor"]
		gap = SAME_FALL
	else:
		key = [pen.get_instance_id(), other.get_instance_id()]
	if _time - float(_recent.get(key, -10.0)) < gap:
		return
	_recent[key] = _time
	Sound.play(sound, 1.0 if sound == &"floor_fall" else hit_level(strength))


func _on_shot_started(player: int) -> void:
	_start_pos.clear()
	for pen in desk.pens:
		_start_pos[pen] = pen.global_position
	var pen := desk.pens[player]
	var speed := pen.linear_velocity.length() + pen.angular_velocity.length() * 0.05
	Sound.play(&"flick", clampf(0.35 + speed / 12.0, 0.35, 1.0))


func _on_pen_knocked(player: int) -> void:
	# The shooter's own pen going off is a groan; anybody else's is a cheer.
	Sound.play(&"groan" if player == desk.rules.current_player else &"cheer")


func _on_shot_finished(fell: Array[int]) -> void:
	if not fell.is_empty():
		return
	for p in desk.pens.size():
		if desk.rules.in_play[p] and is_close_call(desk.pens[p], _start_pos.get(desk.pens[p], desk.pens[p].global_position), desk.desk.size):
			Sound.play(&"ooh" if randf() < 0.65 else &"whispers")
			return


## True when a pen moved during the shot and stopped near an edge of the desk.
static func is_close_call(pen: Pen, start: Vector3, desk_size: Vector2) -> bool:
	var pos := pen.global_position
	if Vector2(pos.x - start.x, pos.z - start.z).length() < CLOSE_MOVED:
		return false
	var edge := minf(desk_size.x * 0.5 - absf(pos.x), desk_size.y * 0.5 - absf(pos.z))
	return edge >= 0.0 and edge < CLOSE_EDGE


func _physics_process(delta: float) -> void:
	_time += delta
	var fastest := 0.0
	for pen in desk.pens:
		if pen.touching_desk and not pen.freeze:
			var v := pen.linear_velocity
			fastest = maxf(fastest, Vector2(v.x, v.z).length())
	# Ease the level so the slide does not crackle on and off.
	var target := slide_level(fastest)
	_slide = move_toward(_slide, target, delta * (12.0 if target > _slide else 4.0))
	Sound.set_loop(&"slide_loop", _slide)


func _exit_tree() -> void:
	Sound.set_loop(&"slide_loop", 0.0)
