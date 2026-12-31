@tool
class_name Portrait
extends Control
## A player's portrait for the match desk corners: a card in the player's colour with a
## head-and-shoulders outline and their name on a strip below. The player whose turn it
## is shows bright with a light edge; the others are dimmed. With no face chosen it shows
## the silhouette (art/faces/silhouette.png) in a darker tint of the player's colour.

const DIM := 0.45
const CORNER := 18.0

@export var player_name := "player 1":
	set(v):
		player_name = v
		queue_redraw()
@export var color := Palette.NIGHT_INK:
	set(v):
		color = v
		queue_redraw()
## Off for the small faces on cards, where the name is written under the portrait.
@export var show_name := true:
	set(v):
		show_name = v
		queue_redraw()
@export var active := false:
	set(v):
		active = v
		modulate = Color(1, 1, 1, 1) if v else Color(DIM + 0.2, DIM + 0.2, DIM + 0.2, 0.9)
		queue_redraw()

## Knocked off this round: a red "OUT" stamp across the card.
@export var out := false:
	set(v):
		out = v
		queue_redraw()

## The player's face (Faces.texture), or null for the silhouette.
@export var face: Texture2D:
	set(v):
		face = v
		queue_redraw()

const SILHOUETTE := preload("res://art/faces/silhouette.png")

var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # 512 pictures drawn small
	_font = load("res://fonts/anton_regular.ttf")
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(150, 172)
	active = active


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var edge := Palette.WHITE if active else Color(1, 1, 1, 0.35)
	var card := StyleBoxFlat.new()
	card.bg_color = color.darkened(0.15)
	card.set_corner_radius_all(int(CORNER))
	card.set_border_width_all(5 if active else 3)
	card.border_color = edge
	card.shadow_color = Palette.SHADOW
	card.shadow_size = 6
	card.shadow_offset = Vector2(0, 4)
	draw_style_box(card, r)
	# The whole face on a pale tint of the player's colour (dark hair would be lost on the dark
	# colours), or the silhouette in a darker tint, cropped to fill the card.
	var strip := size.y * 0.26 if show_name else 0.0
	var area := Rect2(Vector2(6, 6), Vector2(size.x - 12, size.y - strip - 8))
	if face:
		var back := StyleBoxFlat.new()
		back.bg_color = color.lerp(Palette.PAPER_LIGHT, 0.72)
		back.set_corner_radius_all(int(CORNER - 6))
		draw_style_box(back, area)
		draw_texture_rect(face, fit_in(area.grow(-area.size.x * 0.03)), false)
	else:
		draw_texture_rect_region(SILHOUETTE, area, crop_for(area.size, SILHOUETTE.get_size()), color.darkened(0.45))
	if show_name:
		_draw_name_strip(strip)
	if out:
		_draw_out()


## The biggest square in the middle of `area`: faces are heads only, so nothing is cut off.
static func fit_in(area: Rect2) -> Rect2:
	var side := minf(area.size.x, area.size.y)
	return Rect2(area.get_center() - Vector2(side, side) * 0.5, Vector2(side, side))


## The part of a square picture that fills `area` without stretching: the middle when
## the area is tall, the top when it is wide.
static func crop_for(area: Vector2, tex: Vector2) -> Rect2:
	if area.x <= 0.0 or area.y <= 0.0:
		return Rect2(Vector2.ZERO, tex)
	var a := area.x / area.y
	if a < tex.x / tex.y:
		var w := tex.y * a
		return Rect2(Vector2((tex.x - w) * 0.5, 0.0), Vector2(w, tex.y))
	return Rect2(Vector2.ZERO, Vector2(tex.x, tex.x / a))


func _draw_out() -> void:
	# Over a face the stamp sits on the hair, so the upset look still shows.
	if face:
		Stamp.draw(self, Vector2(size.x * 0.5, size.y * 0.13), "OUT", int(size.x * 0.22), Palette.RED)
	else:
		Stamp.draw(self, Vector2(size.x * 0.5, size.y * 0.36), "OUT", int(size.x * 0.3), Palette.RED)


func _draw_name_strip(strip: float) -> void:
	# Name strip.
	var sr := Rect2(Vector2(5, size.y - strip), Vector2(size.x - 10, strip - 5))
	var strip_box := StyleBoxFlat.new()
	strip_box.bg_color = color.darkened(0.45)
	strip_box.corner_radius_bottom_left = int(CORNER - 4)
	strip_box.corner_radius_bottom_right = int(CORNER - 4)
	draw_style_box(strip_box, sr)
	if _font:
		var text := player_name.to_upper()
		var fs := 30
		while fs > 16 and _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > sr.size.x - 12:
			fs -= 2
		var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var base := sr.position + Vector2((sr.size.x - w.x) * 0.5, (sr.size.y + _font.get_ascent(fs) - _font.get_descent(fs)) * 0.5)
		draw_string(_font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.WHITE)
