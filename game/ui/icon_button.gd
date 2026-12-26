@tool
class_name IconButton
extends Button
## A dark square button with a drawn icon, for the match desk's side buttons.
## MENU is three lines (opens the menu); CAMERA is a camera with a turn arrow (walk round).
## Drawn in code until Paper and Icons makes the final icons.

enum Icon { MENU, CAMERA }

const LINE := Color(0.95, 0.94, 0.9)

@export var icon_kind := Icon.MENU:
	set(v):
		icon_kind = v
		queue_redraw()


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(150, 136).max(custom_minimum_size)   # 48 dp is about 133 canvas px
	flat = true
	text = ""
	if tooltip_text == "":
		tooltip_text = "menu" if icon_kind == Icon.MENU else "walk round the desk"
	if not Engine.is_editor_hint():
		button_down.connect(func() -> void: Motion.press(self))
	button_down.connect(queue_redraw)
	button_up.connect(queue_redraw)


func _draw() -> void:
	var r := Rect2(Vector2(4, 4), size - Vector2(8, 8))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.13, 0.15, 0.12, 0.78 if not is_pressed() else 0.92)
	box.set_corner_radius_all(16)
	box.set_border_width_all(3 if has_focus() else 2)
	box.border_color = Color(1, 1, 1, 0.75 if has_focus() else 0.3)
	draw_style_box(box, r)
	var c := r.get_center()
	var s := minf(r.size.x, r.size.y) * 0.5
	match icon_kind:
		Icon.MENU:
			for k in [-1, 0, 1]:
				draw_line(c + Vector2(-s * 0.42, k * s * 0.3), c + Vector2(s * 0.42, k * s * 0.3), LINE, 5.0, true)
		Icon.CAMERA:
			var body := Rect2(c - Vector2(s * 0.48, s * 0.3), Vector2(s * 0.96, s * 0.66))
			var cam := StyleBoxFlat.new()
			cam.draw_center = false
			cam.set_border_width_all(4)
			cam.border_color = LINE
			cam.set_corner_radius_all(6)
			draw_style_box(cam, body)
			draw_rect(Rect2(c + Vector2(-s * 0.16, -s * 0.42), Vector2(s * 0.32, s * 0.12)), LINE)
			# Turn arrow round the lens.
			var lens := c + Vector2(0, s * 0.03)
			draw_arc(lens, s * 0.17, -PI * 0.15, PI * 1.45, 16, LINE, 4.0, true)
			var tip := lens + Vector2(cos(-PI * 0.15), sin(-PI * 0.15)) * s * 0.17
			draw_colored_polygon(PackedVector2Array([tip + Vector2(-8, -6), tip + Vector2(8, -4), tip + Vector2(0, 8)]), LINE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()
