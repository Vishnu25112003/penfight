class_name InfoScreen
extends Control
## Shared by the info pages (How to Play, Credits; Plan/Screens/Info Pages.md): a notebook
## page over the darkened room, a heading, a "back" link, and content that scrolls when it
## is taller than the screen. Back (Android, Escape or the link) goes to the home screen.

const PAGE_MAX := 1100.0
const EDGE := 28.0

var dim: ColorRect
var scroll: ScrollContainer
var column: VBoxContainer
var page: NotebookPage
var content: VBoxContainer
var heading: Label
var back_link: LinkButton
var _age := 0.0


## Override: the heading text.
func _title() -> String:
	return ""


## Override: fill `content`.
func _build() -> void:
	pass


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.05, 0.04, 0.03, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	scroll = ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	# The scroll list sets the column's width, leaving room for its bar when the page is
	# long; a fixed width here made the list 8 px wider than the screen.
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	var top_gap := Control.new()
	top_gap.custom_minimum_size = Vector2(0, EDGE)
	column.add_child(top_gap)
	page = NotebookPage.new()
	page.name = "Page"
	page.tilt_degrees = 0.0
	page.paper_seed = 33
	page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(page)
	var bottom_gap := Control.new()
	bottom_gap.custom_minimum_size = Vector2(0, EDGE)
	column.add_child(bottom_gap)

	content = VBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 22)
	page.add_child(content)
	var head := HBoxContainer.new()
	heading = Label.new()
	heading.name = "Heading"
	heading.text = _title()
	heading.add_theme_font_size_override("font_size", 72)
	heading.add_theme_color_override("font_color", Palette.INK)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	back_link = LinkButton.new()
	back_link.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
	back_link.name = "BackLink"
	back_link.text = "‹ back"
	back_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	back_link.add_theme_color_override("font_color", Palette.RED_INK)
	back_link.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	back_link.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back_link.pressed.connect(back)
	head.add_child(back_link)
	content.add_child(head)
	_build()
	resized.connect(_layout)
	_layout()
	Motion.slide_in(page, Vector2(0, size.y * 0.3))
	_focus_first.call_deferred()


## Override: a narrower page.
func _page_max() -> float:
	return PAGE_MAX


## The first thing to focus for a gamepad; override to choose another.
func _focus_target() -> Control:
	return back_link


func _focus_first() -> void:
	if is_inside_tree() and _focus_target():
		_focus_target().grab_focus()


func back() -> void:
	App.show_screen(App.HOME if App.has_screen(App.HOME) else &"match_desk")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


func _process(delta: float) -> void:
	_age += delta


func is_still() -> bool:
	return _age > 0.6


func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	scroll.position = Vector2(insets.x, insets.y)
	scroll.size = Vector2(size.x - insets.x - insets.z, size.y - insets.y - insets.w)
	var w := minf(scroll.size.x - EDGE * 2.0, _page_max())
	page.custom_minimum_size = Vector2(w, scroll.size.y - EDGE * 2.0)


## A paragraph that wraps.
func _text(text: String, font_size := Palette.TEXT_BODY, color := Palette.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l
