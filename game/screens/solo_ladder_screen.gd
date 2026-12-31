class_name SoloLadderScreen
extends InfoScreen
## The Solo Championship ladder (Plan/Screens/Solo Championship.md): eleven rivals, first
## at the top. Beaten rivals carry a stamp, the next one says "play", the rest are locked.
## Tapping the next rival opens their card: face, name, pen, one line about them, what a
## win pays and a loss costs, and the stake: a pen from your box, with a clear warning.
## "Flick off" starts the match. A solo match left half way can be carried on or given up
## (a loss). Champions see their challenger and a link to the certificate.

const PAGE_W := 1000.0
## Where matches are played (tests point this at an empty screen: the desk needs the room).
static var match_screen := &"match_desk"

var summary: Label
var kept_box: VBoxContainer
var carry_on_button: PaperButton
var give_up_button: PaperButton
var certificate_link: LinkButton
var rows: Array[LadderRow] = []
var card_layer: Control
var card: PanelContainer
var stake_buttons := {}           # pen id -> Button
var stake := &""
var warning: Label
var flick_off_button: PaperButton
var not_now_button: PaperButton


func _title() -> String:
	return "THE LADDER"


func _page_max() -> float:
	return PAGE_W


func _build() -> void:
	content.add_theme_constant_override("separation", 10)
	summary = _text("", Palette.TEXT_SMALL, Palette.INK_SOFT)
	summary.name = "Summary"
	content.add_child(summary)

	kept_box = VBoxContainer.new()
	kept_box.name = "Kept"
	kept_box.add_theme_constant_override("separation", 12)
	content.add_child(kept_box)

	if App.has_screen(&"certificate"):
		certificate_link = LinkButton.new()
		certificate_link.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
		certificate_link.name = "CertificateLink"
		certificate_link.text = "your certificate  ›"
		certificate_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		certificate_link.add_theme_color_override("font_color", Palette.RED_INK)
		certificate_link.pressed.connect(App.show_screen.bind(&"certificate"))
		content.add_child(certificate_link)

	var list := VBoxContainer.new()
	list.name = "Rows"
	list.add_theme_constant_override("separation", 0)
	content.add_child(list)
	for i in RivalData.LADDER.size():
		var row := LadderRow.new()
		row.name = "Row%d" % (i + 1)
		row.setup(RivalData.load_rival(RivalData.LADDER[i]), i)
		row.pressed.connect(open_card.bind(RivalData.LADDER[i]))
		list.add_child(row)
		rows.append(row)
	refresh()
	# Straight from the sign-up sheet: the first rival's card is already open.
	if App.previous_screen_name == &"solo_entry" and not SoloProgress.has_kept_match():
		open_card.call_deferred(SoloProgress.next_rival())


func _focus_target() -> Control:
	if carry_on_button:
		return carry_on_button
	for r in rows:
		if not r.disabled:
			return r
	return back_link


## Fills in the summary, the kept match or challenger, and each row's state.
func refresh() -> void:
	var n := RivalData.LADDER.size()
	if SoloProgress.is_champion():
		summary.text = "CLASS CHAMPION · %d points · %d title defences" % [SoloProgress.points(), SoloProgress.defences()]
	else:
		summary.text = "%d points · %d of %d beaten" % [SoloProgress.points(), SoloProgress.beaten(), n]
	if certificate_link:
		certificate_link.visible = SoloProgress.ever_champion()
	for c in kept_box.get_children():
		c.queue_free()
	carry_on_button = null
	give_up_button = null
	var kept := SoloProgress.has_kept_match()
	if kept:
		var p := SoloProgress.pending()
		var rival := RivalData.load_rival(StringName(p.rival))
		var at_stake := "Your %s is at stake." % _pen_name(StringName(p.stake)) if StringName(p.stake) != PenCollection.RESERVE else "Only points are at stake."
		var l := _text("Your match against %s is still on the desk. %s" % [rival.display_name, at_stake], Palette.TEXT_SMALL, Palette.RED_INK)
		l.name = "KeptLine"
		kept_box.add_child(l)
		carry_on_button = PaperButton.new()
		carry_on_button.name = "CarryOn"
		carry_on_button.text = "Carry on"
		carry_on_button.pressed.connect(carry_on)
		kept_box.add_child(carry_on_button)
		give_up_button = PaperButton.new()
		give_up_button.name = "GiveUp"
		give_up_button.kind = PaperButton.Kind.SMALL
		give_up_button.text = "give up (counts as a loss)"
		give_up_button.pressed.connect(give_up)
		kept_box.add_child(give_up_button)
	elif SoloProgress.is_champion():
		var rival := RivalData.load_rival(SoloProgress.next_rival())
		var l := _text("%s wants your title." % rival.display_name, Palette.TEXT_BODY, Palette.RED_INK)
		l.name = "ChallengerLine"
		kept_box.add_child(l)
		var defend := PaperButton.new()
		defend.name = "Defend"
		defend.text = "Defend your title"
		defend.pressed.connect(open_card.bind(rival.id))
		kept_box.add_child(defend)
	kept_box.visible = kept_box.get_child_count() > 0
	for i in rows.size():
		rows[i].set_state(SoloProgress.state(i), kept)


func carry_on() -> void:
	var data := MatchSave.load_data(true)
	if data.is_empty():
		refresh()
		return
	App.next_match = MatchSetup.from_dict(data.setup)
	App.resume_match = data
	App.show_screen(match_screen)


func give_up() -> void:
	SoloProgress.give_up()
	Sound.play(&"stamp")
	refresh()
	_focus_first.call_deferred()


## The rival's card with the stake choice.
func open_card(rival_id: StringName) -> void:
	if card_layer != null or SoloProgress.has_kept_match() or rival_id != SoloProgress.next_rival():
		return
	var rules := SoloRules.get_rules()
	var rival := RivalData.load_rival(rival_id)
	var defence := SoloProgress.is_champion()
	# Short screens (a phone on its side): a tighter card.
	var short := size.y < 1000.0
	card_layer = Control.new()
	card_layer.name = "CardLayer"
	card_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(card_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.04, 0.03, 0.6)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	card_layer.add_child(shade)
	card = PanelContainer.new()
	card.name = "RivalCard"
	card.theme_type_variation = &"Card"
	card.custom_minimum_size = Vector2(_card_width(), 0)
	card_layer.add_child(card)
	card.minimum_size_changed.connect(_place_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4 if short else 12)
	card.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 24)
	box.add_child(top)
	var face := Portrait.new()
	face.name = "Face"
	face.custom_minimum_size = Vector2(110, 126) if short else Vector2(170, 196)
	face.player_name = rival.display_name
	face.show_name = false
	face.color = LadderRow.color_for(rival.rank - 1)
	face.face = Faces.texture(rival.id)
	face.active = true
	top.add_child(face)
	var who := VBoxContainer.new()
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_theme_constant_override("separation", 4)
	top.add_child(who)
	var title := _text("TITLE DEFENCE" if defence else "RIVAL %d OF %d" % [rival.rank, RivalData.LADDER.size()], Palette.TEXT_TINY, Palette.INK_SOFT)
	if short:
		title.free()
	else:
		who.add_child(title)
	var name_label := _text(rival.display_name.to_upper(), 48 if short else 60, Palette.INK)
	name_label.name = "RivalName"
	name_label.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
	who.add_child(name_label)
	var line := _text(rival.line, Palette.TEXT_TINY if short else Palette.TEXT_SMALL, Palette.INK)
	line.name = "RivalLine"
	who.add_child(line)
	var pen_row := HBoxContainer.new()
	pen_row.add_theme_constant_override("separation", 14)
	(who if short else box).add_child(pen_row)
	var pen := PenCollection.pen_data(rival.pen_id)
	var pic := TextureRect.new()
	pic.texture = pen.icon if pen else null
	pic.custom_minimum_size = Vector2(160, 40) if short else Vector2(220, 60)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if short:
		pic.free()
	else:
		pen_row.add_child(pic)
	var plays := _text("Plays the %s" % (pen.display_name if pen else ""), Palette.TEXT_SMALL, Palette.INK)
	plays.name = "RivalPen"
	plays.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pen_row.add_child(plays)
	var win := rules.points_for(rival.id, defence)
	var gets_pen := not PenCollection.owns(rival.pen_id)
	var crown := not defence and rival.id == RivalData.LADDER[RivalData.LADDER.size() - 1] and not PenCollection.owns(PenCollection.PRIZE)
	var prize := "WIN: +%d points" % win
	if gets_pen:
		prize += " and the %s" % pen.display_name
	if crown:
		prize += ", the title and the Triangle Crown"
	var win_label := _text(prize, Palette.TEXT_TINY if short else Palette.TEXT_SMALL, Palette.INK)
	win_label.name = "WinLine"
	box.add_child(win_label)
	var lose_label := _text("LOSE: −%d points%s" % [rules.loss_for(rival.id, defence), " and the title" if defence else ""], Palette.TEXT_TINY if short else Palette.TEXT_SMALL, Palette.INK)
	lose_label.name = "LoseLine"
	box.add_child(lose_label)
	if not short:
		box.add_child(HSeparator.new())
	box.add_child(_text("YOUR STAKE: the pen you play with", Palette.TEXT_TINY, Palette.INK_SOFT))
	var pens := HFlowContainer.new()
	pens.name = "Stakes"
	pens.add_theme_constant_override("h_separation", 12)
	pens.add_theme_constant_override("v_separation", 12)
	box.add_child(pens)
	var group := ButtonGroup.new()
	stake_buttons.clear()
	for id in PenCollection.owned():
		var b := Button.new()
		b.name = String(id)
		b.toggle_mode = true
		b.button_group = group
		b.text = PenCollection.pen_data(id).display_name
		b.icon = PenCollection.pen_data(id).icon
		b.expand_icon = false
		b.custom_minimum_size = Vector2(0, 70 if short else 96)
		b.add_theme_constant_override("icon_max_width", 80 if short else 120)
		b.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
		b.toggled.connect(func(on: bool) -> void:
			if on:
				choose_stake(id))
		pens.add_child(b)
		stake_buttons[id] = b
	warning = _text("", Palette.TEXT_SMALL, Palette.RED_INK)
	warning.name = "Warning"
	box.add_child(warning)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 20)
	box.add_child(buttons)
	not_now_button = PaperButton.new()
	not_now_button.name = "NotNow"
	not_now_button.kind = PaperButton.Kind.SMALL
	not_now_button.text = "not now"
	not_now_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	not_now_button.pressed.connect(close_card)
	buttons.add_child(not_now_button)
	flick_off_button = PaperButton.new()
	flick_off_button.name = "FlickOff"
	flick_off_button.text = "Flick off"
	flick_off_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flick_off_button.pressed.connect(flick_off)
	buttons.add_child(flick_off_button)
	var first := PenCollection.chosen() if PenCollection.owns(PenCollection.chosen()) else PenCollection.RESERVE
	(stake_buttons[first] as Button).button_pressed = true
	choose_stake(first)
	_place_card()
	Motion.pop_in(card)
	Sound.play(&"paper")
	_grab.call_deferred(flick_off_button)


func choose_stake(id: StringName) -> void:
	stake = id
	if id == PenCollection.RESERVE:
		warning.text = "The %s can never be lost. Lose, and only points go." % _pen_name(id)
	else:
		warning.text = "Lose, and the %s leaves your box for good." % _pen_name(id)


func close_card() -> void:
	if card_layer:
		card_layer.queue_free()
		card_layer = null
		card = null
		_focus_first.call_deferred()


func flick_off() -> void:
	var setup := SoloProgress.start(stake)
	if setup == null:
		return
	PenCollection.choose(stake)
	App.next_match = setup
	App.show_screen(match_screen)


func back() -> void:
	if card_layer:
		close_card()
	else:
		super.back()


func _layout() -> void:
	super._layout()
	_place_card()


func _place_card() -> void:
	if card == null:
		return
	var w := _card_width()
	card.custom_minimum_size = Vector2(w, 0)
	card.size = Vector2(w, card.get_combined_minimum_size().y)
	card.position = ((size - card.size) * 0.5).max(Vector2(32, 16))


func _card_width() -> float:
	return minf(size.x - 64.0, 980.0)


func _pen_name(id: StringName) -> String:
	var d := PenCollection.pen_data(id)
	return d.display_name if d else String(id)


## One rival on the ladder: face, name, pen and points; beaten, next or locked.
class LadderRow:
	extends Button

	var rival: RivalData
	var face: Portrait
	var name_label: Label
	var info_label: Label
	var state_label: Label
	var state := SoloProgress.State.LOCKED

	static func color_for(i: int) -> Color:
		return Palette.PLAYER_COLORS[(i + 1) % Palette.PLAYER_COLORS.size()]

	func setup(r: RivalData, i: int) -> void:
		rival = r
		flat = true
		focus_mode = Control.FOCUS_ALL
		custom_minimum_size = Vector2(0, 150)
		var hbox := HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 22)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(hbox)
		face = Portrait.new()
		face.custom_minimum_size = Vector2(104, 120)
		face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		face.player_name = r.display_name
		face.show_name = false
		face.color = color_for(i)
		face.face = Faces.texture(r.id)
		face.active = true
		hbox.add_child(face)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", -2)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(words)
		name_label = _label("%d. %s" % [i + 1, r.display_name], 48, Palette.INK)
		words.add_child(name_label)
		var pen := PenCollection.pen_data(r.pen_id)
		info_label = _label("%s · %d points" % [pen.display_name if pen else "", SoloRules.get_rules().points_for(r.id)], Palette.TEXT_TINY, Palette.INK_SOFT)
		words.add_child(info_label)
		state_label = _label("", Palette.TEXT_SMALL, Palette.RED_INK)
		state_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(state_label)

	func set_state(s: SoloProgress.State, kept: bool) -> void:
		state = s
		match s:
			SoloProgress.State.BEATEN:
				state_label.text = "BEATEN ✓"
				state_label.add_theme_color_override("font_color", Palette.INK)
			SoloProgress.State.NEXT:
				state_label.text = "on the desk" if kept else "play  →"
				state_label.add_theme_color_override("font_color", Palette.RED_INK)
			_:
				state_label.text = "locked"
				state_label.add_theme_color_override("font_color", Palette.INK_SOFT)
		disabled = s != SoloProgress.State.NEXT or kept
		modulate = Color(1, 1, 1, 0.5) if s == SoloProgress.State.LOCKED else Color.WHITE
		focus_mode = Control.FOCUS_NONE if disabled else Control.FOCUS_ALL

	func _label(text: String, font_size: int, color: Color) -> Label:
		var l := Label.new()
		l.text = text
		l.add_theme_font_size_override("font_size", font_size)
		l.add_theme_color_override("font_color", color)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return l


## Focus for a gamepad, if the screen is still shown by then.
func _grab(c: Control) -> void:
	if is_instance_valid(c) and c.is_inside_tree():
		c.grab_focus()
