@tool
class_name DeskCamera
extends Camera3D
## The fixed match camera: high behind the near end of the desk, looking down at it with
## the chalkboard in view. Its pose was fitted to the reference picture (desk corners within
## half a pixel at 1039 x 914). It keeps that framing on every screen shape, walks round the
## desk to the other end, gives a small push for knockouts, and backs off for the wide desk.

signal walk_finished

const PHYS := preload("res://match/pen_physics.gd")

## Fitted to the reference picture (see [[Camera]]).
const BASE_POSITION := Vector3(0, 9.364, 5.255)
const PITCH_DEGREES := -57.25
const REFERENCE_SIZE := Vector2(1039, 914)
## Horizontal field of view at the reference shape. Narrower screens keep this width, so a
## portrait phone shows the whole desk; wider screens keep the matching height instead.
const FOV_ACROSS := 66.86
const WALK_TIME := 1.4
const PUSH_DISTANCE := 0.35
## Room left round the desk on every side of the screen, as a share of its size.
const SCREEN_MARGIN := 0.02
## On touch screens, the weakest shot from a desk edge, with the finger kept on screen,
## must reach this much power (see FlickAim.reach_report and [[Flick and Aim]]).
const TOUCH_REACH := 0.9

## The wide desk (4 to 6 players). The camera backs off until it fills the same share of the
## screen as the standard desk.
@export var wide := false:
	set(v):
		wide = v
		fit()
## Touch screens: back off when needed so every edge pen can be pulled to TOUCH_REACH
## without the finger leaving the screen. Mouse play keeps the reference framing (a drag can
## leave the window). Set from the device when the camera starts; tests set it directly.
@export var for_touch := false:
	set(v):
		for_touch = v
		fit()
## Where round the desk the camera stands: 0 = the near end (the reference), 180 = the far end.
@export_range(0.0, 360.0, 0.1) var yaw_degrees := 0.0:
	set(v):
		yaw_degrees = v
		_place()

var _distance_scale := 1.0
## Touch fits already worked out, by screen size and desk (they cost up to ~50 ms each).
static var _reach_cache := {}
var _push := 0.0
var _walk: Tween
var _knock: Tween


func _ready() -> void:
	if not Engine.is_editor_hint():
		for_touch = DisplayServer.is_touchscreen_available()
	get_viewport().size_changed.connect(fit)
	fit()


## Vertical field of view, in degrees, that matches FOV_ACROSS at the reference shape.
static func fov_tall() -> float:
	var aspect := REFERENCE_SIZE.x / REFERENCE_SIZE.y
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV_ACROSS) / 2.0) / aspect))


## Pick the field of view for the screen's shape, then the distance for the desk size.
func fit() -> void:
	if not is_inside_tree():
		return
	var size := get_viewport().get_visible_rect().size
	if size.y <= 0.0:
		return
	if size.x / size.y >= REFERENCE_SIZE.x / REFERENCE_SIZE.y:
		keep_aspect = KEEP_HEIGHT
		fov = fov_tall()
	else:
		keep_aspect = KEEP_WIDTH
		fov = FOV_ACROSS
	_distance_scale = 1.0
	if wide:
		_distance_scale = _scale_to_match(size)
	if for_touch:
		_distance_scale = _scale_for_reach(size)
	_place()


func desk_size() -> Vector2:
	return PHYS.DESK_SIZE_WIDE if wide else PHYS.DESK_SIZE


## The smallest distance scale, from the current one up, at which every edge shot reaches
## TOUCH_REACH power with the finger on screen.
func _scale_for_reach(size: Vector2) -> float:
	var key := [size, wide]
	if not _reach_cache.has(key):
		_reach_cache[key] = _search_reach(size)
	return _reach_cache[key]


func _search_reach(size: Vector2) -> float:
	var start := _distance_scale
	_place()
	if FlickAim.reach_report(self, size, 0.3, 24.0, desk_size()).worst_power >= TOUCH_REACH:
		return start
	var lo := start
	var hi := start * 2.5
	for i in 9:
		var mid := (lo + hi) / 2.0
		_distance_scale = mid
		_place()
		if FlickAim.reach_report(self, size, 0.3, 24.0, desk_size()).worst_power >= TOUCH_REACH:
			hi = mid
		else:
			lo = mid
	return hi


## The smallest distance scale at which the wide desk is no wider or taller on screen than
## the standard desk is from the base distance.
func _scale_to_match(size: Vector2) -> float:
	_distance_scale = 1.0
	_place()
	var target := desk_screen_rect(PHYS.DESK_SIZE).size
	var lo := 1.0
	var hi := 3.0
	for i in 20:
		var mid := (lo + hi) / 2.0
		_distance_scale = mid
		_place()
		var r := desk_screen_rect(PHYS.DESK_SIZE_WIDE).size
		if r.x <= target.x + 0.5 and r.y <= target.y + 0.5:
			hi = mid
		else:
			lo = mid
	return hi


## The screen rectangle covered by a desk top of this size (top face at y = 0).
func desk_screen_rect(desk_size: Vector2) -> Rect2:
	var half := desk_size / 2.0
	var r := Rect2(unproject_position(Vector3(-half.x, 0, -half.y)), Vector2.ZERO)
	for c in [Vector3(half.x, 0, -half.y), Vector3(-half.x, 0, half.y), Vector3(half.x, 0, half.y)]:
		r = r.expand(unproject_position(c))
	return r


## True when the whole desk top, with a small margin, is on screen.
func desk_in_view(desk_size: Vector2) -> bool:
	var size := get_viewport().get_visible_rect().size
	var screen := Rect2(Vector2.ZERO, size).grow_individual(
		-size.x * SCREEN_MARGIN, -size.y * SCREEN_MARGIN, -size.x * SCREEN_MARGIN, -size.y * SCREEN_MARGIN)
	return screen.encloses(desk_screen_rect(desk_size))


## Walk round to the other end of the desk. Returns the tween (null with reduce motion,
## when the camera simply cuts to the other end).
func walk_round() -> Tween:
	if _walk and _walk.is_valid():
		_walk.kill()
	var target := snappedf(yaw_degrees, 180.0) + 180.0
	if Motion.reduce_motion or not is_inside_tree():
		yaw_degrees = fposmod(target, 360.0)
		walk_finished.emit()
		return null
	_walk = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_walk.tween_property(self, "yaw_degrees", target, WALK_TIME)
	_walk.tween_callback(func():
		yaw_degrees = fposmod(target, 360.0)
		walk_finished.emit())
	return _walk


func is_walking() -> bool:
	return _walk != null and _walk.is_valid() and _walk.is_running()


## A small push toward the desk and back, for a knockout. strength 1 is a normal knockout.
## Does nothing with reduce motion.
func knock(strength := 1.0) -> Tween:
	if Motion.reduce_motion or not is_inside_tree():
		return null
	if _knock and _knock.is_valid():
		_knock.kill()
	_knock = create_tween()
	_knock.tween_method(_set_push, _push, PUSH_DISTANCE * clampf(strength, 0.0, 2.0), 0.07) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_knock.tween_method(_set_push, PUSH_DISTANCE * clampf(strength, 0.0, 2.0), 0.0, 0.35) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return _knock


func _set_push(v: float) -> void:
	_push = v
	_place()


func _place() -> void:
	var orbit := Basis(Vector3.UP, deg_to_rad(yaw_degrees))
	var b := orbit * Basis(Vector3.RIGHT, deg_to_rad(PITCH_DEGREES))
	var pos := orbit * (BASE_POSITION * _distance_scale)
	transform = Transform3D(b, pos - b.z * _push)
