class_name TornPaper
extends RefCounted
## Shared drawing for torn paper edges.


## Points along a torn edge from x0 to x1 at height y. Teeth go `depth` up or down.
## The same seed always gives the same edge.
static func edge(x0: float, x1: float, y: float, depth: float, seed_value: int, tooth := 22.0) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var pts := PackedVector2Array()
	var x := x0
	var up := true
	while x < x1:
		pts.append(Vector2(x, y + (rng.randf_range(0.0, depth) * (-1.0 if up else 1.0)) * 0.5))
		x += rng.randf_range(tooth * 0.5, tooth * 1.3)
		up = not up
	pts.append(Vector2(x1, y))
	return pts


## A sheet with torn top and bottom edges and straight sides.
static func sheet(rect: Rect2, depth: float, seed_value: int, torn_top := true, torn_bottom := true) -> PackedVector2Array:
	var top := edge(rect.position.x, rect.end.x, rect.position.y + depth * 0.5, depth, seed_value) if torn_top \
		else PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y)])
	var bottom := edge(rect.position.x, rect.end.x, rect.end.y - depth * 0.5, depth, seed_value + 7) if torn_bottom \
		else PackedVector2Array([Vector2(rect.position.x, rect.end.y), rect.end])
	bottom.reverse()
	var poly := PackedVector2Array()
	poly.append_array(top)
	poly.append_array(bottom)
	return poly
