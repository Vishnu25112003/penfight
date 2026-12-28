class_name Logo
extends HBoxContainer
## The game's logo, in one file (Plan/Art/Paper and Icons.md). Until the lead supplies a
## logo it is the Needle's picture and the plain words "PEN FIGHTERS" in Anton. When the
## logo arrives, put its path in PICTURE: every screen that shows the logo changes at once.

const NAME := "PEN FIGHTERS"
## The lead's logo picture, when there is one ("" until then).
const PICTURE := ""
const PEN_PICTURE := preload("res://art/pens/needle_icon.png")
const ANTON := preload("res://fonts/anton_regular.ttf")

@export var font_size := 52
@export var ink := Palette.INK

var name_label: Label


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", int(font_size * 0.35))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if PICTURE != "" and ResourceLoader.exists(PICTURE):
		var art := TextureRect.new()
		art.texture = load(PICTURE)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(font_size * 6.0, font_size * 1.4)
		add_child(art)
		return
	var pen := TextureRect.new()
	pen.texture = PEN_PICTURE
	pen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pen.custom_minimum_size = Vector2(font_size * 2.9, font_size * 0.8)
	add_child(pen)
	name_label = Label.new()
	name_label.text = NAME
	name_label.add_theme_font_override("font", ANTON)
	name_label.add_theme_font_size_override("font_size", font_size)
	name_label.add_theme_color_override("font_color", ink)
	add_child(name_label)
