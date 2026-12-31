class_name PenPickerScreen
extends CardScreen
## Pen Picker (Plan/Screens/Pen Picker.md). First everybody with their pen; tapping one opens
## the pens, and tapping a pen takes it and comes back. Two players may take the same pen:
## the bands on the desk are in the players' colours. The pens come from the files in
## data/pens, and each player's pen is remembered (LocalGroup).

const GAP := 20.0
const SEAT := Vector2(250, 330)
const PEN := Vector2(250, 300)

## The tests start the match on an empty screen.
static var match_screen := &"match_desk"

var seats: Array[SeatTile] = []
var pen_tiles: Array[PenTile] = []
var start_button: PaperButton
var back_link: LinkButton
var heading: Label
## Whose pen is being picked, or -1 on the first card.
var picking := -1

var _box: VBoxContainer
var _grid: GridContainer


func _ready() -> void:
	_box = start_card()
	_show_everyone(0)
	Motion.pop_in(card)


func _clear() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	seats.clear()
	pen_tiles.clear()
	start_button = null


func _top(left: String, right: String, title: String) -> void:
	var top := HBoxContainer.new()
	_box.add_child(top)
	var l := caps(left)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(l)
	top.add_child(caps(right))
	heading = Label.new()
	heading.theme_type_variation = &"HeadingLabel"
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(heading)
	_grid = GridContainer.new()
	_grid.name = "Grid"
	_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_grid.add_theme_constant_override("h_separation", int(GAP))
	_grid.add_theme_constant_override("v_separation", int(GAP))
	_box.add_child(_grid)


func _show_everyone(focus_seat := -1) -> void:
	_clear()
	picking = -1
	var n := LocalGroup.count()
	_top("%d players" % n, "first to %d" % GameRules.rounds_to_win(n), "Everyone got a pen?")
	var pens := LocalGroup.pens()
	for p in n:
		var tile := SeatTile.new()
		tile.name = "Seat%d" % (p + 1)
		tile.custom_minimum_size = SEAT
		tile.setup(p, PenCollection.pen_data(pens[p]))
		tile.pressed.connect(pick_for.bind(p))
		_grid.add_child(tile)
		seats.append(tile)
	start_button = PaperButton.new()
	start_button.name = "Start"
	start_button.kind = PaperButton.Kind.MAIN
	start_button.text = "Start the match"
	start_button.pressed.connect(start)
	_box.add_child(start_button)
	_add_back()
	_layout()
	(seats[focus_seat] if focus_seat > 0 else start_button).grab_focus.call_deferred()


## The pens, for one player.
func pick_for(seat: int) -> void:
	_clear()
	picking = seat
	_top("tap a pen", PlayerCard.default_name(seat), "%s, take your pen" % LocalGroup.display_name(seat))
	heading.add_theme_color_override("font_color", Palette.PLAYER_COLORS[seat])
	var now := LocalGroup.pens()[seat]
	var first: PenTile = null
	for id in PenCollection.local_pens():
		var tile := PenTile.make(PenCollection.pen_data(id), id == now)
		tile.custom_minimum_size = PEN
		tile.pressed.connect(take.bind(id))
		_grid.add_child(tile)
		pen_tiles.append(tile)
		if tile.chosen or first == null:
			first = tile
	_add_back()
	_layout()
	first.grab_focus.call_deferred()


func take(pen_id: StringName) -> void:
	var seat := picking
	LocalGroup.set_pen(seat, pen_id)
	Sound.play(&"tin")
	_show_everyone(seat)


func start() -> void:
	MatchSave.clear()                 # a new match really starts now
	App.next_match = LocalGroup.to_setup()
	App.show_screen(match_screen)


## From the pens to everybody; from there to who is playing.
func back() -> void:
	if picking >= 0:
		_show_everyone(picking)
	else:
		App.show_screen(&"local_players")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


func _add_back() -> void:
	back_link = link("back", back)
	back_link.name = "BackLink"
	back_link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_box.add_child(back_link)


## Three in a row on an upright screen. On a wide one: everybody, or the pens in two rows.
func _layout() -> void:
	if _grid:
		var n := _grid.get_child_count()
		_grid.columns = 3
		if size.x > size.y:
			_grid.columns = n if picking < 0 else maxi(4, ceili(n / 2.0))
	super._layout()


## A player with the pen they have, as one button.
class SeatTile:
	extends Button
	var pen: PenData
	var portrait: Portrait

	func _init() -> void:
		focus_mode = Control.FOCUS_ALL
		for s in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus", &"disabled"]:
			add_theme_stylebox_override(s, StyleBoxEmpty.new())
		button_down.connect(func() -> void: Motion.press(self))
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func setup(seat: int, pen_data: PenData) -> void:
		pen = pen_data
		portrait = Portrait.new()
		portrait.player_name = LocalGroup.display_name(seat)
		portrait.color = Palette.PLAYER_COLORS[seat]
		portrait.face = Faces.texture(LocalGroup.face(seat))
		portrait.active = true
		portrait.custom_minimum_size = Vector2(150, 172)
		portrait.position = Vector2(50, 10)
		add_child(portrait)
		portrait.size = Vector2(150, 172)
		tooltip_text = "%s: %s" % [portrait.player_name, pen.display_name]

	func _draw() -> void:
		var box := StyleBoxFlat.new()
		box.bg_color = Palette.WHITE
		box.set_corner_radius_all(18)
		box.set_border_width_all(5 if has_focus() else 2)
		box.border_color = Palette.GOLD if has_focus() else Color(Palette.INK, 0.3)
		draw_style_box(box, Rect2(Vector2.ZERO, size))
		if pen.icon:
			draw_texture_rect(pen.icon, Rect2(20, 184, size.x - 40, (size.x - 40) * 0.25), false)
		var font: Font = load("res://fonts/patrick_hand_regular.ttf")
		var lines := [[pen.display_name, 38, Palette.NIGHT_INK, 270.0], ["change", 34, Palette.RED_INK, 310.0]]
		for l in lines:
			var w := font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[1]).x
			var at := Vector2((size.x - w) * 0.5, l[3])
			draw_string(font, at, l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, l[1], l[2])
			if l[0] == "change":
				draw_line(at + Vector2(0, 5), at + Vector2(w, 5), l[2], 2.0)
