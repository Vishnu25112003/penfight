class_name Stamp
extends RefCounted
## A rubber stamp: a word in a tilted box with a thick border, slightly see-through, like
## ink pressed on paper ("OUT" on a portrait, "WINNER", "KEPT").


static func draw(ci: CanvasItem, center: Vector2, text: String, font_size: int, color := Palette.RED,
		degrees := -12.0, fill := Color(1, 1, 1, 0.85)) -> void:
	var font: Font = load("res://fonts/anton_regular.ttf")
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var box := Rect2(-w * 0.5 - Vector2(14, 4), w + Vector2(28, 8))
	ci.draw_set_transform(center, deg_to_rad(degrees))
	var st := StyleBoxFlat.new()
	st.bg_color = fill
	st.border_color = color
	st.set_border_width_all(maxi(3, font_size / 12))
	st.set_corner_radius_all(6)
	ci.draw_style_box(st, box)
	ci.draw_string(font, Vector2(-w.x * 0.5, font.get_ascent(font_size) * 0.5 - font.get_descent(font_size) * 0.5), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	ci.draw_set_transform(Vector2.ZERO)
