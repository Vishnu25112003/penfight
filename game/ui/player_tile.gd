class_name PlayerTile
extends Button
## One seat on "Who's at the desk?" (Plan/Screens/Local Players.md): the player's portrait as
## a button, or with no portrait the dashed "add player" card.

var portrait: Portrait = null


static func player(player_name: String, color: Color, face: Texture2D) -> PlayerTile:
	var tile := PlayerTile.new()
	tile.portrait = Portrait.new()
	tile.portrait.player_name = player_name
	tile.portrait.color = color
	tile.portrait.face = face
	tile.portrait.active = true
	tile.portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tile.add_child(tile.portrait)
	tile.tooltip_text = player_name
	return tile


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	for s in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	button_down.connect(func() -> void: Motion.press(self))
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _draw() -> void:
	if portrait == null:
		var r := Rect2(Vector2.ZERO, size).grow(-4.0)
		var box := StyleBoxFlat.new()
		box.bg_color = Color(Palette.INK, 0.06)
		box.set_corner_radius_all(18)
		draw_style_box(box, r)
		var ink := Color(Palette.INK, 0.6)
		_dashes(r, 18.0, ink)
		var c := Vector2(size.x * 0.5, size.y * 0.38)
		for d in [Vector2(26, 0), Vector2(0, 26)]:
			draw_line(c - d, c + d, ink, 10.0)
		var font: Font = load("res://fonts/anton_regular.ttf")
		for i in 2:
			var text: String = ["ADD", "PLAYER"][i]
			var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
			draw_string(font, Vector2((size.x - w) * 0.5, size.y * 0.68 + i * 44), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Palette.INK)
	if has_focus():
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_corner_radius_all(24)
		ring.set_border_width_all(6)
		ring.set_expand_margin_all(8)
		ring.border_color = Palette.GOLD
		draw_style_box(ring, Rect2(Vector2.ZERO, size))


## A dashed outline with round corners.
func _dashes(r: Rect2, radius: float, ink: Color) -> void:
	var pts := PackedVector2Array()
	var corners := [[Vector2(r.end.x - radius, r.position.y + radius), -PI * 0.5], [r.end - Vector2(radius, radius), 0.0],
		[Vector2(r.position.x + radius, r.end.y - radius), PI * 0.5], [r.position + Vector2(radius, radius), PI]]
	for c in corners:
		for i in 7:
			var a: float = c[1] + PI * 0.5 * i / 6.0
			pts.append(c[0] + Vector2(cos(a), sin(a)) * radius)
	pts.append(pts[0])
	var on := true
	var left := 18.0
	for i in pts.size() - 1:
		var from := pts[i]
		var total := from.distance_to(pts[i + 1])
		var dir := (pts[i + 1] - from).normalized()
		var at := 0.0
		while at < total:
			var step := minf(left, total - at)
			if on:
				draw_line(from + dir * at, from + dir * (at + step), ink, 4.0)
			at += step
			left -= step
			if left <= 0.01:
				on = not on
				left = 18.0 if on else 14.0
