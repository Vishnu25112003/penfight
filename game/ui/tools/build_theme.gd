# Builds res://ui/theme.tres from Palette. Run after changing colours or sizes:
# godot --headless --script res://ui/tools/build_theme.gd
extends SceneTree

const P := preload("res://ui/palette.gd")

var anton: FontFile = load("res://fonts/anton_regular.ttf")
var hand: FontFile = load("res://fonts/patrick_hand_regular.ttf")
var archivo: FontFile = load("res://fonts/archivo_variable.ttf")


func _initialize() -> void:
	var t := Theme.new()
	t.default_font = hand
	t.default_font_size = P.TEXT_BODY

	# Labels
	_label(t, "Label", hand, P.TEXT_BODY, P.INK)
	_variation(t, "HeadingLabel", "Label")
	_label(t, "HeadingLabel", anton, P.TEXT_HEADING, P.NIGHT_INK)
	_variation(t, "BigLabel", "Label")
	_label(t, "BigLabel", anton, P.TEXT_BIG, P.TEAM_RED)
	_variation(t, "SoftLabel", "Label")
	_label(t, "SoftLabel", hand, P.TEXT_SMALL, P.INK_SOFT)
	_variation(t, "TinyCapsLabel", "Label")
	# Small spaced capitals for section tags. Labels using it set uppercase = true.
	var caps := FontVariation.new()
	caps.base_font = archivo
	caps.variation_opentype = {"wght": 600}
	caps.spacing_glyph = 3
	_label(t, "TinyCapsLabel", caps, P.TEXT_TINY, P.INK_SOFT)
	_variation(t, "LeagueLabel", "Label")
	_label(t, "LeagueLabel", archivo, P.TEXT_BODY, P.NIGHT_INK)
	_variation(t, "ChitLabel", "Label")
	_label(t, "ChitLabel", hand, P.TEXT_SMALL, P.INK)

	# Small button: the light boxes in the pause menu ("play this round again").
	var small := _flat(P.CARD_WHITE, 18)
	small.border_color = Color(P.INK, 0.22)
	small.set_border_width_all(3)
	_set_content(small, 28, 18)
	var small_pressed := small.duplicate() as StyleBoxFlat
	small_pressed.bg_color = P.PAPER
	var small_disabled := small.duplicate() as StyleBoxFlat
	small_disabled.bg_color = P.PAPER_LIGHT
	_button(t, "Button", hand, P.TEXT_BODY, P.NIGHT_INK, small, small, small_pressed, small_disabled)

	# Main button: red block, Anton capitals, dark red bottom edge.
	var main := _flat(P.RED, 8)
	main.border_color = P.RED_DARK
	main.border_width_bottom = 12
	_set_content(main, 40, 22)
	main.content_margin_bottom = 22 + 12
	var main_hover := main.duplicate() as StyleBoxFlat
	main_hover.bg_color = P.RED.lightened(0.06)
	var main_pressed := main.duplicate() as StyleBoxFlat
	main_pressed.border_width_bottom = 4
	main_pressed.border_width_top = 8
	main_pressed.border_color = P.RED_DARK
	main_pressed.bg_color = P.RED.darkened(0.08)
	var main_disabled := main.duplicate() as StyleBoxFlat
	main_disabled.bg_color = Color("#B9AFA2")
	main_disabled.border_color = Color("#8E857A")
	_variation(t, "MainButton", "Button")
	_button(t, "MainButton", anton, P.TEXT_BUTTON, P.WHITE, main, main_hover, main_pressed, main_disabled)
	t.set_color("font_disabled_color", "MainButton", Color(1, 1, 1, 0.8))

	# Second button: two thin blue outlines, no fill.
	var second := DoubleOutlineStyle.new()
	second.color = P.INK
	_set_content(second, 40, 22)
	var second_pressed := second.duplicate() as DoubleOutlineStyle
	second_pressed.color = P.NIGHT_INK
	second_pressed.outer_width = 6.0
	var second_disabled := second.duplicate() as DoubleOutlineStyle
	second_disabled.color = P.INK_FAINT
	_variation(t, "SecondButton", "Button")
	_button(t, "SecondButton", anton, P.TEXT_BODY, P.INK, second, second, second_pressed, second_disabled)

	# Link button: handwritten and underlined (underline is on by default).
	t.set_font("font", "LinkButton", hand)
	t.set_font_size("font_size", "LinkButton", P.TEXT_BODY)
	t.set_color("font_color", "LinkButton", P.INK)
	t.set_color("font_hover_color", "LinkButton", P.NIGHT_INK)
	t.set_color("font_pressed_color", "LinkButton", P.RED_INK)
	t.set_color("font_focus_color", "LinkButton", P.NIGHT_INK)
	t.set_color("font_disabled_color", "LinkButton", Color(P.INK, 0.45))
	t.set_constant("underline_spacing", "LinkButton", 4)
	t.set_stylebox("focus", "LinkButton", _focus_ring(10))

	# Card: white, large rounded corners, soft shadow, thicker bottom edge.
	var card := _flat(P.CARD_WHITE, 40)
	card.border_color = P.CARD_EDGE
	card.border_width_bottom = 10
	card.shadow_color = P.SHADOW
	card.shadow_size = 30
	card.shadow_offset = Vector2(0, 12)
	_set_content(card, 48, 40)
	_variation(t, "Card", "PanelContainer")
	t.set_stylebox("panel", "Card", card)

	# Separators on paper.
	var line := StyleBoxLine.new()
	line.color = P.INK_FAINT
	line.thickness = 2
	t.set_stylebox("separator", "HSeparator", line)
	t.set_constant("separation", "HSeparator", 24)

	# Containers
	t.set_constant("separation", "VBoxContainer", 20)
	t.set_constant("separation", "HBoxContainer", 20)

	var err := ResourceSaver.save(t, "res://ui/theme.tres")
	print("THEME saved: ", error_string(err))
	quit(0 if err == OK else 1)


func _label(t: Theme, type: String, font: Font, size: int, color: Color) -> void:
	t.set_font("font", type, font)
	t.set_font_size("font_size", type, size)
	t.set_color("font_color", type, color)


func _variation(t: Theme, name: String, base: String) -> void:
	t.set_type_variation(name, base)


func _button(t: Theme, type: String, font: Font, size: int, color: Color, normal: StyleBox, hover: StyleBox, pressed: StyleBox, disabled: StyleBox) -> void:
	t.set_font("font", type, font)
	t.set_font_size("font_size", type, size)
	for c in ["font_color", "font_hover_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, type, color)
	t.set_color("font_pressed_color", type, color)
	t.set_color("font_disabled_color", type, Color(color, 0.45))
	t.set_stylebox("normal", type, normal)
	t.set_stylebox("hover", type, hover)
	t.set_stylebox("pressed", type, pressed)
	t.set_stylebox("hover_pressed", type, pressed)
	t.set_stylebox("disabled", type, disabled)
	t.set_stylebox("focus", type, _focus_ring(14))


## A gold ring drawn around a focused control, for keyboard and gamepad players.
func _focus_ring(radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = P.GOLD
	s.set_border_width_all(6)
	s.set_corner_radius_all(radius)
	s.set_expand_margin_all(8)
	return s


func _flat(color: Color, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.anti_aliasing = true
	return s


func _set_content(s: StyleBox, h: float, v: float) -> void:
	s.content_margin_left = h
	s.content_margin_right = h
	s.content_margin_top = v
	s.content_margin_bottom = v
