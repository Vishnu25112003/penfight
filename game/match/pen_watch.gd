class_name PenWatch
extends RefCounted
## Watches pens after a shot. Call step() every physics frame.
## Stopped when either:
## - every pen still in play has been still for STOP_TIME seconds, or
## - no pen in play has moved more than BALANCE_MOVE or turned more than
##   BALANCE_TURN for BALANCE_TIME seconds (a pen rocking on an edge).
## Pens that are out are left out of both checks.

var pens: Array[Pen] = []
var out_pens: Array[Pen] = []
var still_time := 0.0
var calm_time := 0.0

var _anchors: Dictionary[Pen, Transform3D] = {}


func _init(watched: Array[Pen]) -> void:
	pens = watched


func reset() -> void:
	still_time = 0.0
	calm_time = 0.0
	out_pens.clear()
	_anchors.clear()


func step(delta: float) -> void:
	var all_still := true
	var all_calm := true
	for pen in pens:
		if pen in out_pens:
			continue
		if pen.is_out():
			out_pens.append(pen)
			continue
		if not pen.is_still():
			all_still = false
		if not _anchors.has(pen) or _moved_from(pen, _anchors[pen]):
			all_calm = false
	still_time = still_time + delta if all_still else 0.0
	if all_calm:
		calm_time += delta
	else:
		calm_time = 0.0
		for pen in pens_in_play():
			_anchors[pen] = pen.global_transform


func is_stopped() -> bool:
	return still_time >= PenPhysics.STOP_TIME or calm_time >= PenPhysics.BALANCE_TIME


func pens_in_play() -> Array[Pen]:
	return pens.filter(func(p: Pen) -> bool: return not p in out_pens)


static func _moved_from(pen: Pen, anchor: Transform3D) -> bool:
	var now := pen.global_transform
	if now.origin.distance_to(anchor.origin) > PenPhysics.BALANCE_MOVE:
		return true
	return now.basis.get_rotation_quaternion().angle_to(anchor.basis.get_rotation_quaternion()) > PenPhysics.BALANCE_TURN
