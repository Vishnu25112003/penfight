extends RefCounted
## Tests for FlickAim (Plan/Systems/Flick and Aim.md), on a 1080 x 1920 test screen.

const PEN_SCENE := preload("res://match/pen.tscn")
## The physics lab camera.
const LAB_CAMERA := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0.2113, -0.9774), Vector3(0, 0.9774, 0.2113)), Vector3(0, 18.5, 6))

var t: SceneTree  # the test runner, which provides check() and check_eq()

var view: SubViewport
var cam: Camera3D
var aim: FlickAim
var pens: Array[Pen] = []


func _build(size := Vector2i(1080, 1920)) -> void:
	view = SubViewport.new()
	view.size = size
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(view)
	view.add_child(load("res://match/desk_body.tscn").instantiate())
	cam = Camera3D.new()
	cam.fov = 40.0
	# With physics interpolation on, a camera moved by code only updates on the next
	# frame. Off here, so the reach test can move it and measure straight away.
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.add_child(cam)
	cam.transform = LAB_CAMERA
	aim = FlickAim.new()
	aim.camera = cam
	aim.vibration = false
	view.add_child(aim)
	pens.clear()
	for spot in [Vector2(0, 2.2), Vector2(0.3, -1.2)]:
		var pen: Pen = PEN_SCENE.instantiate()
		pen.data = load("res://data/pens/first_bench.tres")
		view.add_child(pen)
		pen.place(spot, 0.0)
		pens.append(pen)
	aim.pens = pens


func _free() -> void:
	view.queue_free()
	await t.process_frame


func _touch(index: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = at
	e.pressed = down
	aim._unhandled_input(e)


func _drag(index: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = index
	e.position = at
	aim._unhandled_input(e)


func _screen(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


## The screen point that pulls `units` away from `from` on the desk, in direction `dir`.
func _pull_to(from: Vector3, dir: Vector3, units: float) -> Vector2:
	return _screen(from + dir.normalized() * units)


func _wait(seconds: float) -> void:
	for i in int(seconds * Engine.physics_ticks_per_second):
		await t.physics_frame


func test_power_follows_pull() -> bool:
	t.check_eq(PenPhysics.power_for_pull(0.0), 0.0, "no pull, no power")
	t.check(absf(PenPhysics.power_for_pull(1.2) - 0.16) < 0.005, "0.8 pen lengths gives the measured 16% power")
	t.check_eq(PenPhysics.power_for_pull(PenPhysics.MAX_PULL), 1.0, "a full pull is full power")
	t.check_eq(PenPhysics.power_for_pull(PenPhysics.MAX_PULL * 2.0), 1.0, "pulling further adds nothing")
	t.check(PenPhysics.power_for_pull(1.0) < PenPhysics.power_for_pull(1.1), "longer pull, harder shot")
	return true


func test_finger_to_desk_point() -> bool:
	_build()
	await t.process_frame
	for p in [Vector3(0, 0.05, 0), Vector3(-2, 0.05, 3), Vector3(2.5, 0.05, -3.8)]:
		var back: Variant = aim.desk_point(_screen(p))
		t.check(back != null and back.distance_to(p) < 0.01, "screen point maps back to the desk at %s" % p)
	await _free()
	return true


func test_pick_has_a_generous_area() -> bool:
	_build()
	await t.process_frame
	var mid := _screen(pens[0].axis_point(0.0))
	t.check(aim.pick(mid).get("pen") == pens[0], "touching the pen picks it")
	t.check(aim.pick(mid + Vector2(0, 90)).get("pen") == pens[0], "90 px below still picks it")
	t.check(aim.pick(mid + Vector2(0, 160)).is_empty(), "160 px away picks nothing")
	aim.active_pen = pens[1]
	t.check(aim.pick(mid).is_empty(), "only your own pen can be picked")
	t.check(aim.pick(_screen(pens[1].axis_point(0.0))).get("pen") == pens[1], "your own pen is picked")
	await _free()
	return true


func test_touch_point_is_where_the_push_goes() -> bool:
	_build()
	await t.process_frame
	var end := aim.pick(_screen(pens[0].axis_point(0.8)))
	t.check(end.point.distance_to(pens[0].axis_point(0.8)) < 0.05, "a touch near the cap end pushes there")
	var mid := aim.pick(_screen(pens[0].axis_point(0.0)) + Vector2(0, 60))
	t.check(mid.point.distance_to(pens[0].axis_point(0.0)) < 0.05, "a touch beside the middle pushes the middle")
	await _free()
	return true


func test_pull_back_and_release_shoots_the_other_way() -> bool:
	_build()
	await t.process_frame
	var shots: Array = []
	aim.flicked.connect(func(p: Pen, point: Vector3, dir: Vector3, pull: float) -> void: shots.append([p, point, dir, pull]))
	var start := pens[0].axis_point(0.0)
	_touch(0, _screen(start), true)
	t.check(aim.aiming, "touching the pen starts aiming")
	_drag(0, _pull_to(start, Vector3(0, 0, 1), 1.0))
	_drag(0, _pull_to(start, Vector3(0, 0, 1), 2.0))
	t.check(absf(aim.pull_vector.length() - 2.0) < 0.05, "pull measured on the desk (%.2f)" % aim.pull_vector.length())
	_touch(0, _pull_to(start, Vector3(0, 0, 1), 2.0), false)
	t.check_eq(shots.size(), 1, "release flicks once")
	if shots.size() == 1:
		t.check(shots[0][2].distance_to(Vector3(0, 0, -1)) < 0.02, "pulled towards the camera, shot away from it")
	await _wait(0.05)
	t.check(pens[0].linear_velocity.z < -1.0, "the pen moves away (%.2f)" % pens[0].linear_velocity.z)
	t.check(not aim.aiming, "aiming ends on release")
	await _free()
	return true


func test_end_touch_turns_the_pen() -> bool:
	_build()
	await t.process_frame
	var start := pens[0].axis_point(0.8)
	_touch(0, _screen(start), true)
	_touch(0, _pull_to(start, Vector3(0, 0, 1), 1.5), false)
	await _wait(0.05)
	t.check(absf(pens[0].angular_velocity.y) > 1.0, "a push near one end turns the pen (%.2f rad/s)" % pens[0].angular_velocity.y)
	await _free()
	return true


func test_power_limit() -> bool:
	_build()
	await t.process_frame
	var start := pens[0].axis_point(0.0)
	_touch(0, _screen(start), true)
	_drag(0, _pull_to(start, Vector3(1, 0, 1), PenPhysics.MAX_PULL + 1.5))
	t.check_eq(aim.power(), 1.0, "pulling past the limit stays at full power")
	aim.cancel()
	await _free()
	return true


func test_cancel_zone() -> bool:
	_build()
	await t.process_frame
	var cancelled := [0]
	var shots := [0]
	aim.aim_cancelled.connect(func() -> void: cancelled[0] += 1)
	aim.flicked.connect(func(_a: Pen, _b: Vector3, _c: Vector3, _d: float) -> void: shots[0] += 1)
	var start := pens[0].axis_point(0.0)
	_touch(0, _screen(start), true)
	_drag(0, _pull_to(start, Vector3(0, 0, 1), 2.0))
	t.check(not aim.is_cancelling(), "a long pull is not cancelling")
	_drag(0, _pull_to(start, Vector3(0, 0, 1), FlickAim.CANCEL_PULL * 0.5))
	t.check(aim.is_cancelling(), "sliding back to the pen shows cancel")
	_touch(0, _pull_to(start, Vector3(0, 0, 1), FlickAim.CANCEL_PULL * 0.5), false)
	t.check_eq(cancelled[0], 1, "letting go there cancels")
	t.check_eq(shots[0], 0, "no shot")
	await _wait(0.1)
	t.check(pens[0].is_still(), "the pen did not move")
	await _free()
	return true


func test_one_finger_only() -> bool:
	_build()
	await t.process_frame
	var start := pens[0].axis_point(0.0)
	_touch(0, _screen(start), true)
	_touch(1, _screen(pens[1].axis_point(0.0)), true)
	t.check(aim.pen == pens[0], "a second finger does not take over")
	_drag(1, _pull_to(start, Vector3(1, 0, 0), 2.0))
	t.check(aim.pull_vector.length() < 0.01, "the second finger's drag is ignored")
	_touch(1, Vector2(10, 10), false)
	t.check(aim.aiming, "lifting the second finger does not end the aim")
	aim.cancel()
	await _free()
	return true


func test_mouse_works_but_touch_made_mouse_is_ignored() -> bool:
	_build()
	await t.process_frame
	var start := pens[0].axis_point(0.0)
	var fake := InputEventMouseButton.new()
	fake.button_index = MOUSE_BUTTON_LEFT
	fake.pressed = true
	fake.position = _screen(start)
	fake.device = InputEvent.DEVICE_ID_EMULATION
	aim._unhandled_input(fake)
	t.check(not aim.aiming, "a mouse click made up from a touch is ignored")
	var real := fake.duplicate() as InputEventMouseButton
	real.device = 0
	aim._unhandled_input(real)
	t.check(aim.aiming, "a real mouse click starts aiming")
	var move := InputEventMouseMotion.new()
	move.position = _pull_to(start, Vector3(0, 0, 1), 1.5)
	aim._unhandled_input(move)
	t.check(absf(aim.pull_vector.length() - 1.5) < 0.05, "mouse drag pulls")
	aim.cancel()
	await _free()
	return true


func test_touches_ignored_while_disabled() -> bool:
	_build()
	await t.process_frame
	aim.enabled = false
	_touch(0, _screen(pens[0].axis_point(0.0)), true)
	t.check(not aim.aiming, "no aiming while pens move")
	await _free()
	return true


func test_vibration_rises_with_power() -> bool:
	_build()
	await t.process_frame
	var start := pens[0].axis_point(0.0)
	_touch(0, _screen(start), true)
	for i in 31:
		_drag(0, _pull_to(start, Vector3(0, 0, 1), PenPhysics.MAX_PULL * i / 30.0))
	t.check_eq(aim.vibration_ticks, 5, "five light ticks on the way to full power")
	for i in 5:
		_drag(0, _pull_to(start, Vector3(0, 0, 1), PenPhysics.MAX_PULL))
	t.check_eq(aim.vibration_ticks, 5, "no more ticks while holding full power")
	aim.cancel()
	await _free()
	return true


func test_same_pull_same_shot() -> bool:
	var ends: Array[Transform3D] = []
	for run in 3:
		_build()
		await t.process_frame
		await _wait(0.1)
		var start := pens[0].axis_point(0.4)
		_touch(0, _screen(start), true)
		_touch(0, _pull_to(start, Vector3(0.2, 0, 1), 2.4), false)
		await _wait(2.5)
		ends.append(pens[1].global_transform)
		ends.append(pens[0].global_transform)
		await _free()
	var same := true
	for i in range(2, ends.size()):
		if ends[i].origin.distance_to(ends[i % 2].origin) > 0.001:
			same = false
	t.check(same, "three identical pulls end with the pens in the same places")
	return true


func test_reach_check() -> bool:
	# A camera far above sees the whole desk small: every edge pen can reach full power.
	_build()
	await t.process_frame
	cam.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2), Vector3(0, 40, 0))
	var far := FlickAim.reach_report(cam, Vector2(1080, 1920))
	t.check_eq(far.worst_power, 1.0, "far camera: full power everywhere")
	# The lab camera fills the screen with the desk, so pens at the far edge cannot
	# be pulled far upward. The Camera page must leave room (see Flick and Aim).
	cam.transform = LAB_CAMERA
	var lab := FlickAim.reach_report(cam, Vector2(1080, 1920))
	t.check(lab.worst_power < 1.0, "lab camera: the check finds the far edge (%.2f)" % lab.worst_power)
	print("REACH lab camera worst power %.2f at %s shooting %s" % [lab.worst_power, lab.where, lab.direction])
	await _free()
	return true
