class_name LocalPlayersScreen
extends CardScreen
## Local Players (Plan/Screens/Local Players.md): who is round the phone, 2 to 6 people. Tap
## a portrait to change the name or face, or the dashed card to add somebody (PlayerCard).
## The group is remembered (LocalGroup). The red button goes on to Pen Picker.

const GAP := 24.0
const TILE := Vector2(244, 292)

var grid: GridContainer
var count_label: Label
var tiles: Array[PlayerTile] = []
var add_tile: PlayerTile
var start_button: PaperButton
var new_link: LinkButton
var back_link: LinkButton
var player_card: PlayerCard = null

var _hint: Label


func _ready() -> void:
	var box := start_card()
	var top := HBoxContainer.new()
	box.add_child(top)
	var kicker := caps("one phone")
	kicker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(kicker)
	count_label = caps("")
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
	start_button.text = "Pick the pens"
	start_button.pressed.connect(start)
	box.add_child(start_button)
	var links := HBoxContainer.new()
	links.alignment = BoxContainer.ALIGNMENT_CENTER
	links.add_theme_constant_override("separation", 80)
	box.add_child(links)
	new_link = link("new players", _new_players)
	new_link.name = "NewLink"
	links.add_child(new_link)
	back_link = link("back", back)
	back_link.name = "BackLink"
	links.add_child(back_link)
	_show_group()
	Motion.pop_in(card)
	start_button.grab_focus.call_deferred()


## Still once the card is in (App.STILL_FPS); typing on the player card wants every frame.
func is_still() -> bool:
	return _age > 0.6 and player_card == null


func start() -> void:
	App.show_screen(&"pen_picker")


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
	grid.columns = grid.get_child_count() if size.x > size.y else 3
	for c in grid.get_children():
		(c as Control).custom_minimum_size = TILE
	super._layout()
