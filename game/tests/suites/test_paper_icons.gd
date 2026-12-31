extends RefCounted
## Tests for Paper and Icons (Plan/Art/Paper and Icons.md).

var t: SceneTree


func test_logo_in_one_place() -> bool:
	for path in ["res://screens/home_screen.gd", "res://room/chalkboard.gd", "res://ui/gallery.gd"]:
		var src := FileAccess.get_file_as_string(path)
		t.check(not src.contains("\"PEN FIGHTERS\""), "%s takes the name from Logo" % path.get_file())
	var logo := Logo.new()
	t.root.add_child(logo)
	var art := logo.get_node_or_null("Picture") as TextureRect
	t.check(art != null and art.texture.resource_path == Logo.PICTURE, "the logo picture")
	if art:
		t.check_eq(art.accessibility_name, "PEN FIGHTERS", "screen readers say the name")
		var shape := art.custom_minimum_size.x / art.custom_minimum_size.y
		t.check(absf(shape - float(art.texture.get_width()) / art.texture.get_height()) < 0.02, "not squashed")
	logo.free()
	return true


func test_every_icon_draws() -> bool:
	var vp := SubViewport.new()
	vp.size = Vector2i(1400, 200)
	t.root.add_child(vp)
	var row := HBoxContainer.new()
	vp.add_child(row)
	for k in Icons.Kind.values():
		var v := IconView.new()
		v.kind = k
		row.add_child(v)
	row.add_child(Tape.new())
	await t.process_frame
	await t.process_frame
	t.check_eq(row.get_child_count(), Icons.Kind.size() + 1, "every icon and the tape draw without errors")
	vp.free()
	return true


func test_tape_stretches() -> bool:
	for sz in [Vector2(80, 30), Vector2(400, 60)]:
		var pts := Tape.outline(sz, 3)
		var r := Rect2(pts[0], Vector2.ZERO)
		for p in pts:
			r = r.expand(p)
		t.check(r.size.distance_to(sz) < 1.0, "tape fills %s" % sz)
	var a := TornPaper.sheet(Rect2(0, 0, 300, 200), 20, 4)
	var b := TornPaper.sheet(Rect2(0, 0, 1200, 900), 20, 4)
	t.check(b.size() > a.size(), "torn edges stretch: more teeth on a bigger sheet, same depth")
	return true


func test_app_icon() -> bool:
	t.check_eq(ProjectSettings.get_setting("application/config/icon"), "res://art/icon/icon_512.png", "our icon, not Godot's")
	var cfg := ConfigFile.new()
	cfg.load("res://export_presets.cfg")
	var sizes := {"main_192x192": 192, "adaptive_foreground_432x432": 432, "adaptive_background_432x432": 432, "adaptive_monochrome_432x432": 432}
	for key: String in sizes:
		var path: String = cfg.get_value("preset.0.options", "launcher_icons/" + key, "")
		t.check(path != "" and ResourceLoader.exists(path), "Android %s is set" % key)
		if path != "":
			var img := (load(path) as Texture2D).get_image()
			t.check_eq(img.get_width(), sizes[key], "%s is %d wide" % [key, sizes[key]])
	return true
