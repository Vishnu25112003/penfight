class_name SavedMatchScreen
extends Control
## "Not over yet": shown when a local match was left unfinished (Pause Menu "leave the
## desk", or the phone closed the game). Score, whose flick it is, "Carry on" and
## "new match", which asks who is playing. The home screen's Local row opens it when a match is kept.

var data := {}
var setup: MatchSetup
var rules: MatchRules
var carry_on_button: PaperButton
var new_match_button: PaperButton
var back_link: LinkButton


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if data.is_empty():
		data = MatchSave.load_data()
	if data.is_empty():
		App.show_screen.call_deferred(&"match_desk")
		return
	setup = MatchSetup.from_dict(data.setup)
	rules = MatchRules.from_dict(data.rules)
	var panel := PanelContainer.new()
	panel.name = "Card"
	panel.theme_type_variation = &"Card"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	panel.add_child(box)
	box.add_child(_label("Not over yet", &"HeadingLabel"))
	box.add_child(_label(score_text(), &""))
	box.add_child(_label(next_text(), &"SoftLabel"))
	carry_on_button = PaperButton.new()
	carry_on_button.name = "CarryOn"
	carry_on_button.kind = PaperButton.Kind.MAIN
	carry_on_button.text = "Carry on"
	carry_on_button.pressed.connect(_carry_on)
	box.add_child(carry_on_button)
	new_match_button = PaperButton.new()
	new_match_button.name = "NewMatch"
	new_match_button.kind = PaperButton.Kind.SMALL
	new_match_button.text = "new match"
	new_match_button.pressed.connect(_new_match)
	box.add_child(new_match_button)
	back_link = LinkButton.new()
	back_link.name = "BackLink"
	back_link.text = "back"
	back_link.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
	back_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
	back_link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back_link.pressed.connect(back)
	box.add_child(back_link)
	add_child(panel)
	panel.custom_minimum_size = Vector2(minf(size.x - 96, 820), 0)
	panel.size = panel.get_combined_minimum_size()
	panel.position = (size - panel.size) * 0.5
	Motion.pop_in(panel)
	carry_on_button.grab_focus.call_deferred()


## Still once the card has popped in: the phone can draw at 30 fps (App.STILL_FPS).
func is_still() -> bool:
	return _age > 0.6


var _age := 0.0


func _process(delta: float) -> void:
	_age += delta
	var panel := get_node_or_null("Card") as Control
	if panel:
		panel.size = panel.get_combined_minimum_size()
		panel.position = (size - panel.size) * 0.5


## "player 1  2 - 1  player 2", or with more players "2 - 1 - 0".
func score_text() -> String:
	var wins := rules.round_wins.map(func(w: int) -> String: return str(w))
	if setup.player_count() == 2:
		return "%s   %s   %s" % [setup.names[0], " - ".join(wins), setup.names[1]]
	return "%d players · %s" % [setup.player_count(), " - ".join(wins)]


func next_text() -> String:
	if rules.state == MatchRules.State.AIM or rules.state == MatchRules.State.PENS_MOVING:
		return "round %d · %s to flick" % [rules.round_number + 1, setup.names[rules.current_player]]
	return "round %d next" % (rules.round_number + 1)


## Android's back button: back to the home screen.
func back() -> void:
	if App.has_screen(App.HOME):
		App.show_screen(App.HOME)


func _carry_on() -> void:
	App.next_match = setup
	App.resume_match = data
	App.show_screen(&"match_desk")


## Who is playing? The kept match is only let go when a new one really starts.
func _new_match() -> void:
	if App.has_screen(&"local_players"):
		App.show_screen(&"local_players")
		return
	MatchSave.clear()
	App.next_match = setup.same_players()
	App.show_screen(&"match_desk")


func _label(text: String, variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
