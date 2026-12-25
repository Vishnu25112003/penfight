@tool
class_name DoubleOutlineStyle
extends StyleBox
## The second button's look: two thin outlines and no fill.

@export var color := Color("#264A94")
@export var outer_width := 4.0
@export var gap := 5.0
@export var inner_width := 2.0


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	_frame(to_canvas_item, rect, outer_width)
	var inset := outer_width + gap
	_frame(to_canvas_item, rect.grow(-inset), inner_width)


func _frame(item: RID, r: Rect2, w: float) -> void:
	var rs := RenderingServer
	rs.canvas_item_add_rect(item, Rect2(r.position, Vector2(r.size.x, w)), color)
	rs.canvas_item_add_rect(item, Rect2(r.position + Vector2(0, r.size.y - w), Vector2(r.size.x, w)), color)
	rs.canvas_item_add_rect(item, Rect2(r.position, Vector2(w, r.size.y)), color)
	rs.canvas_item_add_rect(item, Rect2(r.position + Vector2(r.size.x - w, 0), Vector2(w, r.size.y)), color)
