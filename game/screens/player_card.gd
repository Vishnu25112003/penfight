class_name PlayerCard
extends Control
## Player Card (Plan/Screens/Player Card.md): a name and a face for one player, on a white
## card over the dark desk. It only asks and reports: Local Players opens it with
## PlayerCard.open() and keeps what `accepted` gives back. An empty name means the default
## ("player 3"). The card stays above the phone keyboard; when there is little room it
## folds away the faces first, then the portrait, never the name field or the main button.

signal accepted(player_name: String, face_id: StringName)
signal closed()
signal removed()

const CARD_W := 860.0
const EDGE := 28.0
const PLACEHOLDER := "who is this?"

## Canvas pixels the keyboard covers; tests set it, -1 asks the phone.
var keyboard_override := -1.0

var seat := 0
var color := Palette.NIGHT_INK
var adding := true
var face_id: StringName = &""

var card: PanelContainer
var portrait: Portrait
var name_field: LineEdit
var note: Label
var face_strip: ScrollContainer
var face_buttons: Array[FaceButton] = []
var accept_button: PaperButton
var back_link: LinkButton
var remove_link: LinkButton         # only when can_remove

## Changing a player who may leave the table (more than two are playing).
var can_remove := false

var _start_name := ""
var _top: Control
var _faces_box: Control
var _links: Control
var _keyboard := 0.0


## player_name: "" for the default name. is_new: adding a player, not changing one.
static func open(seat_index: int, player_name: String, face: StringName, is_new: bool) -> PlayerCard:
	var c := PlayerCard.new()
	c.seat = seat_index
	c.color = Palette.PLAYER_COLORS[seat_index % Palette.PLAYER_COLORS.size()]
	c._start_name = player_name
	c.face_id = face if Faces.texture(face) != null else &""
	c.adding = is_new
	return c


static func default_name(seat_index: int) -> String:
	return "player %d" % (seat_index + 1)


func _ready() -> void:
	name = "PlayerCard"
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
	box.add_theme_constant_override("separation", 20)
	card.add_child(box)

	_top = _caps(default_name(seat))
	box.add_child(_top)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 36)
	box.add_child(row)
	portrait = Portrait.new()
	portrait.name = "Portrait"
	portrait.color = color
	portrait.custom_minimum_size = Vector2(230, 274)
	portrait.active = true
	row.add_child(portrait)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 6)
	row.add_child(col)
	col.add_child(_caps("name"))
	name_field = _make_field()
	col.add_child(name_field)
	note = Label.new()
	note.name = "Note"
	note.text = " "
	note.add_theme_font_size_override("font_size", Palette.TEXT_TINY)
	note.add_theme_color_override("font_color", Palette.RED_INK)
	col.add_child(note)

	var faces := VBoxContainer.new()
	_faces_box = faces
	faces.add_theme_constant_override("separation", 10)
	box.add_child(faces)
	faces.add_child(_caps("pick a face"))
	face_strip = ScrollContainer.new()
	face_strip.name = "FaceStrip"
	face_strip.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	face_strip.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	face_strip.follow_focus = true
	face_strip.custom_minimum_size.y = FaceButton.SIDE
	faces.add_child(face_strip)
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 14)
	face_strip.add_child(strip)
	for id in Faces.PLAYERS:
		var b := FaceButton.new()
		b.name = "Face_%s" % id
		b.face_id = id
		b.face = Faces.texture(id)
		b.color = color
		b.set_pressed_no_signal(id == face_id)
		b.toggled.connect(_on_face.bind(id))
		strip.add_child(b)
		face_buttons.append(b)

	accept_button = PaperButton.new()
	accept_button.name = "Accept"
	accept_button.kind = PaperButton.Kind.MAIN
	accept_button.text = "Give them a seat" if adding else "Keep it"
	accept_button.pressed.connect(accept)
	box.add_child(accept_button)
	var links := HBoxContainer.new()
	_links = links
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	links.add_theme_constant_override("separation", 80)
	box.add_child(links)
	if can_remove:
		remove_link = _link("take them off", func() -> void: removed.emit())
		remove_link.name = "RemoveLink"
		remove_link.add_theme_color_override("font_color", Palette.RED_INK)
		links.add_child(remove_link)
	back_link = _link("back", back)
	back_link.name = "BackLink"
	links.add_child(back_link)

	_show_player()
	resized.connect(_layout)
	card.minimum_size_changed.connect(_layout)
	_layout()
	Motion.pop_in(card)
	_focus_first.call_deferred()


## With a real keyboard the name is ready to type in. On a phone that would throw the
## keyboard over the faces at once, so there the button has the focus until a tap.
func _focus_first() -> void:
	if is_inside_tree():
		(accept_button if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else name_field).grab_focus()


func _process(_delta: float) -> void:
	var k := _keyboard_height()
	if absf(k - _keyboard) > 1.0:
		_keyboard = k
		_layout()


## The name as it will be kept: what was typed, or the default when that is empty.
func chosen_name() -> String:
	var n := NameCheck.clean(name_field.text)
	return n if n != "" else default_name(seat)


func accept() -> void:
	if NameCheck.is_rude(name_field.text):
		note.text = "Pick a kinder name."
		_layout()
		Motion.shake(name_field)
		return
	Sound.play(&"paper")
	accepted.emit(chosen_name(), face_id)


func back() -> void:
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


## Tapping the chosen face again takes it off.
func _on_face(on: bool, id: StringName) -> void:
	face_id = id if on else &""
	for b in face_buttons:
		b.set_pressed_no_signal(b.face_id == face_id)
		b.queue_redraw()
	_show_player()


func _on_typed(text: String) -> void:
	note.text = " "
	var short := NameCheck.shorten(text)
	if short != text:
		var caret := name_field.caret_column
		name_field.text = short
		name_field.caret_column = mini(caret, short.length())
	_show_player()


func _show_player() -> void:
	portrait.player_name = chosen_name()
	portrait.face = Faces.texture(face_id)


func _keyboard_height() -> float:
	if keyboard_override >= 0.0:
		return keyboard_override
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return 0.0
	var win := get_window()
	return DisplayServer.virtual_keyboard_get_height() * ScreenFit.canvas_for(win.size).y / maxf(win.size.y, 1.0)


## Middle of the room left above the keyboard, folding parts away until the card fits.
func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var room := Rect2(insets.x, insets.y, size.x - insets.x - insets.z, size.y - insets.y - maxf(insets.w, _keyboard))
	var all := room
	for fold in 3:
		room = all.grow(-EDGE if fold < 2 else -6.0)
		_faces_box.visible = fold < 1
		_top.visible = fold < 2
		portrait.visible = fold < 2
		_links.visible = fold < 2
		note.visible = fold < 2 or note.text != " "
		if card.get_combined_minimum_size().y <= room.size.y:
			break
	var s := Vector2(minf(CARD_W, room.size.x), card.get_combined_minimum_size().y)
	card.size = s
	card.position = room.position + Vector2((room.size.x - s.x) * 0.5, maxf(0.0, (room.size.y - s.y) * 0.5))


func _make_field() -> LineEdit:
	var f := LineEdit.new()
	f.name = "NameField"
	f.text = _start_name if _start_name != default_name(seat) else ""
	f.caret_column = f.text.length()
	f.placeholder_text = PLACEHOLDER
	f.custom_minimum_size = Vector2(0, 110)
	f.add_theme_font_size_override("font_size", 60)
	f.add_theme_color_override("font_color", Palette.INK)
	f.add_theme_color_override("font_placeholder_color", Color(Palette.INK_SOFT, 0.55))
	f.add_theme_color_override("caret_color", Palette.INK)
	var under := StyleBoxFlat.new()
	under.bg_color = Color(1, 1, 1, 0.0)
	under.border_color = color
	under.border_width_bottom = 4
	for st in [&"normal", &"read_only"]:
		f.add_theme_stylebox_override(st, under)
	var focus := under.duplicate() as StyleBoxFlat
	focus.border_width_bottom = 8
	f.add_theme_stylebox_override(&"focus", focus)
	f.text_changed.connect(_on_typed)
	# "Done" on the keyboard puts it away; the faces are back and the button is next.
	f.text_submitted.connect(func(_t: String) -> void: accept_button.grab_focus())
	return f


func _link(text: String, action: Callable) -> LinkButton:
	var l := LinkButton.new()
	l.text = text
	l.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
	l.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	l.pressed.connect(action)
	return l


func _caps(text: String) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"TinyCapsLabel"
	l.uppercase = true
	l.text = text
	l.add_theme_color_override("font_color", Palette.INK_SOFT)
	return l
