@tool
class_name IconButton
extends Button
## A dark square button with a drawn icon, for the match desk's side buttons.
## MENU is three lines (opens the menu); CAMERA is a camera with a turn arrow (walk round).
## The icons come from Icons (drawn in code, sharp at any size).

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
	var inner := Rect2(r.position + r.size * 0.18, r.size * 0.64)
	Icons.draw(self, Icons.Kind.MENU if icon_kind == Icon.MENU else Icons.Kind.CAMERA, inner, LINE, LINE)


func _notification(what: int) -> void:
	if what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT:
		queue_redraw()
