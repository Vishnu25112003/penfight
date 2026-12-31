class_name HomeMenu
extends Control
## The paper drop-down under ≡ on the home screen (Plan/Screens/Home Menu.md): sound in
## three groups, reduce motion and vibration. Every switch takes effect at once and is
## kept (Settings). Rows for pages not built yet (class ranking, feedback, privacy,
## support) show once their screens exist. Closes on a tap outside, back and Escape.

signal closed

const WIDTH := 660.0
const ANTON := preload("res://fonts/anton_regular.ttf")

## [section, key or screen, name, line]. A key is a Settings switch; a screen is a link
## that shows only when App.has_screen(screen).
const ROWS := [
	["", &"class_ranking", "the class ranking", ""],
	["", &"feedback", "feedback", "a problem or an idea"],
	["SOUND", &"room", "room", "fans, chatter and the bell"],
	["SOUND", &"game", "game sounds", "pens, chalk and paper"],
	["SOUND", &"crowd", "crowd", "cheers and groans from the class"],
	["MOVING", &"reduce_motion", "reduce motion", "fewer slides, shakes and slow motion"],
	["MOVING", &"vibration", "vibration", "a light buzz as you pull back"],
	["MOVING", &"battery_saver", "battery saver", "fewer pictures, longer battery"],
	["", &"privacy", "privacy", ""],
	["", &"terms", "terms", ""],
	["", &"support", "support", ""],
]

var panel: Control
var scroll: ScrollContainer
var box: VBoxContainer
var switches := {}              # key -> PaperSwitch
var links := {}                 # screen -> Button
var anchor_top_right := Vector2.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP      # a tap outside the panel closes it
	panel = MenuPaper.new()
	panel.name = "Panel"
	panel.mouse_filter = Control.MOUSE_FILTER_STOP   # a tap on the paper is not a tap outside
	add_child(panel)
	# Short screens (landscape): the list scrolls inside the paper.
	scroll = TouchScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	box = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	scroll.add_child(box)
	var section := ""
	for r in ROWS:
		var key: StringName = r[1]
		var is_switch := Settings.DEFAULTS.has(key)
		if not is_switch and not App.has_screen(key):
			continue
		if key in [&"privacy", &"terms"] and not LegalScreen.may_show(key):
			continue
		if r[0] != section:
			section = r[0]
			box.add_child(_section(section))
		if is_switch:
			var row := PaperSwitch.new()
			row.name = String(key).capitalize().replace(" ", "")
			row.setup(r[2], r[3], Settings.is_on(key))
			row.toggled.connect(_on_switch.bind(key))
			box.add_child(row)
			switches[key] = row
		else:
			var link := Button.new()
			link.name = String(key).capitalize().replace(" ", "")
			link.flat = true
			link.text = r[2] + "  ›"
			link.alignment = HORIZONTAL_ALIGNMENT_LEFT
			link.add_theme_color_override("font_color", Palette.INK)
			link.pressed.connect(func() -> void: App.show_screen(key))
			box.add_child(link)
			links[key] = link
	resized.connect(_layout)
	# A row whose words wrap grows after its width is known: measure the paper again.
	box.minimum_size_changed.connect(_layout)
	_layout()
	Motion.slide_in(panel, Vector2(0, -80))
	var first := box.get_children().filter(func(c: Node) -> bool: return c is Button)
	if not first.is_empty():
		(first[0] as Control).grab_focus.call_deferred()


func _on_switch(on: bool, key: StringName) -> void:
	Settings.set_on(key, on)
	if on and key == &"game":
		Sound.play(&"tin")


func close() -> void:
	closed.emit()
	queue_free()


func _gui_input(event: InputEvent) -> void:
	# A tap or click outside the panel.
	if event is InputEventMouseButton and event.pressed or event is InputEventScreenTouch and event.pressed:
		accept_event()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var w := minf(WIDTH, size.x - 40.0)
	var right := anchor_top_right if anchor_top_right != Vector2.ZERO else Vector2(size.x - 20.0 - insets.z, insets.y + 20.0)
	var room := size.y - right.y - insets.w - 20.0
	var pad := MenuPaper.PAD
	box.custom_minimum_size.x = w - pad.x - pad.z
	var h := minf(box.get_combined_minimum_size().y + pad.y + pad.w, room)
	panel.size = Vector2(w, h)
	panel.position = Vector2(clampf(right.x - w, 20.0, size.x - w - 20.0), right.y)


func _section(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", ANTON)
	l.add_theme_font_size_override("font_size", Palette.TEXT_TINY)
	l.add_theme_color_override("font_color", Palette.INK_SOFT)
	l.custom_minimum_size = Vector2(0, 52)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return l


## The panel: a torn paper sheet with a red margin line, holding one child.
class MenuPaper:
	extends Container

	const PAD := Vector4(56, 34, 28, 40)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_SORT_CHILDREN:
			for c in get_children():
				if c is Control:
					fit_child_in_rect(c, Rect2(Vector2(PAD.x, PAD.y), size - Vector2(PAD.x + PAD.z, PAD.y + PAD.w)))
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_colored_polygon(TornPaper.sheet(Rect2(r.position + Vector2(8, 12), r.size), 18.0, 5), Palette.SHADOW)
		draw_colored_polygon(TornPaper.sheet(r, 18.0, 5, false, true), Palette.PAPER)
		draw_line(Vector2(30, 0), Vector2(30, size.y - 10), Palette.MARGIN_RED, 3.0)


## One switch row: name, a short line, and a pill switch on the right. Tap anywhere on it.
class PaperSwitch:
	extends Button

	var name_label: Label
	var line_label: Label

	func setup(title: String, line: String, on: bool) -> void:
		toggle_mode = true
		flat = true
		focus_mode = Control.FOCUS_ALL
		set_pressed_no_signal(on)
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_theme_constant_override("separation", -6)
		words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		words.offset_right = -130
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		name_label = Label.new()
		name_label.text = title
		name_label.add_theme_font_size_override("font_size", Palette.TEXT_BODY)
		name_label.add_theme_color_override("font_color", Palette.INK)
		line_label = Label.new()
		line_label.text = line
		line_label.add_theme_font_size_override("font_size", Palette.TEXT_TINY)
		line_label.add_theme_color_override("font_color", Palette.INK_SOFT)
		line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for l in [name_label, line_label]:
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			words.add_child(l)
		add_child(words)
		words.minimum_size_changed.connect(_fit.bind(words))
		_fit(words)
		toggled.connect(func(_on: bool) -> void: queue_redraw())

	func _fit(words: Control) -> void:
		custom_minimum_size.y = maxf(120.0, words.get_combined_minimum_size().y + 24.0)

	func _draw() -> void:
		if has_focus():
			draw_rect(Rect2(Vector2(-12, 0), size + Vector2(24, 0)), Color(Palette.INK, 0.06))
		# The pill: ink when on, with the knob on the right.
		var pill := Rect2(Vector2(size.x - 104, size.y * 0.5 - 24), Vector2(96, 48))
		var on := button_pressed
		var track := StyleBoxFlat.new()
		track.bg_color = Palette.INK if on else Color(Palette.INK, 0.18)
		track.set_corner_radius_all(24)
		track.border_color = Palette.INK
		track.set_border_width_all(3)
		draw_style_box(track, pill)
		var knob := pill.position + Vector2(pill.size.x - 24 if on else 24, 24)
		draw_circle(knob, 17, Palette.CARD_WHITE)
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Palette.RULE_BLUE, 2.0)
