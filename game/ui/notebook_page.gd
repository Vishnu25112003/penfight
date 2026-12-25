@tool
class_name NotebookPage
extends Container
## A torn notebook page: faint blue lines, one red margin line, turned about 1 degree.
## It holds one child (usually a VBoxContainer) and grows to fit it, so it stretches
## to any height. Put it in a ScrollContainer for long pages.

@export var tilt_degrees := -1.0:
	set(v):
		tilt_degrees = v
		_apply_tilt()
@export var rule_spacing := 58.0
@export var margin_x := 72.0
@export var tear_depth := 26.0
@export var paper_seed := 3
@export var padding := Vector4(110, 70, 48, 80)   # left (after margin line), top, right, bottom


func _ready() -> void:
	_apply_tilt()


func _apply_tilt() -> void:
	if is_inside_tree():
		Motion.tilt(self, tilt_degrees)


func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		var inner := Rect2(Vector2(padding.x, padding.y), size - Vector2(padding.x + padding.z, padding.y + padding.w))
		for c in get_children():
			if c is Control and c.visible:
				fit_child_in_rect(c, inner)
		queue_redraw()
	elif what == NOTIFICATION_RESIZED:
		queue_redraw()


func _get_minimum_size() -> Vector2:
	var m := Vector2.ZERO
	for c in get_children():
		if c is Control and c.visible:
			m = m.max(c.get_combined_minimum_size())
	return m + Vector2(padding.x + padding.z, padding.y + padding.w)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var shadow := TornPaper.sheet(Rect2(r.position + Vector2(10, 16), r.size), tear_depth, paper_seed)
	draw_colored_polygon(shadow, Palette.SHADOW)
	draw_colored_polygon(TornPaper.sheet(r, tear_depth, paper_seed), Palette.PAPER)
	var y := tear_depth + rule_spacing
	while y < size.y - tear_depth:
		draw_line(Vector2(0, y), Vector2(size.x, y), Palette.RULE_BLUE, 2.0)
		y += rule_spacing
	draw_line(Vector2(margin_x, tear_depth * 0.6), Vector2(margin_x, size.y - tear_depth * 0.6), Palette.MARGIN_RED, 3.0)
