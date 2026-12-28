class_name Icons
extends RefCounted
## Every small hand-drawn icon in the menus (Plan/Art/Paper and Icons.md), drawn in code so
## it stays sharp at any screen density. Icons.draw(canvas, kind, rect, ink, accent) draws
## one into a rect; IconView shows one as a Control.

enum Kind { LOCAL, INSTANT, FRIEND, TOURNAMENTS, MENU, CAMERA, ARROW, CROWN, PODIUM, TROPHY, BACK }


static func draw(ci: CanvasItem, kind: Kind, rect: Rect2, ink: Color, accent := Palette.RED_INK) -> void:
	var s := minf(rect.size.x, rect.size.y)
	var c := rect.get_center()
	var w := maxf(2.0, s * 0.045)          # line width grows with the icon
	match kind:
		Kind.LOCAL:
			# Two people side by side, a third (red) between them at the back.
			ci.draw_arc(c + Vector2(0, -s * 0.2), s * 0.1, 0, TAU, 24, accent, w, true)
			for dx in [-0.22, 0.22]:
				var head := c + Vector2(dx * s, -s * 0.1)
				ci.draw_arc(head, s * 0.12, 0, TAU, 24, ink, w, true)
				ci.draw_arc(head + Vector2(0, s * 0.38), s * 0.22, PI, TAU, 24, ink, w, true)
		Kind.INSTANT:
			# A globe with a little red spark: someone online right now.
			var r := s * 0.34
			ci.draw_arc(c, r, 0, TAU, 40, ink, w, true)
			ci.draw_line(c - Vector2(r, 0), c + Vector2(r, 0), ink, w * 0.8, true)
			_ellipse(ci, c, Vector2(r * 0.45, r), ink, w * 0.8)
			var sp := c + Vector2(r * 0.85, -r * 0.85)
			for a in [0.0, PI * 0.5, PI, PI * 1.5]:
				ci.draw_line(sp, sp + Vector2(cos(a), sin(a)) * s * 0.1, accent, w * 0.8, true)
		Kind.FRIEND:
			# Two links of a chain, tilted.
			var d := Vector2(s * 0.12, -s * 0.12)
			for k in [-1, 1]:
				_capsule(ci, c + d * k, Vector2(s * 0.22, s * 0.12), -PI * 0.25, ink if k < 0 else accent, w)
		Kind.TOURNAMENTS, Kind.TROPHY:
			_cup(ci, c, s, Palette.GOLD, ink, w)
		Kind.MENU:
			for k in [-1, 0, 1]:
				ci.draw_line(c + Vector2(-s * 0.3, k * s * 0.2), c + Vector2(s * 0.3, k * s * 0.2), ink, w * 1.2, true)
		Kind.CAMERA:
			var body := Rect2(c - Vector2(s * 0.34, s * 0.2), Vector2(s * 0.68, s * 0.46))
			_round_rect(ci, body, s * 0.06, ink, w)
			ci.draw_rect(Rect2(c + Vector2(-s * 0.11, -s * 0.29), Vector2(s * 0.22, s * 0.08)), ink)
			var lens := c + Vector2(0, s * 0.03)
			ci.draw_arc(lens, s * 0.12, -PI * 0.15, PI * 1.45, 16, ink, w, true)
			var tip := lens + Vector2(cos(-PI * 0.15), sin(-PI * 0.15)) * s * 0.12
			ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-1, -1) * s * 0.05, tip + Vector2(1, -0.6) * s * 0.05, tip + Vector2(0, 1) * s * 0.05]), ink)
		Kind.ARROW, Kind.BACK:
			var dir := 1.0 if kind == Kind.ARROW else -1.0
			var a := c - Vector2(s * 0.32 * dir, 0)
			var b := c + Vector2(s * 0.32 * dir, 0)
			ci.draw_line(a, b, accent, w * 1.1, true)
			ci.draw_polyline(PackedVector2Array([b + Vector2(-s * 0.16 * dir, -s * 0.14), b, b + Vector2(-s * 0.16 * dir, s * 0.14)]), accent, w * 1.1, true)
		Kind.CROWN:
			var base := c.y + s * 0.2
			var pts := PackedVector2Array([
				Vector2(c.x - s * 0.36, base), Vector2(c.x - s * 0.4, c.y - s * 0.18), Vector2(c.x - s * 0.18, c.y + s * 0.02),
				Vector2(c.x, c.y - s * 0.3), Vector2(c.x + s * 0.18, c.y + s * 0.02), Vector2(c.x + s * 0.4, c.y - s * 0.18),
				Vector2(c.x + s * 0.36, base)])
			ci.draw_colored_polygon(pts, Palette.GOLD)
			pts.append(pts[0])
			ci.draw_polyline(pts, ink, w, true)
			for p in [pts[1], pts[3], pts[5]]:
				ci.draw_circle(p, s * 0.045, accent)
		Kind.PODIUM:
			var steps := [[-0.36, 0.1, "2"], [-0.12, -0.12, "1"], [0.12, 0.2, "3"]]
			for st in steps:
				var r := Rect2(Vector2(c.x + s * float(st[0]), c.y + s * float(st[1])), Vector2(s * 0.24, s * (0.34 - float(st[1]))))
				ci.draw_rect(r, Palette.PAPER_LIGHT)
				ci.draw_rect(r, ink, false, w)
			ci.draw_circle(c + Vector2(0, -s * 0.26), s * 0.07, Palette.GOLD)


static func _ellipse(ci: CanvasItem, c: Vector2, r: Vector2, color: Color, w: float) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var a := TAU * i / 32.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	ci.draw_polyline(pts, color, w, true)


static func _capsule(ci: CanvasItem, c: Vector2, half: Vector2, angle: float, color: Color, w: float) -> void:
	var pts := PackedVector2Array()
	var rot := Transform2D(angle, c)
	var r := half.y
	var straight := half.x - r
	for i in 17:
		var a := -PI * 0.5 + PI * i / 16.0
		pts.append(rot * (Vector2(straight, 0) + Vector2(cos(a), sin(a)) * r))
	for i in 17:
		var a := PI * 0.5 + PI * i / 16.0
		pts.append(rot * (Vector2(-straight, 0) + Vector2(cos(a), sin(a)) * r))
	pts.append(pts[0])
	ci.draw_polyline(pts, color, w, true)


static func _round_rect(ci: CanvasItem, r: Rect2, radius: float, color: Color, w: float) -> void:
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.set_border_width_all(int(ceilf(w)))
	box.border_color = color
	box.set_corner_radius_all(int(radius))
	box.anti_aliasing = true
	ci.draw_style_box(box, r)


static func _cup(ci: CanvasItem, c: Vector2, s: float, gold: Color, ink: Color, w: float) -> void:
	var cup := PackedVector2Array([
		c + Vector2(-s * 0.26, -s * 0.32), c + Vector2(s * 0.26, -s * 0.32),
		c + Vector2(s * 0.2, -s * 0.02), c + Vector2(s * 0.06, s * 0.08),
		c + Vector2(s * 0.06, s * 0.2), c + Vector2(-s * 0.06, s * 0.2),
		c + Vector2(-s * 0.06, s * 0.08), c + Vector2(-s * 0.2, -s * 0.02)])
	ci.draw_colored_polygon(cup, gold)
	cup.append(cup[0])
	ci.draw_polyline(cup, ink, w, true)
	for k in [-1, 1]:
		ci.draw_arc(c + Vector2(k * s * 0.27, -s * 0.2), s * 0.09, -PI * 0.5 if k > 0 else PI * 0.5, PI * 0.5 if k > 0 else PI * 1.5, 12, ink, w, true)
	var base := Rect2(c + Vector2(-s * 0.18, s * 0.2), Vector2(s * 0.36, s * 0.1))
	ci.draw_rect(base, gold)
	ci.draw_rect(base, ink, false, w)
