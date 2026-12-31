class_name MatchDeskScreen
extends Control
## The match desk screen (Plan/Screens/Match Desk.md): the 2D parts over the 3D desk.
## Portraits in the top corners (the player to flick is bright), the menu and camera
## buttons on the right, the turn chit under the desk, "player 2's flick" over the pen,
## and the chalkboard score. The first match also shows who goes first and how to flick,
## then a tip on taking a pull back. MatchDesk runs the match itself.

## Remembers which first-time cards were seen. The Save page will take this over.
static var first_time_path := "user://first_time.json"

const EDGE := 24.0                 # gap from the screen edges
const GAP := 14.0
const LABEL_LIFT := 0.55           # how far above the pen the flick label floats (units)
const FIRST_CARD := "first_flick_card"
const CANCEL_TIP := "cancel_tip"

## The main scene (Room and Desk). Defaults to the running scene.
var world: Node3D
## A kept match to carry on (MatchDesk.build_save()). Defaults to App.resume_match.
var resume := {}
## The pause card while it is open, or null.
var pause_menu: PauseMenu
## Who plays. Defaults to App.next_match, then to two players.
var setup: MatchSetup

var desk: MatchDesk
var aim: FlickAim
var portraits: Array[Portrait] = []
var _moods: Array[Dictionary] = []      # each seat's pictures: mood -> Texture2D
var left_column: VBoxContainer
var right_column: VBoxContainer
var menu_button: IconButton
var camera_button: IconButton
var chit: Chit
var flick_label: Label
## The card on screen (first flick, menu or match won), or null.
var card: Control
## The take-it-back tip, or null.
var tip: Control
## The big moments over the desk (knockout, round won, match point, match won).
var moments: MatchMoments
## The sheet after a won match.
var result: ResultSheet
## What a solo match changed (SoloProgress.finish): pens, points, the title.
var solo_result := {}
var review: MatchReview         # in place of the result sheet while open
var _result_age := 0.0           # seconds since the result sheet came up

var _opens := false
var _status := ""                  # chit text after a round, instead of the turn
var _crossed: Array[int] = []      # players struck through on the board after a round


## A match nobody set up (Local from home for now): two players, and player 1 plays with
## the pen chosen in the Pen Box.
static func default_setup() -> MatchSetup:
	var s := MatchSetup.default_for(2)
	s.pen_ids[0] = PenCollection.chosen()
	return s


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if world == null:
		world = get_tree().current_scene as Node3D
	if setup == null:
		setup = App.next_match as MatchSetup if App.next_match != null else default_setup()
		App.next_match = null
	if resume.is_empty():
		resume = App.resume_match
	App.resume_match = {}
	# The screen keeps working while the game is paused; the desk and the aim stop.
	process_mode = Node.PROCESS_MODE_ALWAYS

	aim = FlickAim.new()
	aim.name = "FlickAim"
	aim.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(aim)
	_build_hud()
	moments = MatchMoments.new()
	moments.name = "MatchMoments"
	moments.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(moments)
	moments.match_won_finished.connect(_show_result)
	desk = MatchDesk.new()
	desk.name = "MatchDesk"
	desk.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(desk)
	desk.turn_started.connect(_on_turn_started)
	desk.shot_started.connect(func(_p: int) -> void: _refresh())
	desk.round_over.connect(_on_round_over)
	desk.match_over.connect(_on_match_over)
	desk.pen_knocked.connect(_on_pen_knocked)
	desk.aim_allowed_changed.connect(func(_a: bool) -> void: _refresh())
	aim.aim_started.connect(_on_aim_started)
	aim.aim_cancelled.connect(_on_aim_cancelled)
	desk.begin(world, aim, setup, resume)
	_update_board()
	if resume.is_empty():
		Sound.play(&"school_bell")
	if resume.is_empty() and not seen(FIRST_CARD):
		_show_first_card()
	_layout()


func _build_hud() -> void:
	left_column = VBoxContainer.new()
	left_column.name = "Left"
	right_column = VBoxContainer.new()
	right_column.name = "Right"
	for c in [left_column, right_column]:
		c.add_theme_constant_override("separation", int(GAP))
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	right_column.alignment = BoxContainer.ALIGNMENT_BEGIN
	var n := setup.player_count()
	var small := n > 2
	for p in n:
		var pt := Portrait.new()
		pt.name = "Portrait%d" % (p + 1)
		pt.custom_minimum_size = Vector2(124, 142) if small else Vector2(150, 172)
		pt.player_name = setup.names[p]
		pt.color = setup.colors[p]
		var moods := {}
		for m: StringName in [Faces.NORMAL, Faces.HAPPY, Faces.UPSET]:
			moods[m] = setup.face(p, m)
		_moods.append(moods)
		pt.face = moods[Faces.NORMAL]
		# Even seats on the left, odd seats on the right, like players round a desk.
		(left_column if p % 2 == 0 else right_column).add_child(pt)
		portraits.append(pt)
	menu_button = IconButton.new()
	menu_button.name = "MenuButton"
	menu_button.icon_kind = IconButton.Icon.MENU
	menu_button.pressed.connect(_show_menu)
	camera_button = IconButton.new()
	camera_button.name = "CameraButton"
	camera_button.icon_kind = IconButton.Icon.CAMERA
	camera_button.pressed.connect(func() -> void: desk.walk_round())
	for b in [menu_button, camera_button]:
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		right_column.add_child(b)

	chit = Chit.new()
	chit.name = "Chit"
	add_child(chit)

	flick_label = Label.new()
	flick_label.name = "FlickLabel"
	flick_label.theme_type_variation = &"ChitLabel"
	flick_label.add_theme_color_override("font_color", Palette.WHITE)
	flick_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	flick_label.add_theme_constant_override("outline_size", 10)
	flick_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(flick_label)


func _process(delta: float) -> void:
	if result != null:
		_result_age += delta
	_layout()


## Places the columns in the corners, the chit under the desk and the label over the pen.
func _layout() -> void:
	if desk == null or desk.camera == null:
		return
	var insets := ScreenFit.safe_insets(get_window())
	var view := size
	left_column.size = left_column.get_combined_minimum_size()
	right_column.size = right_column.get_combined_minimum_size()
	left_column.position = Vector2(EDGE + insets.x, EDGE + insets.y)
	right_column.position = Vector2(view.x - EDGE - insets.z - right_column.size.x, EDGE + insets.y)

	var rect := desk.camera.desk_screen_rect(desk.camera.desk_size())
	chit.size = chit.get_combined_minimum_size()
	var bottom := view.y - EDGE - insets.w - chit.size.y
	if rect.end.y + GAP <= bottom:
		chit.position = Vector2((view.x - chit.size.x) * 0.5, rect.end.y + GAP)
	else:
		# No room under the desk (landscape): bottom corner beside the desk instead.
		chit.position = Vector2(maxf(EDGE + insets.x, rect.position.x - GAP - chit.size.x), bottom)

	var pen := desk.current_pen()
	var show_label := pen != null and desk.can_aim() and not aim.aiming and card == null
	flick_label.visible = show_label
	if show_label:
		var at := desk.camera.unproject_position(pen.global_position + Vector3(0, LABEL_LIFT, 0))
		flick_label.size = flick_label.get_combined_minimum_size()
		flick_label.position = at - Vector2(flick_label.size.x * 0.5, flick_label.size.y)

	_place_result()
	if card:
		card.size = card.get_combined_minimum_size()
		card.position = (view - card.size) * 0.5
	if tip:
		# Under the chit, clear of the desk; in landscape, the other bottom corner.
		tip.size = tip.get_combined_minimum_size()
		var below := chit.position.y + chit.size.y + GAP
		if below + tip.size.y <= view.y - EDGE - insets.w:
			tip.position = Vector2((view.x - tip.size.x) * 0.5, below)
		else:
			tip.position = Vector2(minf(view.x - EDGE - insets.z - tip.size.x, rect.end.x + GAP), bottom - tip.size.y + chit.size.y)


## The HUD controls that must never cover the desk (for the layout test).
func hud_controls() -> Array[Control]:
	var list: Array[Control] = [menu_button, camera_button, chit]
	if tip:
		list.append(tip)
	list.append_array(portraits)
	return list


# --- Turns and rounds ---------------------------------------------------------

func _on_turn_started(player: int, opens: bool) -> void:
	_opens = opens
	_status = ""
	for p in portraits.size():
		portraits[p].active = p == player
	if opens:
		_new_round_marks()
	_update_board()
	_refresh()
	_keep()


func _refresh() -> void:
	var p := desk.rules.current_player if desk.rules else -1
	if p < 0:
		return
	flick_label.text = "%s's flick" % setup.names[p]
	if _status != "":
		chit.text = _status
	else:
		var line := "%s's turn · %s" % [setup.names[p], setup.pen_data(p).display_name]
		if desk.is_rival(p):
			line = "%s is thinking… · %s" % [setup.names[p], setup.pen_data(p).display_name]
		chit.text = line + (" · they open" if _opens else "")


## A new round: the OUT stamps and the crossed scores go; MATCH POINT if someone is one away.
func _new_round_marks() -> void:
	_crossed.clear()
	for p in portraits.size():
		portraits[p].out = false
		_show_mood(p, Faces.NORMAL)
	var close := desk.match_point_players()
	if not close.is_empty():
		var names: Array[String] = []
		for p in close:
			names.append(setup.names[p])
		moments.match_point(names)


## The faces are loaded when the match opens, so a knockout never waits for a picture.
func _show_mood(player: int, mood: StringName) -> void:
	portraits[player].face = _moods[player][mood]


func _on_pen_knocked(player: int) -> void:
	portraits[player].out = true
	_show_mood(player, Faces.UPSET)
	moments.knockout()


## Where the middle of the desk is on screen, for the moments.
func _desk_point() -> Vector2:
	if desk.camera == null:
		return size * 0.5
	return desk.camera.unproject_position(Vector3(0, 0, -0.6))


func _on_round_over(entry: Dictionary) -> void:
	_status = MatchRules.describe(entry, Array(setup.names))
	if not entry.replay:
		var winner: int = entry.winner
		_crossed.clear()
		for p in setup.player_count():
			if p != winner:
				_crossed.append(p)
				portraits[p].out = true
			_show_mood(p, Faces.HAPPY if p == winner else Faces.UPSET)
		if desk.rules.match_winner() < 0:
			var now: Array[int] = desk.rules.round_wins.duplicate()
			var before: Array[int] = now.duplicate()
			before[winner] -= 1
			moments.round_won(before, now, winner, setup.names, setup.colors, _desk_point())
	if tip:
		# A whole round with the tip on screen is enough.
		mark_seen(CANCEL_TIP)
		_close_tip()
	for pt in portraits:
		pt.active = false
	_update_board()
	_refresh()
	_keep()


func _on_match_over(winner: int) -> void:
	MatchSave.clear(setup.solo)
	if setup.solo:
		solo_result = SoloProgress.finish(winner == 0)
	_update_board()
	Sound.play(&"stamp")
	# The desk clears for the winner: no portraits, buttons or chit.
	for c in [left_column, right_column, chit]:
		c.visible = false
	var far := desk.camera.unproject_position(Vector3(0, 0, -desk.desk.size.y * 0.5)) if desk.camera else size * 0.3
	moments.match_won(setup.names[winner], setup.colors[winner], "-".join(_score_parts(winner)), desk.pens[winner], desk.camera,
		_desk_point() + Vector2(0, size.y * 0.04), far + Vector2(0, size.y * 0.01))


## The winner's score first, then the others: ["3", "0"].
func _score_parts(winner: int) -> Array[String]:
	var wins := desk.rules.round_wins
	var parts: Array[String] = [str(wins[winner])]
	for p in wins.size():
		if p != winner:
			parts.append(str(wins[p]))
	return parts


## Still while the pause menu is open, or once the result sheet has settled: the phone
## can draw at 30 fps then (App.STILL_FPS).
func is_still() -> bool:
	if pause_menu != null:
		return true
	return result != null and _result_age > 1.5


## After the match-won moment: the result sheet slides up from the bottom.
func _show_result() -> void:
	if desk.rules.match_winner() < 0 or result != null:
		return
	var sheet := ResultSheet.new()
	sheet.name = "ResultSheet"
	if setup.solo:
		sheet.solo_lines = SoloProgress.result_lines(solo_result)
		sheet.next_text = "Certificate" if solo_result.get("new_champion", false) else "To the ladder"
	var insets := ScreenFit.safe_insets(get_window())
	var width := minf(size.x - EDGE * 2 - insets.x - insets.z, 1500.0)
	sheet.build(desk, width, size.y)
	add_child(sheet)
	result = sheet
	sheet.rematch_pressed.connect(_rematch)
	sheet.review_pressed.connect(open_review)
	sheet.link_pressed.connect(func(s: StringName) -> void: App.show_screen(s))
	_place_result()
	Motion.slide_in(sheet, Vector2(0, sheet.size.y + 80))
	Sound.play(&"paper")
	sheet.rematch_button.grab_focus.call_deferred()


## Match Review takes the result sheet's place over the desk; Back brings the sheet back.
func open_review() -> void:
	if result == null or review != null:
		return
	var scene: PackedScene = load(App.SCREENS_DIR + String(ResultSheet.REVIEW_SCREEN) + ".tscn")
	review = scene.instantiate()
	review.name = "MatchReview"
	review.build(desk, result.size.x, size.y)
	add_child(review)
	review.back_pressed.connect(close_review)
	review.rematch_pressed.connect(_rematch)
	review.link_pressed.connect(func(s: StringName) -> void: App.show_screen(s))
	result.visible = false
	_place_result()
	Motion.slide_in(review, Vector2(0, review.size.y + 80))
	Sound.play(&"paper")
	review.back_button.grab_focus.call_deferred()


func close_review() -> void:
	if review == null:
		return
	review.queue_free()
	review = null
	result.visible = true
	_place_result()
	Motion.slide_in(result, Vector2(0, 120))
	result.review_button.grab_focus.call_deferred()


func _place_result() -> void:
	if result == null:
		return
	var insets := ScreenFit.safe_insets(get_window())
	if review != null:
		review.size = Vector2(review.custom_minimum_size.x, review.get_combined_minimum_size().y)
		review.position = Vector2((size.x - review.size.x) * 0.5, size.y - insets.w - review.size.y)
		moments.fit_above(review.position.y)
		return
	result.size = Vector2(result.custom_minimum_size.x, result.get_combined_minimum_size().y)
	result.position = Vector2((size.x - result.size.x) * 0.5, size.y - insets.w - result.size.y)
	moments.fit_above(result.position.y)


## Same players and pens; the next player along opens round 1.
func rematch_setup() -> MatchSetup:
	var next := setup.same_players()
	next.opener = (desk.rules.first_opener + 1) % setup.player_count()
	return next


func _rematch() -> void:
	if setup.solo:
		App.show_screen(&"certificate" if solo_result.get("new_champion", false) and App.has_screen(&"certificate") else &"solo_ladder")
		return
	MatchSave.clear()
	App.next_match = rematch_setup()
	App.show_screen(&"match_desk")


func _update_board() -> void:
	var board := desk.room.get_node_or_null("Chalkboard") as Chalkboard
	if board:
		board.show_match(setup.names, desk.rules.round_wins, desk.score_line(), _crossed, desk.rules.match_winner())


func _unhandled_input(event: InputEvent) -> void:
	# A tap while waiting between rounds sets out the next round at once.
	var tap: bool = (event is InputEventScreenTouch and event.pressed) or \
		(event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if not tap or card != null:
		return
	# A tap skips the moment on screen (match point does not stop the tap reaching the pen).
	var was := moments.playing
	if was != &"":
		moments.skip()
	if desk.is_waiting():
		desk.skip_wait()
		get_viewport().set_input_as_handled()
	elif was == &"match_won":
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if is_inside_tree() and not setup.online:
		get_tree().paused = false
	var board := desk.room.get_node_or_null("Chalkboard") as Chalkboard if desk and desk.room else null
	if board:
		board.show_idle()


# --- Cards and the tip ---------------------------------------------------------

func _show_first_card() -> void:
	var first := setup.names[desk.rules.current_player]
	_show_card("%s goes first" % first,
		"Touch your pen, pull back away from where you want it to go, and let go. The longer the pull, the harder the flick: pull all the way back to reach the other pen.",
		"Got it", _first_card_done, "", Callable())


func _first_card_done() -> void:
	mark_seen(FIRST_CARD)
	_close_card()


## Opens the pause card. Local matches freeze: the physics stops where it is, so a
## sliding pen carries on exactly as it would have. Online matches keep running.
func _show_menu() -> void:
	if card or desk.rules == null:
		return
	desk.paused = true
	if not setup.online:
		get_tree().paused = true
	var menu := PauseMenu.new()
	menu.build(desk, Sound.is_all_on())
	menu.custom_minimum_size = Vector2(minf(size.x - EDGE * 4, 900), 0)
	menu.back_pressed.connect(_menu_back)
	menu.replay_pressed.connect(_menu_replay)
	menu.sound_pressed.connect(_menu_sound)
	menu.leave_pressed.connect(_menu_leave)
	menu.players_pressed.connect(_menu_players)
	pause_menu = menu
	_open_card(menu, menu.back_button)
	_keep()


func _menu_back() -> void:
	_close_card()
	_unpause()


func _menu_replay() -> void:
	_close_card()
	_unpause()
	_status = ""
	desk.restart_round()


func _menu_sound() -> void:
	Settings.set_on(&"sound", not Sound.is_all_on())
	pause_menu.set_sound_on(Sound.is_all_on())
	if Sound.is_all_on():
		Sound.play(&"tin")


## Keeps the match and goes home (its Local row says "continue"), or to the
## "not over yet" card if there is no home screen.
func _menu_leave() -> void:
	_keep()
	_unpause()
	if setup.solo:
		App.show_screen(&"solo_ladder")
		return
	App.show_screen(App.HOME if App.has_screen(App.HOME) else &"saved_match")


## "change players": the match stays kept until a new one starts, so back still finds it.
func _menu_players() -> void:
	_keep()
	_unpause()
	App.show_screen(&"local_players")


## Android's back button: opens the pause menu, or closes it; after the match, home.
func back() -> void:
	if pause_menu != null:
		pause_menu.back_button.pressed.emit()
	elif review != null:
		close_review()
	elif result != null:
		if setup.solo:
			_rematch()
			return
		App.show_screen(App.HOME if App.has_screen(App.HOME) else &"match_desk")
	elif menu_button.visible:
		menu_button.pressed.emit()


func _unpause() -> void:
	if not setup.online:
		get_tree().paused = false
	desk.paused = false


## Writes the match to the phone, as it stood at the start of this turn.
func _keep() -> void:
	if desk == null or setup.online:
		return
	var data := desk.build_save()
	if not data.is_empty():
		MatchSave.store(data, setup.solo)


func _notification(what: int) -> void:
	# A call, the home button or another app: pause, and keep the match in case the
	# phone closes the game.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		if desk and desk.rules and desk.rules.state != MatchRules.State.MATCH_WON:
			if card == null:
				# Deferred: while this notification goes round the tree, nodes cannot be added.
				_show_menu.call_deferred()
			_keep()


## A white card in the middle: heading, text, a main button and an optional small one.
func _show_card(heading: String, body: String, main_text: String, main_action: Callable,
		small_text: String, small_action: Callable) -> void:
	_close_card()
	var panel := PanelContainer.new()
	panel.name = "Card"
	panel.theme_type_variation = &"Card"
	panel.custom_minimum_size = Vector2(minf(size.x - EDGE * 4, 820), 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	panel.add_child(box)
	var h := Label.new()
	h.theme_type_variation = &"HeadingLabel"
	h.text = heading
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(h)
	if body != "":
		var b := Label.new()
		b.text = body
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(b)
	var main := PaperButton.new()
	main.name = "MainButton"
	main.kind = PaperButton.Kind.MAIN
	main.text = main_text
	main.pressed.connect(main_action)
	box.add_child(main)
	if small_text != "":
		var s := PaperButton.new()
		s.name = "SmallButton"
		s.kind = PaperButton.Kind.SMALL
		s.text = small_text
		s.pressed.connect(small_action)
		box.add_child(s)
	_open_card(panel, main)


func _open_card(panel: Control, focus: Control) -> void:
	add_child(panel)
	card = panel
	desk.block_aim(true)
	Sound.play(&"paper")
	_layout()
	Motion.pop_in(panel)
	focus.grab_focus.call_deferred()


func _close_card() -> void:
	if card == null:
		return
	card.queue_free()
	card = null
	pause_menu = null
	desk.block_aim(false)


func _on_aim_started(_pen: Pen) -> void:
	if tip == null and not seen(CANCEL_TIP) and seen(FIRST_CARD):
		_show_tip()


func _on_aim_cancelled() -> void:
	# They found out how to take a pull back, so the tip has done its job.
	if tip:
		mark_seen(CANCEL_TIP)
		_close_tip()


func _show_tip() -> void:
	var box := HBoxContainer.new()
	box.name = "Tip"
	box.add_theme_constant_override("separation", 12)
	var c := Chit.new()
	c.text = "wrong spot? take it back:\nslide back to the pen and let go"
	c.tilt_degrees = -0.8
	c.paper_seed = 23
	box.add_child(c)
	var skip := PaperButton.new()
	skip.name = "Skip"
	skip.kind = PaperButton.Kind.SMALL
	skip.text = "skip"
	skip.pressed.connect(_skip_tip)
	box.add_child(skip)
	add_child(box)
	tip = box
	_layout()


func _skip_tip() -> void:
	mark_seen(CANCEL_TIP)
	_close_tip()


func _close_tip() -> void:
	if tip:
		tip.queue_free()
		tip = null


# --- First-time flags ---------------------------------------------------------

## Which first-time tips have been seen, kept through SaveFile as {"seen": {key: true}}.
static func seen(key: String) -> bool:
	var d := SaveFile.read(first_time_path, 1)
	var s: Variant = d.get("seen", {})
	return s is Dictionary and s.get(key) == true


static func mark_seen(key: String) -> void:
	var s: Variant = SaveFile.read(first_time_path, 1).get("seen", {})
	var marks: Dictionary = s if s is Dictionary else {}
	marks[key] = true
	SaveFile.write(first_time_path, {seen = marks}, 1)
