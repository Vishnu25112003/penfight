class_name HowToPlay
extends InfoScreen
## How to Play (Plan/Screens/Info Pages.md): four picture cards: the goal, the flick,
## turns, and going out. Everything is drawn in code, so it works offline. Next and back
## buttons, a swipe, or the arrow keys move between cards; the last card starts a match.

## [title, text]. Our own words; the numbers come from GameRules.
const CARDS := [
	["KNOCK THEIRS OFF", "Everyone has a pen on the desk. Knock the other pens off the edge. The last pen left on the desk takes the round."],
	["PULL BACK, LET GO", "Touch your pen and pull back, away from where you want it to go. Let go to flick it. The further you pull, the harder it goes."],
	["ONE FLICK EACH", "Players take turns, one flick each. Each round a different player goes first."],
	["STAY ON THE DESK", "If your own pen goes off, you are out of the round. First to %d rounds wins the match (first to %d with 4 or more players)."],
]
const SWIPE := 80.0

var index := 0
var picture: CardPicture
var card_title: Label
var card_text: Label
var counter: Label
var prev_button: PaperButton
var next_button: PaperButton
var _drag_from := Vector2.INF


static func card_text_for(i: int) -> String:
	var text: String = CARDS[i][1]
	if text.contains("%d"):
		text = text % [GameRules.rounds_to_win(2), GameRules.rounds_to_win(4)]
	return text


func _title() -> String:
	return "HOW TO PLAY"


func _build() -> void:
	counter = _text("", Palette.TEXT_SMALL, Palette.INK_SOFT)
	counter.name = "Counter"
	content.add_child(counter)
	picture = CardPicture.new()
	picture.name = "Picture"
	picture.custom_minimum_size = Vector2(0, 460)
	content.add_child(picture)
	card_title = _text("", 60, Palette.INK)
	card_title.name = "CardTitle"
	content.add_child(card_title)
	card_text = _text("", Palette.TEXT_BODY, Palette.INK_SOFT)
	card_text.name = "CardText"
	content.add_child(card_text)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 22)
	prev_button = PaperButton.new()
	prev_button.name = "PrevButton"
	prev_button.kind = PaperButton.Kind.SECOND
	prev_button.text = "Back"
	prev_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev_button.pressed.connect(func() -> void: show_card(index - 1))
	buttons.add_child(prev_button)
	next_button = PaperButton.new()
	next_button.name = "NextButton"
	next_button.kind = PaperButton.Kind.MAIN
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.pressed.connect(_next)
	buttons.add_child(next_button)
	content.add_child(buttons)
	show_card(0)


func _focus_target() -> Control:
	return next_button


func show_card(i: int) -> void:
	index = clampi(i, 0, CARDS.size() - 1)
	counter.text = "%d of %d" % [index + 1, CARDS.size()]
	card_title.text = CARDS[index][0]
	card_text.text = card_text_for(index)
	picture.card = index
	picture.queue_redraw()
	prev_button.disabled = index == 0
	prev_button.modulate.a = 0.4 if index == 0 else 1.0
	next_button.text = "Let's play" if index == CARDS.size() - 1 else "Next"
	if is_inside_tree() and not Motion.reduce_motion:
		Motion.fade_in(picture)


func _next() -> void:
	if index < CARDS.size() - 1:
		show_card(index + 1)
	else:
		App.show_screen(HomeScreen.local_target() if App.has_screen(&"home_screen") else &"match_desk")


## Android back: the card before, or home from the first card.
func back() -> void:
	if index > 0 and not back_link.has_focus():
		show_card(index - 1)
	else:
		super.back()


func _gui_input(event: InputEvent) -> void:
	_swipe(event)


func _input(event: InputEvent) -> void:
	_swipe(event)
	if event.is_action_pressed(&"ui_right") and index < CARDS.size() - 1:
		show_card(index + 1)
	elif event.is_action_pressed(&"ui_left") and index > 0:
		show_card(index - 1)


func _swipe(event: InputEvent) -> void:
	var pressed := false
	var released := false
	var at := Vector2.ZERO
	if event is InputEventScreenTouch:
		pressed = event.pressed
		released = not event.pressed
		at = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = event.pressed
		released = not event.pressed
		at = event.position
	if pressed:
		_drag_from = at
	elif released and _drag_from != Vector2.INF:
		var d := at - _drag_from
		_drag_from = Vector2.INF
		if absf(d.x) > SWIPE and absf(d.x) > absf(d.y) * 1.5:
			show_card(index + (1 if d.x < 0 else -1))


## The card's picture: the desk from above with pens, drawn in ink.
class CardPicture:
	extends Control

	var card := 0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var desk := Rect2(r.position + r.size * Vector2(0.18, 0.1), r.size * Vector2(0.64, 0.8))
		draw_rect(desk, Color("#C99A5B"))
		draw_rect(desk, Palette.INK, false, 4.0)
		var a := Palette.PLAYER_COLORS[0]
		var b := Palette.PLAYER_COLORS[1]
		var c := Palette.PLAYER_COLORS[2]
		match card:
			0:
				_pen(desk.get_center() + Vector2(-90, 30), -0.3, a)
				_pen(Vector2(desk.end.x + 40, desk.position.y + 90), 1.1, b)
				_arrow(desk.get_center() + Vector2(-40, 10), Vector2(desk.end.x - 10, desk.position.y + 100), Palette.RED_INK)
				_cross(Vector2(desk.end.x + 40, desk.position.y + 90), Palette.RED_INK)
			1:
				var pen := desk.get_center() + Vector2(0, 30)
				_pen(pen, 0.0, a)
				var finger := pen + Vector2(-150, 110)
				_dashes(pen, finger, Palette.INK)
				draw_circle(finger, 24, Color(Palette.RED_INK, 0.85))
				_arrow(pen + Vector2(40, -30), pen + Vector2(190, -140), Palette.RED_INK)
			2:
				var spots := [desk.get_center() + Vector2(-130, -60), desk.get_center() + Vector2(120, -40), desk.get_center() + Vector2(0, 110)]
				var colors := [a, b, c]
				for i in 3:
					_pen(spots[i], 0.4 * i, colors[i])
					_number(spots[i] + Vector2(0, -62), i + 1, colors[i])
			3:
				_pen(desk.get_center() + Vector2(-60, -20), 0.2, b)
				var out := Vector2(desk.position.x - 40, desk.end.y - 80)
				_arrow(desk.get_center() + Vector2(10, 60), out + Vector2(40, -10), Palette.INK)
				_pen(out, -0.9, a)
				_cross(out, Palette.RED_INK)

	func _pen(at: Vector2, angle: float, color: Color) -> void:
		var d := Vector2(cos(angle), sin(angle)) * 80.0
		draw_line(at - d, at + d, color, 20.0)
		draw_line(at + d, at + d * 1.25, Palette.INK, 8.0)
		draw_circle(at - d, 10.0, color)

	func _arrow(from: Vector2, to: Vector2, color: Color) -> void:
		draw_line(from, to, color, 6.0)
		var dir := (to - from).normalized()
		var side := dir.orthogonal()
		draw_colored_polygon(PackedVector2Array([to + dir * 14.0, to - dir * 24.0 + side * 16.0, to - dir * 24.0 - side * 16.0]), color)

	func _dashes(from: Vector2, to: Vector2, color: Color) -> void:
		draw_dashed_line(from, to, color, 5.0, 16.0)

	func _cross(at: Vector2, color: Color) -> void:
		draw_line(at + Vector2(-30, -30), at + Vector2(30, 30), color, 8.0)
		draw_line(at + Vector2(-30, 30), at + Vector2(30, -30), color, 8.0)

	func _number(at: Vector2, n: int, color: Color) -> void:
		draw_circle(at, 26.0, Palette.PAPER_LIGHT)
		draw_arc(at, 26.0, 0.0, TAU, 32, color, 4.0)
		var font := get_theme_default_font()
		var fs := 34
		var s := font.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(font, at + Vector2(-s.x * 0.5, font.get_ascent(fs) * 0.5 - 4), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)
