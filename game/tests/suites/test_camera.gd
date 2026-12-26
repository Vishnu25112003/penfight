extends RefCounted
## Tests for the match camera (Plan/Systems/Camera.md).

var t: SceneTree

const SHAPES := [Vector2i(1039, 914), Vector2i(1080, 1920), Vector2i(1080, 2340),
	Vector2i(1536, 2048), Vector2i(1920, 1080), Vector2i(2340, 1080), Vector2i(720, 1600)]


func _camera(size: Vector2i, wide := false, touch := false) -> Array:
	var vp := SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(vp)
	var room: Node3D = load("res://room/classroom.tscn").instantiate()
	vp.add_child(room)
	var cam := room.get_node("Camera") as DeskCamera
	cam.for_touch = touch
	cam.wide = wide
	return [vp, cam]


func test_reference_framing_kept() -> bool:
	var pair := _camera(Vector2i(1039, 914))
	var cam: DeskCamera = pair[1]
	await t.process_frame
	t.check(cam.global_position.is_equal_approx(DeskCamera.BASE_POSITION), "camera stands where the reference was fitted")
	t.check(absf(cam.fov - DeskCamera.fov_tall()) < 0.01 or absf(cam.fov - DeskCamera.FOV_ACROSS) < 0.01, "reference field of view")
	t.check(absf(DeskCamera.fov_tall() - 60.29) < 0.05, "tall field of view matches the reference (%.2f)" % DeskCamera.fov_tall())
	pair[0].free()
	return true


func test_desk_visible_on_every_shape() -> bool:
	for wide in [false, true]:
		for touch in [false, true]:
			for size in SHAPES:
				var pair := _camera(size, wide, touch)
				var cam: DeskCamera = pair[1]
				await t.process_frame
				t.check(cam.desk_in_view(cam.desk_size()), "%s desk fully on screen at %s (touch %s)" % ["wide" if wide else "standard", size, touch])
				pair[0].free()
	return true


func test_portrait_keeps_desk_width() -> bool:
	# Taller screens keep the width: the desk is the same share of the width on every phone.
	var shares := []
	for size in [Vector2i(1080, 1920), Vector2i(1080, 2340), Vector2i(720, 1600)]:
		var pair := _camera(size)
		var cam: DeskCamera = pair[1]
		await t.process_frame
		shares.append(cam.desk_screen_rect(cam.desk_size()).size.x / size.x)
		pair[0].free()
	t.check(absf(shares[0] - shares[1]) < 0.01 and absf(shares[0] - shares[2]) < 0.01, "desk is the same share of the width on 9:16, 9:19.5 and 9:20 (%s)" % [shares])
	t.check(shares[0] > 0.45 and shares[0] < 0.52, "desk about half the width in portrait (%.0f%%)" % (shares[0] * 100))
	return true


func test_touch_reach() -> bool:
	for wide in [false, true]:
		for size in SHAPES:
			var pair := _camera(size, wide, true)
			var cam: DeskCamera = pair[1]
			await t.process_frame
			var rep := FlickAim.reach_report(cam, Vector2(size), 0.3, 24.0, cam.desk_size())
			t.check(rep.worst_power >= DeskCamera.TOUCH_REACH - 0.005, "touch: every edge shot reaches %d%% at %s on the %s desk (%.0f%%)" % [DeskCamera.TOUCH_REACH * 100, size, "wide" if wide else "standard", rep.worst_power * 100])
			pair[0].free()
	return true


func test_wide_desk_same_share() -> bool:
	var pair := _camera(Vector2i(1080, 1920))
	var cam: DeskCamera = pair[1]
	await t.process_frame
	var std := cam.desk_screen_rect(cam.desk_size()).size
	cam.wide = true
	var wide := cam.desk_screen_rect(cam.desk_size()).size
	t.check(wide.x <= std.x + 1.0 and wide.x > std.x * 0.97, "wide desk fills the same width as the standard desk (%.0f vs %.0f px)" % [wide.x, std.x])
	t.check(cam.global_position.y > DeskCamera.BASE_POSITION.y, "camera backs off for the wide desk")
	cam.wide = false
	t.check(cam.global_position.is_equal_approx(DeskCamera.BASE_POSITION), "and comes back for the standard desk")
	pair[0].free()
	return true


func test_walk_round() -> bool:
	var pair := _camera(Vector2i(1080, 1920))
	var cam: DeskCamera = pair[1]
	await t.process_frame
	var start := cam.global_position
	var tw := cam.walk_round()
	t.check(tw != null and cam.is_walking(), "walk-round starts a smooth move")
	await t.create_timer(DeskCamera.WALK_TIME * 0.5).timeout
	t.check(cam.desk_in_view(cam.desk_size()), "desk stays in view halfway round")
	var mid_dist := Vector2(cam.global_position.x, cam.global_position.z).length()
	t.check(absf(mid_dist - Vector2(start.x, start.z).length()) < 0.01, "camera keeps its distance while walking")
	await cam.walk_finished
	t.check(absf(cam.yaw_degrees - 180.0) < 0.01, "ends at the far end")
	t.check(cam.global_position.is_equal_approx(Vector3(-start.x, start.y, -start.z)), "stands opposite where it started")
	var look := -cam.global_transform.basis.z
	t.check(look.z > 0.4, "looks back toward the chalkboard end from the far end")
	cam.walk_round()
	await cam.walk_finished
	t.check(absf(cam.yaw_degrees) < 0.01 and cam.global_position.is_equal_approx(start), "a second walk comes back to the start")
	await t.process_frame   # not while walk_finished is still being sent
	pair[0].free()
	return true


func test_reduce_motion() -> bool:
	var pair := _camera(Vector2i(1080, 1920))
	var cam: DeskCamera = pair[1]
	await t.process_frame
	Motion.reduce_motion = true
	var tw := cam.walk_round()
	t.check(tw == null and absf(cam.yaw_degrees - 180.0) < 0.01, "reduce motion: walk-round cuts straight to the far end")
	t.check(cam.knock() == null, "reduce motion: no knockout push")
	Motion.reduce_motion = false
	pair[0].free()
	return true


func test_knock_push_returns() -> bool:
	var pair := _camera(Vector2i(1080, 1920))
	var cam: DeskCamera = pair[1]
	await t.process_frame
	var rest := cam.global_position
	cam.knock()
	await t.create_timer(0.07).timeout
	var moved := cam.global_position.distance_to(rest)
	t.check(moved > 0.2 and moved <= DeskCamera.PUSH_DISTANCE + 0.01, "knockout pushes the camera a little (%.2f units)" % moved)
	t.check((cam.global_position - rest).dot(-cam.global_transform.basis.z) > 0, "toward the desk")
	await t.create_timer(0.45).timeout
	t.check(cam.global_position.is_equal_approx(rest), "and comes back to rest")
	pair[0].free()
	return true
