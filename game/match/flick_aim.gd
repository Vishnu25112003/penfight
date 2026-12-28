class_name FlickAim
extends Node2D
## Touch your pen, pull back, release (Plan/Systems/Flick and Aim.md).
## Put it under a CanvasLayer above the 3D view and give it the camera and the pens.
## It draws the dashed pull line, vibrates lightly as power rises and pushes the pen.
## Touch and mouse both work; mouse events that Godot makes up from touches are ignored.

signal aim_started(pen: Pen)
signal aim_changed(pull: float, power: float, cancelling: bool)
signal aim_cancelled()
signal flicked(pen: Pen, point: Vector3, direction: Vector3, pull: float)

## Touches within this many pixels (in the 1080-wide layout) of a pen pick it.
## 110 px is about 1 cm on a phone, more than the 48 dp minimum touch target.
const PICK_RADIUS_PX := 110.0
## Let go with less pull than this (in units, on the desk) to cancel.
const CANCEL_PULL := 0.3
## Vibration ticks at these power levels.
const VIBRATE_STEPS: Array[float] = [0.2, 0.4, 0.6, 0.8, 1.0]

const LINE_COLOR := Color(1, 1, 1, 0.95)
const LINE_FULL_COLOR := Color(1.0, 0.85, 0.8, 1.0)
const LINE_CANCEL_COLOR := Color(1, 1, 1, 0.35)
const LINE_WIDTH := 6.0
const DASH := 16.0

@export var camera: Camera3D
## Pens that may be picked. If active_pen is set, only that pen can be picked.
var pens: Array[Pen] = []
var active_pen: Pen = null
## Off while pens move, so touches are ignored.
@export var enabled := true
@export var vibration := true
## Push the pen on release. Turn off to apply the flick yourself from `flicked`.
@export var auto_apply := true

var aiming := false
var pen: Pen = null
var start_point := Vector3.ZERO           # where the pen was touched, on its axis
var pull_vector := Vector3.ZERO           # finger minus start, on the desk
var vibration_ticks := 0                  # counted for tests

var _pointer := -99                       # touch index, or -1 for the mouse
var _last_step := 0


func _ready() -> void:
	set_process_unhandled_input(true)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _pointer == -99:
				_begin(event.index, event.position)
		elif event.index == _pointer:
			_end(event.position)
	elif event is InputEventScreenDrag:
		if event.index == _pointer:
			_move(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if event.pressed:
			if _pointer == -99:
				_begin(-1, event.position)
		elif _pointer == -1:
			_end(event.position)
	elif event is InputEventMouseMotion and _pointer == -1:
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			_move(event.position)


## Stops an aim without flicking (for example when the game is paused).
func cancel() -> void:
	if aiming:
		_reset()
		aim_cancelled.emit()


func power() -> float:
	return PenPhysics.power_for_pull(pull_vector.length())


func is_cancelling() -> bool:
	return pull_vector.length() < CANCEL_PULL


# --- Picking and pulling ----------------------------------------------------

func _begin(pointer: int, screen: Vector2) -> void:
	if not enabled or camera == null:
		return
	var picked := pick(screen)
	if picked.is_empty():
		return
	_pointer = pointer
	pen = picked.pen
	start_point = picked.point
	pull_vector = Vector3.ZERO
	_last_step = 0
	aiming = true
	get_viewport().set_input_as_handled()
	aim_started.emit(pen)
	queue_redraw()


func _move(screen: Vector2) -> void:
	if not aiming:
		return
	var p: Variant = desk_point(screen)
	if p != null:
		pull_vector = _flat(p - start_point)
	_vibrate_for(power())
	aim_changed.emit(pull_vector.length(), power(), is_cancelling())
	queue_redraw()


func _end(screen: Vector2) -> void:
	if not aiming:
		return
	_move(screen)
	var cancelling := is_cancelling()
	var the_pen := pen
	var point := start_point
	var pull := pull_vector.length()
	var direction := -pull_vector.normalized()
	_reset()
	if cancelling or not is_instance_valid(the_pen):
		aim_cancelled.emit()
		return
	if auto_apply:
		apply_flick(the_pen, point, direction, pull)
	flicked.emit(the_pen, point, direction, pull)


## The push a pull gives. Same pull, same pen, same spot: same shot.
static func apply_flick(target: Pen, point: Vector3, direction: Vector3, pull: float) -> void:
	target.flick(point, direction * PenPhysics.impulse_for_pull(pull, target.data.mass))


## Finds the pen under a touch. Returns {pen, point} or {} if none is close enough.
## The point is the nearest spot on the pen's axis, so a touch near one end turns the pen.
func pick(screen: Vector2) -> Dictionary:
	var best := {}
	var best_d := PICK_RADIUS_PX
	for p in pens:
		if not is_instance_valid(p) or p.is_out():
			continue
		if active_pen != null and p != active_pen:
			continue
		var a := camera.unproject_position(p.axis_point(-1.0))
		var b := camera.unproject_position(p.axis_point(1.0))
		var on_line := Geometry2D.get_closest_point_to_segment(screen, a, b)
		var d := screen.distance_to(on_line)
		if d <= best_d:
			best_d = d
			var t := 0.0 if a.is_equal_approx(b) else clampf((on_line - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			best = {pen = p, point = p.axis_point(t * 2.0 - 1.0)}
	return best


## The point on the desk (at pen height) under a screen position, or null.
func desk_point(screen: Vector2) -> Variant:
	var plane := Plane(Vector3.UP, PenPhysics.DESK_TOP_Y + 0.05)
	return plane.intersects_ray(camera.project_ray_origin(screen), camera.project_ray_normal(screen))


func _vibrate_for(p: float) -> void:
	var step := 0
	for i in VIBRATE_STEPS.size():
		if p >= VIBRATE_STEPS[i] - 0.0001:
			step = i + 1
	if step > _last_step:
		vibration_ticks += 1
		if vibration and Settings.is_on(&"vibration"):
			Input.vibrate_handheld(10 + 6 * step, 0.2 + 0.15 * step)
	_last_step = step


func _reset() -> void:
	aiming = false
	pen = null
	_pointer = -99
	pull_vector = Vector3.ZERO
	queue_redraw()


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


# --- Drawing ----------------------------------------------------------------

func _draw() -> void:
	if not aiming or camera == null:
		return
	var from := camera.unproject_position(start_point)
	var length := minf(pull_vector.length(), PenPhysics.MAX_PULL)
	var to := camera.unproject_position(start_point + pull_vector.normalized() * length) if length > 0.0 else from
	if is_cancelling():
		# Cancel zone: a faint ring around the touch point and a faint line.
		var ring := camera.unproject_position(start_point + Vector3(CANCEL_PULL, 0, 0)).distance_to(from)
		draw_arc(from, ring, 0.0, TAU, 40, LINE_CANCEL_COLOR, 3.0, true)
		draw_dashed_line(from, to, LINE_CANCEL_COLOR, LINE_WIDTH, DASH, true, true)
		return
	var full := pull_vector.length() >= PenPhysics.MAX_PULL
	draw_dashed_line(from, to, LINE_FULL_COLOR if full else LINE_COLOR, LINE_WIDTH * (1.4 if full else 1.0), DASH, true, true)
	draw_circle(to, LINE_WIDTH * (2.2 if full else 1.4), LINE_FULL_COLOR if full else LINE_COLOR)


# --- Reach check (used by tests and the Camera page) -------------------------

## For a camera showing the desk on a screen of `screen_size`, finds the lowest
## power a pen can still reach when it lies near the desk edges and is pulled in
## any of 16 directions with the finger kept `margin` pixels inside the screen.
## Returns {worst_power, where, direction}.
static func reach_report(cam: Camera3D, screen_size: Vector2, inset := 0.3, margin := 24.0,
		desk_size := PenPhysics.DESK_SIZE) -> Dictionary:
	var half := desk_size * 0.5 - Vector2(inset, inset)
	var rect := Rect2(Vector2(margin, margin), screen_size - Vector2(margin, margin) * 2.0)
	var worst := {worst_power = 1.0, where = Vector3.ZERO, direction = Vector3.ZERO}
	var spots: Array[Vector3] = []
	for i in 9:
		var f := -1.0 + i * 0.25
		spots.append(Vector3(f * half.x, 0.05, -half.y))
		spots.append(Vector3(f * half.x, 0.05, half.y))
		spots.append(Vector3(-half.x, 0.05, f * half.y))
		spots.append(Vector3(half.x, 0.05, f * half.y))
	for spot in spots:
		for k in 16:
			var dir := Vector3(cos(TAU * k / 16.0), 0, sin(TAU * k / 16.0))
			var reach := 0.0
			var step := PenPhysics.MAX_PULL / 60.0
			while reach < PenPhysics.MAX_PULL:
				var next := reach + step
				var p := spot + dir * next
				if cam.is_position_behind(p) or not rect.has_point(cam.unproject_position(p)):
					break
				reach = next
			var pw := PenPhysics.power_for_pull(minf(reach, PenPhysics.MAX_PULL))
			if pw < worst.worst_power:
				worst = {worst_power = pw, where = spot, direction = -dir}
	return worst
