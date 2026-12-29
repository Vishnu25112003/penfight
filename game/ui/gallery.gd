extends Control
## Every Look and Feel component on one screen, for checking by eye and by test.
## Run: godot res://ui/gallery.tscn

const THEME := preload("res://ui/theme.tres")

var main_button: PaperButton
var chit: Chit
var columns: GridContainer
var scroll: ScrollContainer
var _margin: MarginContainer
var _motion_targets: Array[Control] = []


func _ready() -> void:
	theme = THEME
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color("#5b4632")          # stands in for the dim classroom desk
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	_margin = MarginContainer.new()
	_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_margin)
	columns = GridContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("h_separation", 64)
	columns.add_theme_constant_override("v_separation", 72)
	_margin.add_child(columns)

	columns.add_child(_build_page())
	columns.add_child(_build_card())
	columns.add_child(_build_motion_card())

	chit = Chit.new()
	chit.text = "player 2's turn · Needle"
	chit.anchor_left = 0.5
	chit.anchor_right = 0.5
	chit.anchor_top = 1.0
	chit.anchor_bottom = 1.0
	chit.grow_horizontal = Control.GROW_DIRECTION_BOTH
	chit.grow_vertical = Control.GROW_DIRECTION_BEGIN
	chit.offset_bottom = -40
	add_child(chit)

	resized.connect(_relayout)
	_relayout()
	main_button.grab_focus()


func _relayout() -> void:
	var wide := size.x > size.y
	columns.columns = 3 if wide and size.x >= 2800 else (2 if wide else 1)
	var ins := ScreenFit.safe_insets(get_window()) if is_inside_tree() else Vector4.ZERO
	_margin.add_theme_constant_override("margin_left", 48 + int(ins.x))
	_margin.add_theme_constant_override("margin_top", 64 + int(ins.y))
	_margin.add_theme_constant_override("margin_right", 48 + int(ins.z))
	_margin.add_theme_constant_override("margin_bottom", 260 + int(ins.w))   # room for the chit


func _build_page() -> Control:
	var page := NotebookPage.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	page.add_child(box)
	box.add_child(_label(Logo.NAME, &"HeadingLabel"))
	box.add_child(_caps("Notebook page"))
	var body := _label("Flick your pen. Knock the others off the desk. Last pen on the desk wins the round.", &"")
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(body)
	box.add_child(_label("Second-level text in soft ink.", &"SoftLabel"))
	box.add_child(_label("3 – 2", &"BigLabel"))
	var league := _label("LEAGUE TABLE · ARCHIVO", &"LeagueLabel")
	box.add_child(league)
	box.add_child(_link("How to play"))
	box.add_child(_caps("Icons, tape and stamp"))
	var icons := HFlowContainer.new()
	icons.name = "Icons"
	for k in Icons.Kind.values():
		var v := IconView.new()
		v.kind = k
		v.custom_minimum_size = Vector2(72, 72)
		icons.add_child(v)
	var tape := Tape.new()
	icons.add_child(tape)
	var stamp := StampView.new()
	icons.add_child(stamp)
	box.add_child(icons)
	return page


class StampView extends Control:
	func _ready() -> void:
		custom_minimum_size = Vector2(170, 80)

	func _draw() -> void:
		Stamp.draw(self, size * 0.5, "KEPT", 40, Palette.RED)


func _build_card() -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = &"Card"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	card.add_child(box)
	box.add_child(_label("BUTTONS", &"HeadingLabel"))
	box.add_child(_caps("Normal, pressed, disabled"))

	main_button = _button("PLAY", PaperButton.Kind.MAIN)
	box.add_child(main_button)
	var held := _button("PRESSED", PaperButton.Kind.MAIN)
	held.toggle_mode = true
	held.button_pressed = true
	box.add_child(held)
	var off := _button("LOCKED", PaperButton.Kind.MAIN)
	off.disabled = true
	box.add_child(off)
	box.add_child(HSeparator.new())
	box.add_child(_button("PASS AND PLAY", PaperButton.Kind.SECOND))
	var held2 := _button("PRESSED", PaperButton.Kind.SECOND)
	held2.toggle_mode = true
	held2.button_pressed = true
	box.add_child(held2)
	var off2 := _button("LOCKED", PaperButton.Kind.SECOND)
	off2.disabled = true
	box.add_child(off2)
	box.add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.add_child(_button("Small", PaperButton.Kind.SMALL))
	var off3 := _button("Off", PaperButton.Kind.SMALL)
	off3.disabled = true
	row.add_child(off3)
	box.add_child(row)
	box.add_child(_link("Settings"))
	var off_link := _link("Locked link")
	off_link.disabled = true
	box.add_child(off_link)
	return card


func _build_motion_card() -> Control:
	var card := PanelContainer.new()
	card.theme_type_variation = &"Card"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	card.add_child(box)
	box.add_child(_label("MOTION", &"HeadingLabel"))
	var reduce := CheckButton.new()
	reduce.text = "Reduce motion"
	reduce.custom_minimum_size.y = 136
	reduce.add_theme_color_override("font_color", Palette.INK)
	reduce.add_theme_color_override("font_pressed_color", Palette.INK)
	reduce.add_theme_color_override("font_hover_color", Palette.NIGHT_INK)
	reduce.add_theme_color_override("font_focus_color", Palette.NIGHT_INK)
	reduce.add_theme_color_override("font_hover_pressed_color", Palette.NIGHT_INK)
	reduce.button_pressed = Motion.reduce_motion
	reduce.toggled.connect(func(on: bool) -> void:
		Motion.reduce_motion = on
		_retilt())
	box.add_child(reduce)
	var stamp := _label("WINNER", &"BigLabel")
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(stamp)
	var actions := {
		"Pop in": func() -> void: Motion.pop_in(card),
		"Slide in": func() -> void: Motion.slide_in(card, Vector2(0, 600)),
		"Stamp": func() -> void: Motion.stamp(stamp),
		"Shake": func() -> void: Motion.shake(card),
	}
	var grid := GridContainer.new()
	grid.columns = 2
	for name: String in actions:
		var b := _button(name, PaperButton.Kind.SMALL)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(actions[name])
		grid.add_child(b)
	box.add_child(grid)
	var swatches := HFlowContainer.new()
	for c in [Palette.INK, Palette.RED, Palette.TEAM_RED, Palette.TEAM_BLUE, Palette.GREEN_INK, Palette.TIN, Palette.GOLD, Palette.NIGHT_INK]:
		var r := ColorRect.new()
		r.color = c
		r.custom_minimum_size = Vector2(72, 72)
		swatches.add_child(r)
	box.add_child(swatches)
	return card


func _retilt() -> void:
	for n in find_children("*", "", true, false):
		if n is NotebookPage:
			Motion.tilt(n, n.tilt_degrees)
		elif n is Chit:
			Motion.tilt(n, n.tilt_degrees)
		elif n is PaperButton:
			n.kind = n.kind


func _label(text: String, variation: StringName) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	return l


func _button(text: String, kind: PaperButton.Kind) -> PaperButton:
	var b := PaperButton.new()
	b.text = text
	b.kind = kind
	return b


func _link(text: String) -> LinkButton:
	var l := LinkButton.new()
	l.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
	l.text = text
	l.custom_minimum_size.y = 136     # 48 dp touch target even though the text is small
	l.focus_mode = Control.FOCUS_ALL
	return l


func _caps(text: String) -> Label:
	var l := _label(text, &"TinyCapsLabel")
	l.uppercase = true
	return l
