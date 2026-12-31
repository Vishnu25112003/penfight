extends RefCounted
## Tests for the pen models (Plan/Art/Pens.md).

var t: SceneTree

const NAMES := {
	&"first_bench": "First Bench", &"needle": "Needle", &"rubber_dada": "Rubber Dada",
	&"top_heavy": "Top Heavy", &"gel_gundu": "Gel Gundu", &"steel_sir": "Steel Sir",
	&"triangle_crown": "Triangle Crown",
}


func _data(id: StringName) -> PenData:
	return load("res://data/pens/%s.tres" % id) as PenData


func _model_aabb(model: Node3D) -> Array:
	var box := AABB()
	var first := true
	var tris := 0
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var b := mi.transform * mi.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
		for i in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(i)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			tris += (idx.size() if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	return [box, tris]


func test_every_pen_has_a_model_and_icon() -> bool:
	for id in NAMES:
		var d := _data(id)
		t.check(d.display_name == NAMES[id], "%s is called %s" % [id, NAMES[id]])
		t.check(d.model != null, "%s has a model" % id)
		t.check(d.icon != null, "%s has a menu picture" % id)
		if d.icon:
			var img := d.icon.get_image()
			t.check(img.get_width() >= 512 and img.detect_alpha() != Image.ALPHA_NONE and img.get_pixel(2, 2).a < 0.05,
				"%s picture is wide with a clear background" % id)
	return true


func test_models_fit_the_physics() -> bool:
	for id in NAMES:
		var d := _data(id)
		var model: Node3D = d.model.instantiate()
		var info := _model_aabb(model)
		var box: AABB = info[0]
		t.check(info[1] < 3000, "%s under 3,000 triangles (%d)" % [id, info[1]])
		t.check(absf(box.size.x - d.length) < 0.02, "%s is %.2f long like its collision (%.3f)" % [id, d.length, box.size.x])
		t.check(absf(box.get_center().x) < 0.02, "%s is centred on its middle" % id)
		# Lying flat: the model's underside meets the desk where the collision shape does.
		var pen := Pen.new()
		pen.data = d
		var rest := pen.rest_height()
		pen.free()
		t.check(absf(-box.position.y - rest) < 0.008, "%s sits on the desk like its collision (%.3f vs %.3f)" % [id, -box.position.y, rest])
		model.free()
	return true


func test_pen_uses_model_band_and_shadow() -> bool:
	var pens := []
	for i in 2:
		var pen: Pen = load("res://match/pen.tscn").instantiate()
		pen.data = _data(&"rubber_dada")
		t.root.add_child(pen)
		pens.append(pen)
	await t.process_frame
	var a: Pen = pens[0]
	t.check(a.get_node_or_null("Model") != null, "pen shows its model")
	var placeholders := a.get_children().filter(func(c): return c is MeshInstance3D and c.name != "Shadow")
	t.check(placeholders.is_empty(), "no placeholder shapes left with a model")
	var shapes := a.get_children().filter(func(c): return c is CollisionShape3D)
	t.check(not shapes.is_empty(), "collision shapes kept")
	a.band_color = Color("#2f9a50")
	var band_ok := false
	for mi: MeshInstance3D in a.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(s) as StandardMaterial3D
			if m and m.resource_name.begins_with("band_") and m.albedo_color.is_equal_approx(Color("#2f9a50")):
				band_ok = true
	t.check(band_ok, "band shows the player's colour")
	var b_band: StandardMaterial3D = null
	for mi: MeshInstance3D in (pens[1] as Pen).find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(s) as StandardMaterial3D
			if m and m.resource_name.begins_with("band_"):
				b_band = m
	t.check(b_band != null and not b_band.albedo_color.is_equal_approx(Color("#2f9a50")), "another pen of the same kind keeps its own band colour")
	var sa := a.get_node_or_null("Shadow") as MeshInstance3D
	var sb := (pens[1] as Pen).get_node_or_null("Shadow") as MeshInstance3D
	t.check(sa != null and sa.mesh.get_surface_count() == 1, "pen has a one-draw shadow")
	t.check(sa != null and sb != null and sa.mesh == sb.mesh, "pens of one kind share their shadow mesh")
	t.check(sa != null and (sa.material_override as ShaderMaterial).shader.resource_path.ends_with("pen_shadow.gdshader"), "shadow uses the flat shadow shader")
	t.check(sa != null and sa.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "pen casts no live shadow")
	for p in pens:
		p.free()
	return true


func test_desk_publishes_its_rect() -> bool:
	var desk: Desk = load("res://room/desk.tscn").instantiate()
	desk.wide = true
	t.root.add_child(desk)
	await t.process_frame
	t.check(desk.shadow_rect.is_equal_approx(Vector4(0, 0, 4.25, 4.0)), "desk tells the pen shadows its edges (%s)" % desk.shadow_rect)
	desk.free()
	return true


## Phones run at the plan's 60 fps. With the auto pacing mode, Swappy dropped a 90 Hz phone
## to 45 fps whenever a frame went past 11.1 ms; mode 0 holds Engine.max_fps.
func test_phones_hold_60_fps() -> bool:
	t.check(ProjectSettings.get_setting("application/run/max_fps.mobile", 0) == 60, "phones are capped at 60 fps")
	t.check(ProjectSettings.get_setting("display/window/frame_pacing/android/swappy_mode", 2) == 0, "frame pacing keeps to the cap")
	return true


func test_players_with_the_same_pen_get_sleeves() -> bool:
	var h: RefCounted = load("res://tests/suites/test_match_desk.gd").new()
	h.set("t", t)
	var m: Dictionary = h._make(3, 0)
	t.check((m.desk as MatchDesk).pens.all(func(p: Pen) -> bool: return not p.sleeved), "different pens: no sleeves")
	m.vp.free()
	for id in PenCollection.all_pens():
		var pen: Pen = load("res://match/pen.tscn").instantiate()
		pen.data = PenCollection.pen_data(id)
		t.root.add_child(pen)
		var shapes := pen.find_children("*", "CollisionShape3D", true, false).size()
		var weight := pen.mass
		pen.sleeved = true
		pen.band_color = Palette.TEAM_RED
		var sleeve := pen.get_node_or_null("Sleeve") as MeshInstance3D
		t.check(sleeve != null and (sleeve.material_override as StandardMaterial3D).albedo_color == Palette.TEAM_RED, "%s: a sleeve in the player's colour" % id)
		t.check(pen.find_children("*", "CollisionShape3D", true, false).size() == shapes and pen.mass == weight, "%s: the sleeve changes nothing in the physics" % id)
		pen.apply_data()
		t.check(pen.find_children("Sleeve*", "MeshInstance3D", true, false).size() == 1, "%s: one sleeve after a rebuild" % id)
		pen.free()
	return true
