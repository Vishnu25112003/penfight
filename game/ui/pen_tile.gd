class_name PenTile
extends Button
## A pen as a button on Pen Picker (Plan/Screens/Pen Picker.md): its picture, name and kind,
## and bars for weight, grip and slide. The chosen pen has a dark outline and a tick.

const BARS := ["weight", "grip", "slide"]

var pen: PenData
var chosen := false
var _hand: Font = load("res://fonts/patrick_hand_regular.ttf")


static func make(data: PenData, is_chosen: bool) -> PenTile:
	var tile := PenTile.new()
	tile.pen = data
	tile.chosen = is_chosen
	tile.name = "Pen_%s" % data.id
	tile.tooltip_text = data.display_name
	return tile


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	for s in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	button_down.connect(func() -> void: Motion.press(self))
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func values() -> Array[float]:
	return [pen.weight_bar(), pen.grip_bar(), pen.slide_bar()]


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.92, 0.91, 0.87) if chosen else Palette.WHITE
	box.set_corner_radius_all(18)
	box.set_border_width_all(6 if chosen else 2)
	box.border_color = Palette.NIGHT_INK if chosen else Color(Palette.INK, 0.3)
	draw_style_box(box, r)
	if pen.icon:
		var w := size.x - 28.0
		var h := w * pen.icon.get_height() / pen.icon.get_width()
		draw_texture_rect(pen.icon, Rect2(14, 12, w, h), false)
	var y := 14.0 + (size.x - 28.0) * 0.25
	y = _text(pen.display_name, y, 42, Palette.NIGHT_INK)
	y = _text(pen.kind.to_lower(), y - 6.0, 32, Palette.INK_SOFT)
	var v := values()
	for i in 3:
		var line := y + 14.0 + i * 34.0
		draw_string(_hand, Vector2(18, line + 12), BARS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Palette.INK_SOFT)
		var bar := Rect2(108, line, size.x - 108 - 20, 12)
		draw_rect(bar, Color(Palette.INK, 0.14))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * v[i], bar.size.y)), Palette.INK)
	if chosen:
		var c := Vector2(size.x - 24, 24)
		draw_circle(c, 26, Palette.WHITE)
		draw_circle(c, 22, Palette.NIGHT_INK)
		draw_polyline(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(-3, 8), c + Vector2(11, -8)]), Palette.WHITE, 5.0, true)
	if has_focus():
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_corner_radius_all(24)
		ring.set_border_width_all(5)
		ring.set_expand_margin_all(7)
		ring.border_color = Palette.GOLD
		draw_style_box(ring, r)


## One centred line, smaller when it is too long. Returns where the next line starts.
func _text(text: String, y: float, font_size: int, color: Color) -> float:
	var fs := font_size
	while fs > 22 and _hand.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > size.x - 20:
		fs -= 2
	var w := _hand.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(_hand, Vector2((size.x - w) * 0.5, y + _hand.get_ascent(font_size)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
	return y + _hand.get_height(font_size)
