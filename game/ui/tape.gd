@tool
class_name Tape
extends Control
## A strip of see-through sticky tape with torn ends, for pinning cards and notes to the
## page. Stretches to any size; the same seed gives the same ends.

@export var color := Color(0.96, 0.9, 0.66, 0.72):
	set(v):
		color = v
		queue_redraw()
@export var seed_value := 5:
	set(v):
		seed_value = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(150, 44)


func _draw() -> void:
	draw_colored_polygon(outline(size, seed_value), color)
	# A faint shine along the top edge.
	draw_line(Vector2(size.x * 0.08, size.y * 0.25), Vector2(size.x * 0.92, size.y * 0.25), Color(1, 1, 1, 0.25), maxf(2.0, size.y * 0.08))


## The strip's outline: straight long sides, zigzag torn ends.
static func outline(sz: Vector2, seed_value: int) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pts := PackedVector2Array([Vector2(0, 0), Vector2(sz.x, 0)])
	var teeth := 5
	for i in range(1, teeth):
		pts.append(Vector2(sz.x - rng.randf_range(2, 9), sz.y * i / teeth))
	pts.append(Vector2(sz.x, sz.y))
	pts.append(Vector2(0, sz.y))
	for i in range(teeth - 1, 0, -1):
		pts.append(Vector2(rng.randf_range(2, 9), sz.y * i / teeth))
	return pts
