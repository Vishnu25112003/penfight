class_name LocalPlayersScreen
extends Control
## Local Players (Plan/Screens/Local Players.md): who is round the phone, 2 to 6 people. Tap
## a portrait to change the name or face, or the dashed card to add somebody (PlayerCard).
## The group is remembered (LocalGroup). The red button goes to Pen Picker once that is
## built; until then it starts the match with the pens handed out.

const EDGE := 28.0
const GAP := 24.0
const TILE := Vector2(244, 292)
const PICKER := &"pen_picker"

## The tests start the match on an empty screen.
static var match_screen := &"match_desk"

var card: PanelContainer
var grid: GridContainer
var count_label: Label
var tiles: Array[PlayerTile] = []
var add_tile: PlayerTile
var start_button: PaperButton
var new_link: LinkButton
var back_link: LinkButton
var player_card: PlayerCard = null

var _age := 0.0
var _hint: Label


func _ready() -> void:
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
	var top := HBoxContainer.new()
	box.add_child(top)
	var kicker := _caps("one phone")
	kicker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(kicker)
	count_label = _caps("")
	count_label.name = "Count"
	top.add_child(count_label)
	var heading := Label.new()
	heading.theme_type_variation = &"HeadingLabel"
	heading.text = "Who's at the desk?"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	grid = GridContainer.new()
	grid.name = "Seats"
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", int(GAP))
	grid.add_theme_constant_override("v_separation", int(GAP))
	box.add_child(grid)
	_hint = Label.new()
	_hint.theme_type_variation = &"SoftLabel"
	_hint.text = "Tap a player to change the name or face."
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_hint)
	start_button = PaperButton.new()
	start_button.name = "Start"
	start_button.kind = PaperButton.Kind.MAIN
	start_button.text = "Pick the pens" if App.has_screen(PICKER) else "Start the match"
	start_button.pressed.connect(start)
	box.add_child(start_button)
	var links := HBoxContainer.new()
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	links.add_theme_constant_override("separation", 80)
	box.add_child(links)
	new_link = _link("new players", _new_players)
	new_link.name = "NewLink"
	links.add_child(new_link)
	back_link = _link("back", back)
	back_link.name = "BackLink"
	links.add_child(back_link)
	_show_group()
	resized.connect(_layout)
	card.minimum_size_changed.connect(_layout)
	Motion.pop_in(card)
	start_button.grab_focus.call_deferred()


func _process(delta: float) -> void:
	_age += delta


## Still once the card is in (App.STILL_FPS); typing on the player card wants every frame.
func is_still() -> bool:
	return _age > 0.6 and player_card == null


func start() -> void:
	App.next_match = LocalGroup.to_setup()
	if App.has_screen(PICKER):
		App.show_screen(PICKER)
		return
	MatchSave.clear()                 # a new match really starts now
	App.show_screen(match_screen)


## The player card first, then home.
func back() -> void:
	if player_card != null:
		_close_card()
	else:
		App.show_screen(App.HOME if App.has_screen(App.HOME) else &"match_desk")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


## Opens the card for a seat; the seat after the last one adds a player.
func edit(seat: int) -> void:
	if player_card != null or seat > LocalGroup.count() or seat >= GameRules.MAX_PLAYERS:
		return
	var adding := seat == LocalGroup.count()
	player_card = PlayerCard.open(seat, "" if adding else LocalGroup.display_name(seat),
		&"" if adding else LocalGroup.face(seat), adding)
	player_card.can_remove = not adding and LocalGroup.count() > GameRules.MIN_PLAYERS
	player_card.accepted.connect(func(n: String, f: StringName) -> void:
		LocalGroup.put(seat, n, f)
		_close_card())
	player_card.removed.connect(func() -> void:
		LocalGroup.remove(seat)
		_close_card())
	player_card.closed.connect(_close_card)
	card.visible = false              # one card at a time, as in the reference
	add_child(player_card)


func _close_card() -> void:
	if player_card == null:
		return
	remove_child(player_card)
	player_card.queue_free()
	player_card = null
	card.visible = true
	_show_group()
	start_button.grab_focus()


func _new_players() -> void:
	LocalGroup.reset()
	_show_group()


func _show_group() -> void:
	for c in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	tiles.clear()
	add_tile = null
	var n := LocalGroup.count()
	count_label.text = "%d players · first to %d" % [n, GameRules.rounds_to_win(n)]
	for p in n:
		var tile := PlayerTile.player(LocalGroup.display_name(p), Palette.PLAYER_COLORS[p], Faces.texture(LocalGroup.face(p)))
		tile.name = "Seat%d" % (p + 1)
		tile.pressed.connect(edit.bind(p))
		grid.add_child(tile)
		tiles.append(tile)
	if n < GameRules.MAX_PLAYERS:
		add_tile = PlayerTile.new()
		add_tile.name = "AddPlayer"
		add_tile.pressed.connect(edit.bind(n))
		grid.add_child(add_tile)
	_layout()


## Three seats a row on an upright screen, all in one row on a wide one.
func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var room := Rect2(insets.x, insets.y, size.x - insets.x - insets.z, size.y - insets.y - insets.w).grow(-EDGE)
	var seats := grid.get_child_count()
	grid.columns = seats if size.x > size.y else 3
	for c in grid.get_children():
		(c as Control).custom_minimum_size = TILE
	var need := card.get_combined_minimum_size()
	card.size = Vector2(minf(maxf(need.x, 860.0), room.size.x), need.y)
	card.position = room.position + ((room.size - card.size) * 0.5).max(Vector2.ZERO)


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
