extends RefCounted
## Tests for Look and Feel (Plan/Look and Feel.md): contrast, theme, fonts, components
## and the gallery at the three check sizes.

var t: SceneTree

## Window sizes from the plan (phone portrait, phone landscape, tablet).
const WINDOWS: Array[Vector2i] = [Vector2i(390, 844), Vector2i(844, 390), Vector2i(1280, 800)]


static func luminance(c: Color) -> float:
	var ch := func(v: float) -> float:
		return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * ch.call(c.r) + 0.7152 * ch.call(c.g) + 0.0722 * ch.call(c.b)


## WCAG contrast of text colour `fg` (alpha blended) on background `bg`.
static func contrast(fg: Color, bg: Color) -> float:
	var f := bg.lerp(Color(fg, 1.0), fg.a)
	var a := luminance(f) + 0.05
	var b := luminance(bg) + 0.05
	return maxf(a, b) / minf(a, b)


func test_text_contrast() -> bool:
	var P := Palette
	# Every text colour the theme uses, on every surface it is used on.
	var pairs := {
		"ink on paper": [P.INK, P.PAPER], "ink on card": [P.INK, P.CARD_WHITE],
		"ink on paper light": [P.INK, P.PAPER_LIGHT],
		"soft ink on paper": [P.INK_SOFT, P.PAPER], "soft ink on card": [P.INK_SOFT, P.CARD_WHITE],
		"night ink on card": [P.NIGHT_INK, P.CARD_WHITE], "night ink on paper": [P.NIGHT_INK, P.PAPER],
		"white on red button": [Color.WHITE, P.RED], "white on team red": [Color.WHITE, P.TEAM_RED],
		"white on team blue": [Color.WHITE, P.TEAM_BLUE], "white on green ink": [Color.WHITE, P.GREEN_INK],
		"red ink on paper": [P.RED_INK, P.PAPER], "red on card": [P.RED, P.CARD_WHITE],
		"team red on card": [P.TEAM_RED, P.CARD_WHITE], "team red on paper": [P.RED_INK, P.PAPER],
		"team blue on card": [P.TEAM_BLUE, P.CARD_WHITE], "green ink on card": [P.GREEN_INK, P.CARD_WHITE],
		"green ink on paper": [P.GREEN_INK, P.PAPER], "night ink on gold": [P.NIGHT_INK, P.GOLD],
	}
	for name: String in pairs:
		var r := contrast(pairs[name][0], pairs[name][1])
		t.check(r >= 4.5, "contrast %s %.2f >= 4.5" % [name, r])
	# Player colours are used for names on cards.
	for c in Palette.PLAYER_COLORS:
		var r := contrast(c, P.CARD_WHITE)
		t.check(r >= 4.5, "player colour %s on card %.2f >= 4.5" % [c.to_html(false), r])
	# The theme's own font colours, read back from theme.tres.
	var theme: Theme = load("res://ui/theme.tres")
	var on_surface := {
		"Label": P.PAPER, "HeadingLabel": P.CARD_WHITE, "BigLabel": P.CARD_WHITE, "SoftLabel": P.PAPER,
		"TinyCapsLabel": P.PAPER, "LeagueLabel": P.CARD_WHITE, "ChitLabel": P.CARD_WHITE,
		"LinkButton": P.PAPER, "SecondButton": P.CARD_WHITE,
	}
	for type: String in on_surface:
		var fc := theme.get_color("font_color", type) if theme.has_color("font_color", type) \
			else theme.get_color("font_color", theme.get_type_variation_base(type))
		var r := contrast(fc, on_surface[type])
		t.check(r >= 4.5, "theme %s text %.2f >= 4.5" % [type, r])
	var mb_fc := theme.get_color("font_color", "MainButton")
	t.check(contrast(mb_fc, P.RED) >= 4.5, "main button text on red %.2f" % contrast(mb_fc, P.RED))
	return true


func test_theme_and_fonts_load() -> bool:
	for f in ["anton_regular.ttf", "patrick_hand_regular.ttf", "archivo_variable.ttf"]:
		var font := load("res://fonts/" + f) as FontFile
		t.check(font != null, "font %s loads" % f)
		t.check(FileAccess.file_exists("res://fonts/" + f.get_slice("_", 0) + ("_hand" if f.begins_with("patrick") else "") + "_ofl.txt"), "licence beside %s" % f)
	var credits := FileAccess.get_file_as_string("res://CREDITS.md")
	for name in ["Anton", "Patrick Hand", "Archivo"]:
		t.check(credits.contains(name), "CREDITS names %s" % name)
	var theme := load("res://ui/theme.tres") as Theme
	t.check(theme != null, "theme.tres loads")
	for v in ["HeadingLabel", "BigLabel", "SoftLabel", "TinyCapsLabel", "LeagueLabel", "ChitLabel", "MainButton", "SecondButton", "Card"]:
		t.check(theme.get_type_variation_base(v) != &"", "theme has variation %s" % v)
	for s in ["normal", "pressed", "hover", "disabled", "focus"]:
		t.check(theme.has_stylebox(s, "MainButton"), "MainButton has %s" % s)
		t.check(theme.has_stylebox(s, "SecondButton"), "SecondButton has %s" % s)
	t.check(theme.has_stylebox("focus", "LinkButton"), "LinkButton has focus")
	t.check(theme.default_font != null and theme.default_font_size == Palette.TEXT_BODY, "default font and size")
	return true


func test_screen_fit() -> bool:
	t.check_eq(ScreenFit.canvas_for(Vector2i(1080, 1920)), Vector2(1080, 1920), "base portrait canvas")
	t.check_eq(ScreenFit.canvas_for(Vector2i(1920, 1080)), Vector2(1920, 1080), "base landscape canvas")
	for w in WINDOWS:
		var c := ScreenFit.canvas_for(w)
		var base := Vector2(ScreenFit.base_for(w))
		t.check(c.x >= base.x - 0.5 and c.y >= base.y - 0.5 and (is_equal_approx(c.x, base.x) or is_equal_approx(c.y, base.y)),
			"canvas at %s is the base %s grown on one side (%s)" % [w, base, c])
		t.check(minf(c.x, c.y) >= 1079.5, "short side at least 1080 at %s" % w)
		t.check(ScreenFit.min_touch_px(w) <= 136.0, "48 dp fits a 136 px button at %s (%.0f)" % [w, ScreenFit.min_touch_px(w)])
	return true


func test_motion_reduce() -> bool:
	var host := Control.new()
	t.root.add_child(host)
	var c := Control.new()
	host.add_child(c)
	Motion.reduce_motion = false
	Motion.tilt(c, 2.0)
	t.check(absf(c.offset_transform_rotation - deg_to_rad(2.0)) < 1e-5, "tilt applied")
	Motion.slide_in(c, Vector2(0, 500))
	t.check_eq(c.offset_transform_position, Vector2(0, 500), "slide starts off position")
	await t.create_timer(Motion.PAGE + 0.1).timeout
	t.check(c.offset_transform_position.length() < 0.5, "slide ends in place")
	Motion.reduce_motion = true
	Motion.tilt(c, 2.0)
	t.check_eq(c.offset_transform_rotation, 0.0, "reduce motion removes tilt")
	Motion.slide_in(c, Vector2(0, 500))
	t.check_eq(c.offset_transform_position, Vector2.ZERO, "reduce motion: no slide")
	t.check_eq(c.modulate.a, 0.0, "reduce motion: fade starts")
	Motion.shake(c)
	Motion.pop_in(c)
	t.check_eq(c.offset_transform_scale, Vector2.ONE, "reduce motion: no pop scale")
	await t.create_timer(Motion.FADE + 0.1).timeout
	t.check(is_equal_approx(c.modulate.a, 1.0), "reduce motion: fade ends visible")
	Motion.reduce_motion = false
	host.free()
	return true


func test_notebook_page_stretches() -> bool:
	var host := Control.new()
	t.root.add_child(host)
	var page := NotebookPage.new()
	var box := VBoxContainer.new()
	page.add_child(box)
	host.add_child(page)
	box.add_child(Label.new())
	await t.process_frame
	var h1 := page.get_combined_minimum_size().y
	for i in 30:
		var l := Label.new()
		l.text = "line %d" % i
		box.add_child(l)
	await t.process_frame
	var h2 := page.get_combined_minimum_size().y
	t.check(h2 > h1 + 600, "page grows with content (%.0f -> %.0f)" % [h1, h2])
	page.size = Vector2(900, h2)
	await t.process_frame
	t.check(Rect2(Vector2.ZERO, page.size).encloses(box.get_rect()), "content stays inside the page")
	var chit := Chit.new()
	host.add_child(chit)
	chit.text = "short"
	await t.process_frame
	var w1 := chit.get_combined_minimum_size().x
	chit.text = "a much longer turn message for the chit"
	await t.process_frame
	t.check(chit.get_combined_minimum_size().x > w1 + 200, "chit grows with its text")
	host.free()
	return true


## The gallery in a SubViewport at the canvas size each window really gets.
func test_gallery_layout() -> bool:
	for w in WINDOWS:
		var canvas := ScreenFit.canvas_for(w)
		var vp := SubViewport.new()
		vp.size = Vector2i(canvas.round())
		vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		t.root.add_child(vp)
		var g: Control = load("res://ui/gallery.tscn").instantiate()
		vp.add_child(g)
		for i in 3:
			await t.process_frame
		var screen := Rect2(Vector2.ZERO, canvas).grow(1.0)
		var scroll: ScrollContainer = g.scroll
		var content: Control = scroll.get_child(0)
		t.check(content.size.x <= scroll.size.x + 1.0, "no sideways overflow at %s" % w)
		t.check(screen.encloses(g.chit.get_global_rect()), "chit on screen at %s" % w)
		var min_px := ScreenFit.min_touch_px(w)
		var buttons := 0
		var small := []
		var outside := []
		for n in g.find_children("*", "BaseButton", true, false):
			var b := n as BaseButton
			buttons += 1
			if b.size.y < min_px - 0.5:
				small.append("%s %.0f" % [b.name, b.size.y])
			# Inside the scroll, only the width must fit.
			var r := b.get_global_rect()
			if r.position.x < -1.0 or r.end.x > canvas.x + 1.0:
				outside.append(b.name)
		t.check(buttons >= 12, "gallery has its buttons at %s (%d)" % [w, buttons])
		t.check(small.is_empty(), "every button at least 48 dp at %s %s" % [w, small])
		t.check(outside.is_empty(), "no button cut off at the sides at %s %s" % [w, outside])
		var focus := vp.gui_get_focus_owner()
		t.check(focus == g.main_button, "main button has focus at %s" % w)
		# Keyboard or gamepad can move on from it.
		var next: Control = g.main_button.find_valid_focus_neighbor(SIDE_BOTTOM)
		t.check(next != null and next != g.main_button, "focus can move down at %s" % w)
		vp.free()
	return true
