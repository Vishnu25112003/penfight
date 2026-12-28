extends RefCounted
## Tests for the pen box model (Plan/Art/Pen Box Model.md).

var t: SceneTree


func _make() -> PenBoxModel:
	var box: PenBoxModel = load("res://room/pen_box/pen_box.tscn").instantiate()
	t.root.add_child(box)
	return box


func test_parts_and_materials() -> bool:
	var box := _make()
	await t.process_frame
	t.check(box.lid != null, "the lid is its own part")
	t.check_eq(box.slot_count(), 7, "seven slots, one per pen")
	var names := {}
	var tris := 0
	for n in box.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var m := mi.get_surface_override_material(0) as StandardMaterial3D
		t.check(m != null, "%s has our material" % mi.name)
		names[String(mi.name)] = m
		for s in mi.mesh.get_surface_count():
			tris += mi.mesh.surface_get_array_index_len(s) / 3
	for part in ["Base", "Lid", "Foam", "LidLogo"]:
		t.check(names.has(part), "has %s" % part)
	t.check_eq(names["Base"].albedo_texture.resource_path, "res://room/pen_box/tin_base_color.png", "the base wears its baked paint")
	t.check_eq(names["LidLogo"].albedo_texture.resource_path, PenBoxModel.LOGO, "the lid print is the separate logo file")
	t.check(names["LidLogo"].transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "the print shows the tin through it")
	t.check(tris < 15000, "small enough for a phone (%d triangles)" % tris)
	box.free()
	return true


func test_pens_fit_the_slots() -> bool:
	var box := _make()
	await t.process_frame
	var last_z := -INF
	for i in box.slot_count():
		var s := box.slot_transform(i).origin
		t.check(absf(s.x) < 0.05 and absf(s.z) < 0.8 and s.y > 0.1 and s.y < 0.24, "slot %d is inside the base: %s" % [i + 1, s])
		if i > 0:
			t.check(s.z - last_z >= 0.18, "slots %d and %d leave room for the thickest pen" % [i, i + 1])
		last_z = s.z
	var dir := DirAccess.open("res://data/pens")
	for f in dir.get_files():
		if f.ends_with(".tres"):
			var pen := load("res://data/pens/" + f) as PenData
			t.check(pen.length <= 1.75, "%s fits a slot's length" % pen.id)
			t.check(maxf(pen.radius, pen.cap_radius) <= 0.085, "%s fits a slot's width" % pen.id)
	box.free()
	return true


func test_lid_opens_and_closes() -> bool:
	var box := _make()
	await t.process_frame
	t.check_eq(box.lid.rotation.x, 0.0, "starts shut")
	var got := []
	box.opened.connect(func() -> void: got.append("opened"))
	box.closed.connect(func() -> void: got.append("closed"))
	box.open()
	var t0 := Time.get_ticks_msec()
	await t.create_timer(PenBoxModel.OPEN_TIME * 0.5).timeout
	t.check(box.open_amount > 0.1 and box.open_amount < 0.9 and box.is_moving(), "halfway open after half the time (%.2f)" % box.open_amount)
	while not box.is_open() and Time.get_ticks_msec() - t0 < 3000:
		await t.process_frame
	await t.process_frame
	t.check(box.is_open(), "opens fully")
	t.check(absf(box.lid.rotation.x + PI) < 0.001, "the lid lies flat behind the base")
	var logo := box.lid.find_child("LidLogo", true, false) as Node3D
	t.check(logo.global_basis.y.y < -0.99 or (logo as MeshInstance3D).get_aabb().size.y < 0.001, "the print lies flat")
	box.close()
	t0 = Time.get_ticks_msec()
	while box.open_amount > 0.0 and Time.get_ticks_msec() - t0 < 3000:
		await t.process_frame
	await t.process_frame
	t.check_eq(box.lid.rotation.x, 0.0, "shuts again")
	t.check_eq(got, ["opened", "closed"], "tells when it has opened and closed")
	box.free()
	return true


func test_reduce_motion_opens_at_once() -> bool:
	var box := _make()
	await t.process_frame
	Motion.reduce_motion = true
	box.open()
	t.check(box.is_open() and not box.is_moving(), "with reduce motion the lid opens at once")
	Motion.reduce_motion = false
	box.free()
	return true


func test_pictures() -> bool:
	var logo := load(PenBoxModel.LOGO) as Texture2D
	t.check_eq(Vector2i(logo.get_size()), Vector2i(1024, 704), "the lid print keeps its shape for a swap")
	var closed := load("res://room/pen_box/pen_box_closed.png") as Texture2D
	t.check(closed != null and closed.get_width() == 512, "the small closed tin for the home screen")
	var img := closed.get_image()
	if img.is_compressed():
		img.decompress()
	t.check(img.get_pixel(2, 2).a < 0.05 and img.get_pixel(256, 256).a > 0.95, "the closed tin is cut out (see-through around it)")
	return true
