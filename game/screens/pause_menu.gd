class_name PauseMenu
extends PanelContainer
## The pause card (Plan/Screens/Pause Menu.md): "Paused" and "round 1 · first to 3", a tile
## per player with portrait, score, round marks and name ("to flick" under the player
## whose turn it is), then "Back to the desk" and the smaller choices.
## It only shows and reports; MatchDeskScreen does what the buttons ask.

signal back_pressed
signal replay_pressed
signal sound_pressed
signal leave_pressed
signal players_pressed

var back_button: PaperButton
var replay_button: Button
var sound_button: Button
var leave_button: Button
var players_button: Button
var tiles: Array[Control] = []


## desk: the running match. sound_on: whether sound is on now.
func build(desk: MatchDesk, sound_on: bool) -> void:
	name = "PauseMenu"
	theme_type_variation = &"Card"
	var setup := desk.setup
	var rules := desk.rules
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	add_child(box)

	var top := HBoxContainer.new()
	box.add_child(top)
	top.add_child(_caps("paused", Palette.INK_SOFT))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	var needed := GameRules.rounds_to_win(setup.player_count())
	top.add_child(_caps("round %d · first to %d" % [rules.round_number + 1, needed], Palette.INK_SOFT))

	var players := HFlowContainer.new()
	players.alignment = FlowContainer.ALIGNMENT_CENTER
	players.add_theme_constant_override("h_separation", 18)
	players.add_theme_constant_override("v_separation", 18)
	box.add_child(players)
	var small := setup.player_count() > 3
	for p in setup.player_count():
		var tile := _tile(desk, p, needed, small)
		players.add_child(tile)
		tiles.append(tile)

	back_button = PaperButton.new()
	back_button.name = "BackButton"
	back_button.kind = PaperButton.Kind.MAIN
	back_button.text = "Back to the desk"
	back_button.pressed.connect(func() -> void: back_pressed.emit())
	box.add_child(back_button)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	box.add_child(grid)
	replay_button = _small("play this round again", replay_pressed)
	replay_button.name = "ReplayButton"
	# Online and solo matches cannot replay a round; between rounds there is nothing to replay.
	replay_button.visible = not setup.online and not setup.solo
	replay_button.disabled = not desk.can_restart_round()
	grid.add_child(replay_button)
	sound_button = _small("sound off" if sound_on else "sound on", sound_pressed)
	sound_button.name = "SoundButton"
	grid.add_child(sound_button)
	players_button = _small("change players", players_pressed)
	players_button.name = "PlayersButton"
	players_button.visible = not setup.online and not setup.solo and App.has_screen(&"local_players")
	grid.add_child(players_button)
	leave_button = _small("leave the desk", leave_pressed)
	leave_button.name = "LeaveButton"
	leave_button.add_theme_color_override("font_color", Palette.RED_INK)
	leave_button.add_theme_color_override("font_hover_color", Palette.RED_INK)
	leave_button.add_theme_color_override("font_focus_color", Palette.RED_INK)
	grid.add_child(leave_button)

	var foot := Label.new()
	foot.theme_type_variation = &"SoftLabel"
	foot.text = "The match is kept on this %s." % ("phone" if OS.has_feature("mobile") else "computer")
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(foot)


func set_sound_on(on: bool) -> void:
	sound_button.text = "sound off" if on else "sound on"


func _tile(desk: MatchDesk, p: int, needed: int, small: bool) -> Control:
	var setup := desk.setup
	var active := p == desk.rules.current_player and desk.rules.state != MatchRules.State.ROUND_WON
	var panel := PanelContainer.new()
	panel.name = "Tile%d" % (p + 1)
	var bg := StyleBoxFlat.new()
	bg.set_corner_radius_all(14)
	bg.set_content_margin_all(14)
	if active:
		bg.bg_color = Color(0.89, 0.87, 0.82)
		bg.set_border_width_all(3)
		bg.border_color = Color(0.7, 0.68, 0.62)
	else:
		bg.bg_color = Color(0, 0, 0, 0)
	panel.add_theme_stylebox_override("panel", bg)
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 4)
	panel.add_child(col)
	var face := Portrait.new()
	face.show_name = false
	face.player_name = setup.names[p]
	face.color = setup.colors[p]
	face.face = setup.face(p)
	face.custom_minimum_size = Vector2(76, 86) if small else Vector2(96, 108)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.active = true
	col.add_child(face)
	var score := Label.new()
	score.name = "Score"
	score.theme_type_variation = &"HeadingLabel"
	score.text = str(desk.rules.round_wins[p])
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(score)
	var marks := RoundMarks.new()
	marks.name = "Marks"
	marks.total = needed
	marks.won = desk.rules.round_wins[p]
	marks.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(marks)
	var who := _caps(setup.names[p], setup.colors[p].darkened(0.1))
	who.name = "Name"
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(who)
	var turn := _caps("to flick" if active else " ", Palette.RED_INK)
	turn.name = "ToFlick"
	turn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(turn)
	panel.custom_minimum_size.x = 150 if small else 190
	return panel


func _caps(text: String, color: Color) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"TinyCapsLabel"
	l.uppercase = true
	l.text = text
	l.add_theme_color_override("font_color", color)
	return l


func _small(text: String, sig: Signal) -> Button:
	var b := PaperButton.new()
	b.kind = PaperButton.Kind.SMALL
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(func() -> void: sig.emit())
	return b


## Small dashes under a score: one per round needed, filled for rounds won.
class RoundMarks:
	extends Control
	var total := 3
	var won := 0

	func _ready() -> void:
		custom_minimum_size = Vector2(total * 34, 12)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in total:
			var c := Palette.INK if i < won else Color(0.8, 0.8, 0.8)
			draw_rect(Rect2(Vector2(i * 34 + 3, 3), Vector2(28, 7)), c)
