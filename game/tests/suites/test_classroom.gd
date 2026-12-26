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
	for name in ["floor", "wall", "chalkboard", "bag_blue", "bag_red", "desk_left_1", "desk_left_2", "desk_right_1", "desk_right_2", "room_walls"]:
		t.check(room.find_child(name, true, false) != null, "room has %s" % name)
	# Light and shadow are baked on UV2 and wired up at import; the room casts no live shadow.
	var floor := room.find_child("floor", true, false) as MeshInstance3D
	var fm := floor.get_active_material(0) as ShaderMaterial
	t.check(fm != null and fm.shader != null and fm.shader.resource_path.ends_with("room_baked.gdshader"), "floor uses the baked-light shader")
	t.check(fm != null and fm.get_shader_parameter("albedo_texture") != null, "floor has its tile texture")
	var lm: Texture2D = fm.get_shader_parameter("lightmap") if fm else null
	t.check(lm != null and lm.resource_path.ends_with("light_floor.png"), "floor uses the standard-desk lightmap")
	var casters := 0
	for n in room.find_children("*", "MeshInstance3D", true, false):
		if (n as MeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			casters += 1
	t.check(casters == 0, "no room mesh casts a live shadow (%d do)" % casters)
	room.wide_desk = true
	lm = (floor.get_active_material(0) as ShaderMaterial).get_shader_parameter("lightmap")
	t.check(lm != null and lm.resource_path.ends_with("light_floor_wide.png"), "wide desk swaps the floor lightmap")
	room.wide_desk = false
	var sun := room.get_node("Sun") as DirectionalLight3D
	t.check(not sun.shadow_enabled, "sun has no live shadows (baked; they halve the phone's frame rate)")
	var dir := -sun.global_transform.basis.z
	var gdir: Vector3 = room.light_values.get(&"room_sun_dir", Vector3.ZERO)
	t.check(gdir.is_equal_approx(-dir.normalized()), "room shader gets the Sun's direction")
	t.check(room.light_values.has(&"room_sun_color") and room.light_values.has(&"room_ambient"), "room shader gets the sun colour and ambient")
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
