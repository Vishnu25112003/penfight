class_name FaceButton
extends Button
## One face in the "pick a face" strip (Plan/Screens/Player Card.md). The chosen one has a
## thick edge in the player's colour and a tick, so it does not depend on colour alone.

const SIDE := 156.0                      # four and a half fit the card: the half shows there are more
const BACK := Color("#CFE0DF")          # pale blue-green paper: every skin and hair colour shows on it

var face_id: StringName
var face: Texture2D
var color := Palette.INK


func _init() -> void:
	toggle_mode = true
	custom_minimum_size = Vector2(SIDE, SIDE)
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # 512 pictures drawn small
	for s in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	toggled.connect(func(_on: bool) -> void: queue_redraw())
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size).grow(-6.0)
	var box := StyleBoxFlat.new()
	box.bg_color = BACK
	box.set_corner_radius_all(24)
	draw_style_box(box, r)
	var inside := r.grow(-8.0)
	if face:
		draw_texture_rect(face, inside, false)
	var edge := StyleBoxFlat.new()
	edge.draw_center = false
	edge.set_corner_radius_all(24)
	edge.set_border_width_all(10 if button_pressed else 3)
	edge.border_color = color if button_pressed else BACK.darkened(0.2)
	draw_style_box(edge, r)
	if button_pressed:
		var c := Vector2(r.end.x - 26, r.position.y + 26)
		draw_circle(c, 25, Palette.WHITE)
		draw_circle(c, 21, color)
		draw_polyline(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(-3, 8), c + Vector2(11, -8)]), Palette.WHITE, 5.0, true)
	if has_focus():
		var ring := StyleBoxFlat.new()
		ring.draw_center = false
		ring.set_corner_radius_all(28)
		ring.set_border_width_all(4)
		ring.border_color = Palette.GOLD
		draw_style_box(ring, Rect2(Vector2.ZERO, size))
