@tool
class_name Chit
extends Container
## A small torn paper strip at the bottom of the screen for turn messages,
## for example "player 2's turn · Needle · they open".

@export var text := "":
	set(v):
		text = v
		if _label:
			_label.text = v
		update_minimum_size()
@export var tilt_degrees := 1.2
@export var paper_seed := 11

var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.theme_type_variation = &"ChitLabel"
	_label.text = text
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label, false, Node.INTERNAL_MODE_FRONT)
	Motion.tilt(self, tilt_degrees)


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN and _label:
		fit_child_in_rect(_label, Rect2(Vector2(36, 18), size - Vector2(72, 36)))
		queue_redraw()


func _get_minimum_size() -> Vector2:
	return (_label.get_combined_minimum_size() if _label else Vector2.ZERO) + Vector2(72, 36)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_colored_polygon(TornPaper.sheet(Rect2(r.position + Vector2(4, 8), r.size), 10.0, paper_seed), Palette.SHADOW)
	var left := TornPaper.edge(0, size.y, 0, 12.0, paper_seed + 3, 10.0)
	var right := TornPaper.edge(0, size.y, 0, 12.0, paper_seed + 5, 10.0)
	# Torn left and right ends, straight top and bottom.
	var poly := PackedVector2Array()
	for p in left:
		poly.append(Vector2(6 + p.y, p.x))
	for i in range(right.size() - 1, -1, -1):
		poly.append(Vector2(size.x - 6 + right[i].y, right[i].x))
	draw_colored_polygon(poly, Palette.CARD_WHITE)
	draw_line(Vector2(10, size.y - 10), Vector2(size.x - 10, size.y - 10), Palette.RULE_BLUE, 2.0)
