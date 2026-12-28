@tool
class_name IconView
extends Control
## One of the menu icons (Icons) as a Control: set kind, ink and accent.

@export var kind := Icons.Kind.LOCAL:
	set(v):
		kind = v
		queue_redraw()
@export var ink := Palette.INK:
	set(v):
		ink = v
		queue_redraw()
@export var accent := Palette.RED_INK:
	set(v):
		accent = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(96, 96)


func _draw() -> void:
	Icons.draw(self, kind, Rect2(Vector2.ZERO, size), ink, accent)
