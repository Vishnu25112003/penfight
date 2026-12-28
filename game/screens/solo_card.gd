class_name SoloCard
extends PanelContainer
## The solo card on the home screen (Plan/Screens/Home Screen.md): a card taped to the page
## with the prize pen, how many rivals are beaten (a stamp and a row of dots ending in a
## trophy) and a red button that opens Solo Entry, or goes straight on for a player who
## already has a name. Progress comes from SoloProgress.

const TITLE := "PLAY SOLO"
const LINE := "Eleven classmates stand between you and the prize pen."

signal start

var beaten := 0:
	set(v):
		beaten = v
		_refresh()
## Short screens: a smaller card without the line, so Start solo shows without scrolling.
var compact := false:
	set(v):
		compact = v
		_refresh()
var title_label: Label
var line_label: Label
var stamp_view: StampView
var dots: Dots
var button: PaperButton


func _ready() -> void:
	theme_type_variation = &"Card"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	box.add_child(top)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 4)
	top.add_child(words)
	var title := Label.new()
	title_label = title
	title.name = "Title"
	title.text = TITLE
	title.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Palette.INK)
	words.add_child(title)
	var line := Label.new()
	line_label = line
	line.name = "Line"
	line.text = LINE
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	line.add_theme_color_override("font_color", Palette.INK_SOFT)
	words.add_child(line)
	stamp_view = StampView.new()
	stamp_view.name = "Stamp"
	words.add_child(stamp_view)
	var prize := TextureRect.new()
	prize.name = "Prize"
	var data := PenCollection.pen_data(PenCollection.PRIZE)
	prize.texture = data.icon if data else null
	prize.custom_minimum_size = Vector2(120, 0)
	prize.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prize.size_flags_stretch_ratio = 0.7
	prize.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prize.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(prize)
	dots = Dots.new()
	dots.name = "Dots"
	box.add_child(dots)
	button = PaperButton.new()
	button.name = "Start"
	button.text = "Start solo"
	button.pressed.connect(func() -> void: start.emit())
	box.add_child(button)
	beaten = SoloProgress.beaten()


func _refresh() -> void:
	if title_label:
		title_label.add_theme_font_size_override("font_size", 48 if compact else 64)
		line_label.visible = not compact
		dots.custom_minimum_size.y = 44.0 if compact else 60.0
		stamp_view.custom_minimum_size.y = 52.0 if compact else 64.0
	if stamp_view:
		stamp_view.text = "CHAMPION" if SoloProgress.is_champion() else "%d OF %d BEATEN" % [beaten, RivalData.LADDER.size()]
		stamp_view.queue_redraw()
	if dots:
		dots.beaten = beaten
		dots.queue_redraw()


## "0 OF 11 BEATEN" pressed on the card like a rubber stamp.
class StampView:
	extends Control
	var text := ""

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var font: Font = load("res://fonts/anton_regular.ttf")
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		Stamp.draw(self, Vector2(w * 0.5 + 24, size.y * 0.5), text, 34, Palette.RED, -4.0, Color(1, 1, 1, 0.0))


## One dot for each rival, filled when beaten, then a trophy.
class Dots:
	extends Control
	var beaten := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(0, 60)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var n := RivalData.LADDER.size()
		var trophy := size.y
		var step := (size.x - trophy - 20.0) / float(n)
		var y := size.y * 0.5
		draw_line(Vector2(step * 0.5, y), Vector2(size.x - trophy, y), Palette.INK_SOFT, 3.0, true)
		for i in n:
			var c := Vector2(step * (i + 0.5), y)
			draw_circle(c, 13.0, Palette.PAPER if i >= beaten else Palette.INK, true, -1.0, true)
			draw_circle(c, 13.0, Palette.INK, false, 3.0, true)
		Icons.draw(self, Icons.Kind.TROPHY, Rect2(Vector2(size.x - trophy, 0), Vector2(trophy, trophy)), Palette.INK)
