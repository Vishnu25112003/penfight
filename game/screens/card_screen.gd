class_name CardScreen
extends Control
## Shared by the local set-up pages (Local Players, Pen Picker): one white card in the middle
## of the darkened room.

const EDGE := 28.0
const CARD_W := 860.0

var card: PanelContainer
var _age := 0.0


## Darkens the room and makes the card. Returns the column to fill.
func start_card() -> VBoxContainer:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.05, 0.04, 0.03, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	card = PanelContainer.new()
	card.name = "Card"
	card.theme_type_variation = &"Card"
	add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	card.add_child(box)
	resized.connect(_layout)
	card.minimum_size_changed.connect(_layout)
	return box


func _process(delta: float) -> void:
	_age += delta


## Still once the card is in: the phone can draw at 30 fps (App.STILL_FPS).
func is_still() -> bool:
	return _age > 0.6


## Puts the card in the middle of the safe area.
func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var room := Rect2(insets.x, insets.y, size.x - insets.x - insets.z, size.y - insets.y - insets.w).grow(-EDGE)
	var need := card.get_combined_minimum_size()
	card.size = Vector2(minf(maxf(need.x, CARD_W), room.size.x), need.y)
	card.position = room.position + ((room.size - card.size) * 0.5).max(Vector2.ZERO)


## Gives a control the focus at the end of the frame, unless it is gone by then (a quick
## tap can already have moved on to the next card).
func focus_later(c: Control) -> void:
	_focus_now.call_deferred(c)


func _focus_now(c: Variant) -> void:
	if is_instance_valid(c) and c.is_inside_tree():
		c.grab_focus()


func link(text: String, action: Callable) -> LinkButton:
	var l := LinkButton.new()
	l.text = text
	l.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
	l.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	l.pressed.connect(action)
	return l


func caps(text: String) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"TinyCapsLabel"
	l.uppercase = true
	l.text = text
	l.add_theme_color_override("font_color", Palette.INK_SOFT)
	return l
