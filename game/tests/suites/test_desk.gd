extends RefCounted
## Tests for the Desk (Plan/Art/Desk.md).

var t: SceneTree

const PEN_SCENE := preload("res://match/pen.tscn")


func _desk(wide: bool, marks := 1) -> Desk:
	var d: Desk = load("res://room/desk.tscn").instantiate()
	d.wide = wide
	d.marks = marks
	t.root.add_child(d)
	return d


func _top_aabb(d: Desk) -> AABB:
	for n in d.find_children("*", "MeshInstance3D", true, false):
		if String(n.name).ends_with("_top"):
			var mi := n as MeshInstance3D
			return mi.global_transform * mi.get_aabb()
	return AABB()


func test_visible_top_matches_collision() -> bool:
	for wide in [false, true]:
		var d := _desk(wide)
		await t.physics_frame
		var want: Vector2 = PenPhysics.DESK_SIZE_WIDE if wide else PenPhysics.DESK_SIZE
		var a := _top_aabb(d)
		var tag := "wide" if wide else "standard"
		t.check(a.size != Vector3.ZERO, "%s desk has a top mesh" % tag)
		t.check(absf(a.size.x - want.x) < 0.002 and absf(a.size.z - want.y) < 0.002, "%s visible top is %s (%s)" % [tag, want, Vector2(a.size.x, a.size.z)])
		t.check(absf(a.end.y - PenPhysics.DESK_TOP_Y) < 0.002, "%s visible top surface at y 0 (%.4f)" % [tag, a.end.y])
		t.check(absf(a.get_center().x) < 0.002 and absf(a.get_center().z) < 0.002, "%s top is centred" % tag)
		var shape := d.get_node("Body/Shape") as CollisionShape3D
		var box := shape.shape as BoxShape3D
		t.check(is_equal_approx(box.size.x, want.x) and is_equal_approx(box.size.z, want.y), "%s collision box matches" % tag)
		t.check(is_equal_approx(shape.global_position.y + box.size.y / 2, PenPhysics.DESK_TOP_Y), "%s collision top at y 0" % tag)
		t.check((d.get_node("Body") as StaticBody3D).collision_layer == PenPhysics.LAYER_DESK, "%s desk on the desk layer" % tag)
		d.free()
	return true


func test_marks_layer() -> bool:
	var d := _desk(false, 1)
	await t.process_frame
	var top: MeshInstance3D = d.find_children("*_top", "MeshInstance3D", true, false)[0]
	var m: StandardMaterial3D = null
	for i in top.mesh.get_surface_count():
		var o := top.get_surface_override_material(i) as StandardMaterial3D
		if o and o.resource_name == "desk_wood":
			m = o
	t.check(m.detail_enabled and m.detail_albedo != null, "marks shown as a detail layer")
	t.check(m.detail_uv_layer == BaseMaterial3D.DETAIL_UV_2, "marks use UV2")
	t.check(m.albedo_texture != null and m.normal_texture != null and m.roughness_texture != null, "wood has colour, normal and roughness")
	var first := m.detail_albedo
	d.marks = 2
	t.check(m.detail_albedo != first, "another layout swaps the marks")
	d.marks = 0
	t.check(not m.detail_enabled, "marks 0 is a clean desk")
	# Two desks do not share one material, so their marks can differ.
	var d2 := _desk(false, 1)
	await t.process_frame
	var top2: MeshInstance3D = d2.find_children("*_top", "MeshInstance3D", true, false)[0]
	var others := []
	for i in top2.mesh.get_surface_count():
		others.append(top2.get_surface_override_material(i))
	t.check(not others.has(m), "each desk has its own top material")
	var casters := d.find_children("*", "MeshInstance3D", true, false).filter(
		func(mi): return mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	t.check(casters.is_empty(), "desk casts no live shadow (its floor shadow is baked)")
	var img := (load("res://room/desk/marks_standard_1.png") as Texture2D).get_image()
	t.check(img.get_pixel(0, 0).a < 0.01, "marks image is clear at its corner (used by the sides)")
	d.free()
	d2.free()
	return true


func test_pen_falls_at_visible_edge() -> bool:
	for wide in [false, true]:
		var d := _desk(wide)
		var floor := StaticBody3D.new()
		floor.collision_layer = PenPhysics.LAYER_FLOOR
		var fs := CollisionShape3D.new()
		fs.shape = BoxShape3D.new()
		(fs.shape as BoxShape3D).size = Vector3(60, 1, 60)
		fs.position.y = PenPhysics.FLOOR_Y - 0.5
		floor.add_child(fs)
		t.root.add_child(floor)
		await t.physics_frame
		var edge := _top_aabb(d).end.x
		var tag := "wide" if wide else "standard"
		for offset in [-0.06, 0.06]:
			var pen: Pen = PEN_SCENE.instantiate()
			pen.data = load("res://data/pens/first_bench.tres")
			t.root.add_child(pen)
			# Pen across the edge; its balance point 6 mm inside or outside the drawn edge.
			pen.place(Vector2(edge + offset - pen.center_of_mass.x, 0), 0.0)
			for i in int(1.5 * Engine.physics_ticks_per_second):
				await t.physics_frame
			if offset < 0:
				t.check(not pen.is_out(), "%s: balance point 6 mm inside the drawn edge stays on" % tag)
			else:
				t.check(pen.is_out(), "%s: balance point 6 mm past the drawn edge falls" % tag)
			pen.free()
		floor.free()
		d.free()
	return true


func test_desk_budget() -> bool:
	for wide in [false, true]:
		var d := _desk(wide)
		await t.process_frame
		var tris := 0
		var surfaces := 0
		for n in d.find_children("*", "MeshInstance3D", true, false):
			var mesh: Mesh = (n as MeshInstance3D).mesh
			for s in mesh.get_surface_count():
				surfaces += 1
				tris += (mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		t.check(tris < 3000, "desk is light (%d triangles)" % tris)
		t.check(surfaces <= 4, "desk draws in at most 4 parts (%d)" % surfaces)
		d.free()
	return true
