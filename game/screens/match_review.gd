class_name MatchReview
extends Control
## The finished match in detail (Plan/Screens/Match Review.md): the same torn paper sheet
## as the result, over the desk. Left, each player's knocked off, went off and flicks;
## right, round by round: who took it, flicks, time and what happened. A long line is cut
## with "…"; tapping it shows it in full. Back returns to the result sheet.
##
## Opened by the match desk in place of the result sheet (so the desk and the chalkboard
## stay behind it); the result sheet's button shows because this scene exists.

signal back_pressed
signal rematch_pressed
signal link_pressed(screen_name: StringName)

const TEAR := 26.0
const WIDE_FROM := 1250.0

var back_button: PaperButton
var rematch_button: PaperButton
var totals := {}                # player -> {knocked, went, flicks} labels
var round_rows: Array[Control] = []
var what_labels: Array[Label] = []
var heading_line: Label
var compact := false
var _seed := 7


## Totals for the table, from the match rules. Each player's flicks are the sum of their
## flicks in every round, replayed rounds included.
static func player_totals(rules: MatchRules) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p in rules.player_count:
		out.append({knocked = rules.knocked_off[p], went = rules.went_off[p], flicks = rules.flicks[p]})
	return out


## "5 rounds · 77 flicks" (replayed rounds are counted as rounds played).
static func heading_text(rules: MatchRules) -> String:
	var rounds := rules.history.size()
	var flicks := 0
	for e in rules.history:
		flicks += int(e.flicks)
	return "%d round%s · %d flick%s" % [rounds, "" if rounds == 1 else "s", flicks, "" if flicks == 1 else "s"]


## Seconds as m:ss.
static func clock(seconds: float) -> String:
	var s := maxi(0, roundi(seconds))
	return "%d:%02d" % [s / 60, s % 60]


func build(desk: MatchDesk, width: float, screen_height := 2340.0) -> void:
	var setup := desk.setup
	var rules := desk.rules
	var names := Array(setup.names)
	var wide := width >= WIDE_FROM
	compact = screen_height < 1600.0
	_seed = rules.history.size() * 17 + 3
	mouse_filter = Control.MOUSE_FILTER_STOP

	var margin := MarginContainer.new()
	margin.name = "Margin"
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 44 if wide else 36)
	margin.add_theme_constant_override("margin_bottom", 18 if compact else 36)
	margin.add_theme_constant_override("margin_top", int(TEAR + (12 if compact else 30)))
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12 if compact else 24)
	margin.add_child(page)

	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "MATCH REVIEW"
	title.theme_type_variation = &"HeadingLabel"
	title.add_theme_font_size_override("font_size", 44 if compact else 56)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	heading_line = Label.new()
	heading_line.name = "Totals"
	heading_line.text = heading_text(rules)
	heading_line.theme_type_variation = &"SoftLabel"
	heading_line.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	heading_line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(heading_line)
	page.add_child(head)

	var body: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	body.add_theme_constant_override("separation", 48 if wide else (14 if compact else 28))
	page.add_child(body)
	var left := _players_table(setup, rules)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(left)
	var right := _round_list(setup, rules, names)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio = 1.9
	body.add_child(right)

	page.add_child(HSeparator.new())
	var bottom: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 24)
	page.add_child(bottom)
	var link_box: Container = VBoxContainer.new() if wide else HFlowContainer.new()
	if link_box is HFlowContainer:
		link_box.add_theme_constant_override("h_separation", 36)
	link_box.name = "Links"
	link_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for l in ResultSheet.LINKS:
		if not App.has_screen(l[1]) or setup.solo and l[1] != &"home_screen":
			continue
		var b := LinkButton.new()
		b.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
		b.text = String(l[0]).to_upper()
		b.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		b.pressed.connect(func() -> void: link_pressed.emit(l[1]))
		link_box.add_child(b)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 22)
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button = PaperButton.new()
	back_button.name = "BackButton"
	back_button.kind = PaperButton.Kind.SECOND
	back_button.text = "Back"
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.pressed.connect(func() -> void: back_pressed.emit())
	buttons.add_child(back_button)
	rematch_button = PaperButton.new()
	rematch_button.name = "RematchButton"
	rematch_button.kind = PaperButton.Kind.MAIN
	rematch_button.text = "Rematch"
	rematch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rematch_button.pressed.connect(func() -> void: rematch_pressed.emit())
	buttons.add_child(rematch_button)
	if wide:
		if link_box.get_child_count() > 0:
			bottom.add_child(link_box)
		buttons.custom_minimum_size.x = 900.0
		buttons.size_flags_horizontal = Control.SIZE_SHRINK_END
		bottom.add_child(buttons)
	else:
		bottom.add_child(buttons)
		if link_box.get_child_count() > 0:
			bottom.add_child(link_box)

	custom_minimum_size = Vector2(width, 0)
	size = Vector2(width, margin.get_combined_minimum_size().y)
	margin.size = size
	resized.connect(func() -> void: margin.size = size)


## Android back and Escape go back to the result sheet.
func back() -> void:
	back_pressed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


func _players_table(setup: MatchSetup, rules: MatchRules) -> Control:
	var grid := GridContainer.new()
	grid.name = "Players"
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 4 if compact else 10)
	grid.add_child(Control.new())
	for h in ["KNOCKED\nOFF", "WENT\nOFF", "FLICKS"]:
		var l := _tiny(h)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		# Two short lines ("KNOCKED / OFF") keep the table narrow enough to sit beside the rounds.
		grid.add_child(l)
	var t := player_totals(rules)
	var winner := rules.match_winner()
	for p in setup.player_count():
		var who := HBoxContainer.new()
		who.add_theme_constant_override("separation", 14)
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var face := Portrait.new()
		face.show_name = false
		face.color = setup.colors[p]
		face.face = setup.end_face(p, winner)
		face.active = true
		face.custom_minimum_size = Vector2(40, 46) if compact else Vector2(52, 60)
		who.add_child(face)
		var n := Label.new()
		n.text = setup.names[p]
		n.add_theme_font_size_override("font_size", Palette.TEXT_BODY)
		n.add_theme_color_override("font_color", setup.colors[p] if p == winner else Palette.NIGHT_INK)
		n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		n.clip_text = true
		n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Room for the whole name, up to a point (longer names are cut with "…").
		var nfs := Palette.TEXT_BODY
		n.custom_minimum_size.x = minf(n.get_theme_font("font").get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, nfs).x + 4.0, 260.0)
		who.add_child(n)
		grid.add_child(who)
		var labels := {}
		for key in ["knocked", "went", "flicks"]:
			var v := Label.new()
			v.text = str(t[p][key])
			v.theme_type_variation = &"HeadingLabel"
			v.add_theme_font_size_override("font_size", 36 if compact else 46)
			v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			grid.add_child(v)
			labels[key] = v
		totals[p] = labels
	return grid


func _round_list(setup: MatchSetup, rules: MatchRules, names: Array) -> Control:
	var box := VBoxContainer.new()
	box.name = "Rounds"
	box.add_theme_constant_override("separation", 0)
	box.add_child(_tiny("ROUND BY ROUND"))
	for e in rules.history:
		var row := RoundRow.new()
		row.name = "Round%d" % int(e.number)
		var who := "replayed" if e.replay else String(setup.names[int(e.winner)])
		var color := Palette.INK_SOFT if e.replay else setup.colors[int(e.winner)]
		row.setup(int(e.number), who, color, "%d flick%s" % [int(e.flicks), "" if int(e.flicks) == 1 else "s"],
			clock(float(e.ended_at) - float(e.started_at)), MatchRules.describe(e, names), compact)
		box.add_child(row)
		round_rows.append(row)
		what_labels.append(row.what)
	return box


func _tiny(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"TinyCapsLabel"
	return l


func _get_minimum_size() -> Vector2:
	var m := get_node_or_null("Margin") as Control
	return Vector2(custom_minimum_size.x, m.get_combined_minimum_size().y if m else 0.0)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size + Vector2(0, 40))
	var shadow := TornPaper.sheet(Rect2(r.position + Vector2(0, -6), r.size), TEAR, _seed, true, false)
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.22))
	draw_colored_polygon(TornPaper.sheet(r, TEAR, _seed, true, false), Palette.PAPER_LIGHT)


## One round: number, who took it, flicks, time, and what happened (cut with "…"; a tap
## shows the whole line).
class RoundRow:
	extends Button

	var what: Label
	var line: HBoxContainer

	func setup(number: int, who: String, color: Color, flicks: String, time: String, happened: String, small: bool) -> void:
		flat = true
		focus_mode = Control.FOCUS_ALL
		tooltip_text = happened
		line = HBoxContainer.new()
		line.add_theme_constant_override("separation", 16)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var fs := Palette.TEXT_TINY if small else Palette.TEXT_SMALL
		var cells := [[str(number), 30.0, Palette.INK_SOFT], [who, 150.0, color], [flicks, 120.0, Palette.NIGHT_INK], [time, 74.0, Palette.NIGHT_INK]]
		for c in cells:
			var l := _cell(c[0], fs, c[2])
			l.custom_minimum_size.x = c[1] * (0.8 if small else 1.0)
			if c == cells[1]:
				l.clip_text = true
				l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			line.add_child(l)
		what = _cell(happened, fs, Palette.NIGHT_INK)
		what.name = "What"
		what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		what.clip_text = true
		what.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.add_child(what)
		add_child(line)
		line.minimum_size_changed.connect(_fit)
		resized.connect(_fit)
		pressed.connect(toggle_full)
		_fit()

	## Shows the whole "what happened" line, or cuts it again.
	func toggle_full() -> void:
		var full := what.autowrap_mode == TextServer.AUTOWRAP_OFF
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if full else TextServer.AUTOWRAP_OFF
		what.clip_text = not full
		what.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING if full else TextServer.OVERRUN_TRIM_ELLIPSIS
		_fit.call_deferred()

	func is_cut() -> bool:
		var font := what.get_theme_font("font")
		var fs := what.get_theme_font_size("font_size")
		return what.autowrap_mode == TextServer.AUTOWRAP_OFF and font.get_string_size(what.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > what.size.x + 1.0

	func _fit() -> void:
		line.size = Vector2(size.x, 0)
		line.position = Vector2(0, 6)
		var h := line.get_combined_minimum_size().y
		line.size = Vector2(size.x, h)
		# The number, winner, flicks and time always fit; "what happened" takes the rest.
		custom_minimum_size = Vector2(line.get_combined_minimum_size().x + 120.0, h + 12.0)

	func _draw() -> void:
		if has_focus():
			draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.INK, 0.06))
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Palette.CARD_EDGE, 1.0)

	func _cell(text: String, fs: int, color: Color) -> Label:
		var l := Label.new()
		l.text = text
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", color)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return l
