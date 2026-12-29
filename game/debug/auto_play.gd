class_name AutoPlay
extends Node
## Plays the game by itself for the phone heat check (debug builds only). main.gd adds it
## when user://autoplay.cfg exists (tools/phone/heat.sh puts it there). Every `every`
## seconds, when a pen may be aimed, it flicks the current pen at another pen in play with a
## random strength and a little aiming error, and presses Rematch on a settled result sheet,
## so whole matches run with their moments, sounds and screens. It starts from the home
## screen with a two-player local match, kept in its own file.

var every := 4.0
var _t := 0.0
var flicks := 0
var matches := 0


func configure(cfg: Dictionary) -> void:
	every = float(cfg.get("every", every))
	# Experiments: physics steps a second, 3D resolution scale.
	if cfg.has("ticks"):
		Engine.physics_ticks_per_second = int(cfg.ticks)
	if cfg.has("scale"):
		_scale = float(cfg.scale)


var _scale := 1.0


func _ready() -> void:
	# Its matches are kept in their own file, so a match the player kept is never touched.
	MatchSave.path = "user://autoplay_match.json"
	if _scale != 1.0:
		get_viewport().scaling_3d_scale = _scale
	print("AUTOPLAY start every=%.1f ticks=%d scale=%.2f" % [every, Engine.physics_ticks_per_second, _scale])


func _process(delta: float) -> void:
	_t += delta
	if _t < every:
		return
	# The game opens on the home screen: start a two-player local match from there.
	if App.current_screen is HomeScreen:
		App.next_match = null
		App.show_screen(&"match_desk")
		return
	var screen := App.current_screen as MatchDeskScreen
	if screen == null or screen.desk == null:
		return
	# The first-time "goes first" card: Got it.
	if screen.card != null and screen.pause_menu == null:
		screen._first_card_done()
		return
	if screen.result != null:
		if screen.is_still():
			_t = 0.0
			matches += 1
			print("AUTOPLAY match %d done, flicks so far %d" % [matches, flicks])
			screen._rematch()
		return
	var desk := screen.desk
	if not desk.can_aim():
		return
	_t = 0.0
	var pen := desk.current_pen()
	var target := _target(desk, pen)
	var dir := (target - pen.balance_point())
	dir.y = 0.0
	dir = dir.normalized().rotated(Vector3.UP, randf_range(-0.25, 0.25))
	flicks += 1
	desk.aim.flicked.emit(pen, pen.balance_point(), dir, randf_range(0.35, 1.0) * PenPhysics.MAX_PULL)


func _target(desk: MatchDesk, pen: Pen) -> Vector3:
	for i in desk.pens.size():
		var other: Pen = desk.pens[i]
		if other != pen and desk.rules.in_play[i] and not other.is_out():
			return other.balance_point()
	return Vector3.ZERO
