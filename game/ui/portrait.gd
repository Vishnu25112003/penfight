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

## The player's face (art/faces/*.png, 512 square), or null for the silhouette.
@export var face: Texture2D:
	set(v):
		face = v
		queue_redraw()

const SILHOUETTE := preload("res://art/faces/silhouette.png")

var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	# The face, or the silhouette in a darker tint of the player's colour. Square pictures
	# are cropped at the sides (tall cards) or the bottom (wide cards), never stretched.
	var strip := size.y * 0.26 if show_name else 0.0
	var area := Rect2(Vector2(6, 6), Vector2(size.x - 12, size.y - strip - 8))
	var pic: Texture2D = face if face else SILHOUETTE
	var tint := Palette.WHITE if face else color.darkened(0.45)
	draw_texture_rect_region(pic, area, crop_for(area.size, pic.get_size()), tint)
	if show_name:
		_draw_name_strip(strip)
	if out:
		_draw_out()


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
	if _font == null:
		return
	var fs := int(size.x * 0.3)
	var text := "OUT"
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	var box := Rect2(-w * 0.5 - Vector2(14, 4), w + Vector2(28, 8))
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.36), deg_to_rad(-12.0))
	var stamp := StyleBoxFlat.new()
	stamp.bg_color = Color(1, 1, 1, 0.85)
	stamp.border_color = Palette.RED
	stamp.set_border_width_all(5)
	stamp.set_corner_radius_all(6)
	draw_style_box(stamp, box)
	draw_string(_font, Vector2(-w.x * 0.5, _font.get_ascent(fs) * 0.5 - _font.get_descent(fs) * 0.5), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.RED)
	draw_set_transform(Vector2.ZERO)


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
