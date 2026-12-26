extends RefCounted
## Tests for the Classroom (Plan/Art/Classroom.md).

var t: SceneTree

## Desk top corners in the reference picture "empty desk.jpg" (1039 x 914).
const REF_SIZE := Vector2i(1039, 914)
const REF_CORNERS := {
	Vector3(-2.75, 0, -4): Vector2(352, 291), Vector3(2.75, 0, -4): Vector2(688, 291),
	Vector3(-2.75, 0, 4): Vector2(267, 826), Vector3(2.75, 0, 4): Vector2(773, 826),
}


func _room_in_view(size: Vector2i) -> Array:
	var vp := SubViewport.new()
	vp.size = size
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(vp)
	var room: Node3D = load("res://room/classroom.tscn").instantiate()
	vp.add_child(room)
	return [vp, room]


func test_room_loads_and_budget() -> bool:
	var pair := _room_in_view(REF_SIZE)
	var vp: SubViewport = pair[0]
	var room: Node3D = pair[1]
	await t.process_frame
	var tris := 0
	var meshes := 0
	for n in room.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (n as MeshInstance3D).mesh
		if mesh is ArrayMesh:
			meshes += 1
			for s in mesh.get_surface_count():
				var arr := mesh.surface_get_arrays(s)
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
				tris += (idx.size() if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	t.check(meshes >= 9 and meshes <= 16, "room is joined into a few objects (%d meshes)" % meshes)
	t.check(tris > 1000 and tris < 60000, "room under 60,000 triangles (%d)" % tris)
	for name in ["floor", "wall", "chalkboard", "bag_blue", "bag_red", "desk_left_1", "desk_left_2", "desk_right_1", "desk_right_2"]:
		t.check(room.find_child(name, true, false) != null, "room has %s" % name)
	# AO is baked on UV2 and was wired up at import.
	var floor := room.find_child("floor", true, false) as MeshInstance3D
	var fm := floor.mesh.surface_get_material(0) as StandardMaterial3D
	t.check(fm != null and fm.ao_enabled and fm.ao_on_uv2 and fm.ao_texture != null, "floor uses baked AO on UV2")
	t.check(fm != null and fm.albedo_texture != null, "floor has its tile texture")
	var sun := room.get_node("Sun") as DirectionalLight3D
	t.check(sun.shadow_enabled, "sun casts shadows")
	var dir := -sun.global_transform.basis.z
	var want := Vector3(4.85, -7.5, -2.1).normalized()
	t.check(dir.angle_to(want) < 0.02, "sun comes from the left like the reference (%.3f rad off)" % dir.angle_to(want))
	vp.free()
	return true


func test_camera_matches_reference() -> bool:
	var pair := _room_in_view(REF_SIZE)
	var vp: SubViewport = pair[0]
	var room: Node3D = pair[1]
	await t.process_frame
	var cam := room.get_node("Camera") as Camera3D
	var worst := 0.0
	for p: Vector3 in REF_CORNERS:
		worst = maxf(worst, cam.unproject_position(p).distance_to(REF_CORNERS[p]))
	t.check(worst < 3.0, "desk corners land on the reference picture (worst %.1f px)" % worst)
	vp.free()
	return true


func test_chalkboard_text() -> bool:
	var pair := _room_in_view(REF_SIZE)
	var vp: SubViewport = pair[0]
	var room: Node3D = pair[1]
	await t.process_frame
	var board := room.get_node("Chalkboard") as Chalkboard
	var texts := board.find_children("*", "Label3D", true, false).map(func(l: Label3D) -> String: return l.text)
	var d := Time.get_date_dict_from_system()
	t.check(texts.has("Date : %d / %d" % [d.day, d.month]), "board shows today's date")
	t.check(texts.has("Thought for the day :"), "board has a thought for the day")
	board.set_score(2, 1, "Ravi")
	texts = board.find_children("*", "Label3D", true, false).map(func(l: Label3D) -> String: return l.text)
	t.check(texts.has("you   2") and texts.has("Ravi    1"), "score shows on the board")
	# All text sits on the slate.
	var slate := Rect2(-6.3, -5.4, 12.6, 5.6)
	var off := []
	for l in board.find_children("*", "Label3D", true, false):
		if not slate.has_point(Vector2(l.position.x, l.position.y)):
			off.append(l.text)
	t.check(off.is_empty(), "board text starts on the slate %s" % [off])
	vp.free()
	return true
