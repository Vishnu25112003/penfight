class_name ResultSheet
extends Control
## The torn paper sheet that slides up after a match (Plan/Screens/Result Screen.md):
## a badge with one line on the left; the players and their rounds on the right, then
## one square per round in the colour of whoever took it with its flick count under it;
## links (change pens, change players, leave the desk; only the last after a solo match) and the Match Review and red
## Rematch buttons. The winner's name over the desk is the match-won moment above it.

signal rematch_pressed
signal review_pressed
## A link was pressed: the screen it goes to.
signal link_pressed(screen_name: StringName)

const EDGE := 24.0
const TEAR := 26.0
## Wide sheets put the badge and the table side by side.
const WIDE_FROM := 1250.0
## A match with at most this many flicks a round, on average, is a quick finish.
const QUICK_FLICKS := 6.0
## Links and the screens they open. A link shows only once its screen is built.
const LINKS := [["change pens", &"pen_picker"], ["change players", &"local_players"], ["leave the desk", &"home_screen"]]
const REVIEW_SCREEN := &"match_review"

var rematch_button: PaperButton
var review_button: PaperButton
var badge: Dictionary
var links: Array[LinkButton] = []
var _seed := 0
## Tighter rows and smaller marks, for many players on a short screen.
var compact := false
## Solo matches: what moved (pens, points, the title), shown above everything, and the
## words on the main button, which then goes on instead of a rematch.
var solo_lines: Array[String] = []
var next_text := ""


## Fills the sheet from a won match. width: the space it may take; screen_height: the
## screen's height (a short screen with many players gets the compact sheet).
func build(desk: MatchDesk, width: float, screen_height := 2340.0) -> void:
	var setup := desk.setup
	var rules := desk.rules
	var winner := rules.match_winner()
	var wide := width >= WIDE_FROM
	compact = screen_height < 1600.0 or (setup.player_count() > 3 and screen_height < 2000.0)
	_seed = rules.history.size() * 31 + winner
	mouse_filter = Control.MOUSE_FILTER_STOP
	badge = pick_badge(rules.history, Array(setup.names), winner, setup.player_count())

	var margin := MarginContainer.new()
	margin.name = "Margin"
	for side in ["left", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 44 if wide else 36)
	margin.add_theme_constant_override("margin_bottom", 18 if compact else 36)
	margin.add_theme_constant_override("margin_top", int(TEAR + (12 if compact else 30)))
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 12 if compact else 26)
	margin.add_child(page)
	for i in solo_lines.size():
		var l := Label.new()
		l.name = "SoloLine%d" % i
		l.text = solo_lines[i]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", Palette.TEXT_BODY if i == 0 else Palette.TEXT_SMALL)
		l.add_theme_color_override("font_color", Palette.RED_INK if i == 0 else Palette.INK)
		page.add_child(l)

	var top: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	top.add_theme_constant_override("separation", 40 if wide else 26)
	page.add_child(top)
	# On a wide, short screen the buttons go under the badge, saving a row.
	var side_buttons := wide and compact
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 0.9
	top.add_child(left)
	left.add_child(_badge_row())
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6 if compact else 14)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(right)
	right.add_child(_table(desk))
	right.add_child(_tiny("ROUNDS · who took each, flicks under"))
	right.add_child(_squares(desk))

	var bottom: BoxContainer = HBoxContainer.new() if wide and not side_buttons else VBoxContainer.new()
	bottom.add_theme_constant_override("separation", 14 if side_buttons else 24)
	if side_buttons:
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		left.add_child(spacer)
		left.add_child(bottom)
	else:
		page.add_child(HSeparator.new())
		page.add_child(bottom)
	var link_box: Container = VBoxContainer.new() if wide and not side_buttons else HFlowContainer.new()
	if link_box is HFlowContainer:
		link_box.add_theme_constant_override("h_separation", 36)
	link_box.name = "Links"
	for l in LINKS:
		if not App.has_screen(l[1]) or desk.setup.solo and l[1] != &"home_screen":
			continue
		var b := LinkButton.new()
		b.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
		b.text = String(l[0]).to_upper()
		b.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		b.pressed.connect(func() -> void: link_pressed.emit(l[1]))
		link_box.add_child(b)
		links.append(b)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 22)
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	buttons.alignment = BoxContainer.ALIGNMENT_END
	review_button = PaperButton.new()
	review_button.name = "ReviewButton"
	review_button.kind = PaperButton.Kind.SECOND
	review_button.text = "Match Review"
	review_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	review_button.visible = App.has_screen(REVIEW_SCREEN)
	review_button.pressed.connect(func() -> void: review_pressed.emit())
	buttons.add_child(review_button)
	rematch_button = PaperButton.new()
	rematch_button.name = "RematchButton"
	rematch_button.kind = PaperButton.Kind.MAIN
	rematch_button.text = next_text if next_text != "" else "Rematch"
	rematch_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wide and not side_buttons:
		# On a wide sheet the buttons keep to the right, as on the reference.
		buttons.size_flags_horizontal = Control.SIZE_SHRINK_END
		bottom.alignment = BoxContainer.ALIGNMENT_END
		buttons.custom_minimum_size.x = 900.0 if review_button.visible else 480.0
	rematch_button.pressed.connect(func() -> void: rematch_pressed.emit())
	buttons.add_child(rematch_button)
	if wide and not side_buttons:
		if link_box.get_child_count() > 0:
			bottom.add_child(link_box)
		bottom.add_child(buttons)
	else:
		bottom.add_child(buttons)
		if link_box.get_child_count() > 0:
			bottom.add_child(link_box)
	custom_minimum_size = Vector2(width, 0)
	size = Vector2(width, margin.get_combined_minimum_size().y)
	margin.size = size
	resized.connect(func() -> void: margin.size = size)


func _get_minimum_size() -> Vector2:
	var m := get_node_or_null("Margin") as Control
	return Vector2(custom_minimum_size.x, m.get_combined_minimum_size().y if m else 0.0)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size + Vector2(0, 40))
	var shadow := TornPaper.sheet(Rect2(r.position + Vector2(0, -6), r.size), TEAR, _seed, true, false)
	draw_colored_polygon(shadow, Color(0, 0, 0, 0.22))
	draw_colored_polygon(TornPaper.sheet(r, TEAR, _seed, true, false), Palette.PAPER_LIGHT)


## One badge for the match: came from behind, last-round win, clean sweep, quick finish,
## or a plain win. {id, title, line}
static func pick_badge(history: Array, names: Array, winner: int, player_count: int) -> Dictionary:
	var wins: Array[int] = []
	wins.resize(player_count)
	wins.fill(0)
	var was_behind := false
	var rounds := 0
	var flicks := 0
	for e in history:
		if e.replay:
			continue
		rounds += 1
		flicks += int(e.flicks)
		wins[int(e.winner)] += 1
		if int(e.winner) != winner and wins[int(e.winner)] > wins[winner]:
			was_behind = true
	var n: String = names[winner]
	var needed := GameRules.rounds_to_win(player_count)
	var others := range(player_count).filter(func(p: int) -> bool: return p != winner)
	var all_close := others.all(func(p: int) -> bool: return wins[p] == needed - 1)
	var nobody_scored := others.all(func(p: int) -> bool: return wins[p] == 0)
	if was_behind:
		return {id = &"came_from_behind", title = "CAME FROM BEHIND", line = "%s was losing this one and still won it." % n}
	if all_close and needed > 1:
		return {id = &"last_round", title = "LAST-ROUND WIN", line = "it went all the way, and %s took the last round." % n}
	if nobody_scored:
		var line := "%s took every round. %s did not get one." % [n, names[others[0]]] if player_count == 2 \
			else "%s took every round. Nobody else got one." % n
		return {id = &"clean_sweep", title = "CLEAN SWEEP", line = line}
	if rounds > 0 and float(flicks) / rounds <= QUICK_FLICKS:
		return {id = &"quick_finish", title = "QUICK FINISH", line = "%s won it in %d flicks." % [n, flicks]}
	return {id = &"steady_win", title = "STEADY HAND", line = "%s won %s." % [n, "-".join(_scores_text(wins, winner))]}


static func _scores_text(wins: Array[int], winner: int) -> Array[String]:
	var a: Array[String] = [str(wins[winner])]
	for p in wins.size():
		if p != winner:
			a.append(str(wins[p]))
	return a


func _badge_row() -> Control:
	var row := HBoxContainer.new()
	row.name = "Badge"
	row.add_theme_constant_override("separation", 22)
	var icon := BadgeIcon.new()
	icon.kind = badge.id
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	var title := Label.new()
	title.name = "BadgeTitle"
	title.text = badge.title
	title.theme_type_variation = &"HeadingLabel"
	title.add_theme_color_override("font_color", Palette.NIGHT_INK)
	title.add_theme_font_size_override("font_size", 58)
	text.add_child(title)
	var line := Label.new()
	line.name = "BadgeLine"
	line.text = badge.line
	line.theme_type_variation = &"SoftLabel"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.x = 380
	text.add_child(line)
	row.add_child(text)
	return row


## Players, most rounds first; the winner's row is shaded.
func _table(desk: MatchDesk) -> Control:
	var setup := desk.setup
	var wins := desk.rules.round_wins
	var winner := desk.rules.match_winner()
	var order := range(setup.player_count())
	order.sort_custom(func(a: int, b: int) -> bool: return wins[a] > wins[b] or (wins[a] == wins[b] and a < b))
	var box := VBoxContainer.new()
	box.name = "Table"
	box.add_theme_constant_override("separation", 4)
	var head := _tiny("ROUNDS")
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(head)
	var small := setup.player_count() > 3
	for p: int in order:
		var row := PanelContainer.new()
		row.name = "Row%d" % (p + 1)
		var bg := StyleBoxFlat.new()
		bg.set_corner_radius_all(8)
		bg.content_margin_left = 10
		bg.content_margin_right = 22
		bg.content_margin_top = 2 if compact else 6
		bg.content_margin_bottom = 2 if compact else 6
		bg.bg_color = Color(0.93, 0.87, 0.74) if p == winner else Color(0, 0, 0, 0)
		bg.border_width_bottom = 2
		bg.border_color = Palette.CARD_EDGE
		row.add_theme_stylebox_override("panel", bg)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 16)
		row.add_child(h)
		var face := Portrait.new()
		face.show_name = false
		face.color = setup.colors[p]
		face.face = setup.end_face(p, winner)
		face.active = true
		face.custom_minimum_size = Vector2(42, 48) if compact else (Vector2(54, 62) if small else Vector2(64, 74))
		h.add_child(face)
		var name_label := Label.new()
		name_label.text = setup.names[p]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override("font_color", setup.colors[p] if p == winner else Palette.NIGHT_INK)
		name_label.add_theme_font_size_override("font_size", Palette.TEXT_BODY)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(name_label)
		var score := Label.new()
		score.name = "Score"
		score.text = str(wins[p])
		score.theme_type_variation = &"HeadingLabel"
		score.add_theme_font_size_override("font_size", 40 if compact else 56)
		score.add_theme_color_override("font_color", setup.colors[p] if p == winner else Palette.NIGHT_INK)
		score.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		h.add_child(score)
		box.add_child(row)
	return box


## One square per round in the colour of whoever took it, with its flicks under it.
func _squares(desk: MatchDesk) -> Control:
	var flow := HFlowContainer.new()
	flow.name = "Rounds"
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 10)
	for e in desk.rules.history:
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		var sq := RoundSquare.new()
		sq.side = 56.0 if compact else 76.0
		if e.replay:
			sq.color = Color(0.7, 0.7, 0.68)
			sq.letter = "-"
		else:
			sq.color = desk.setup.colors[int(e.winner)]
			sq.letter = desk.setup.names[int(e.winner)].left(1).to_upper()
		col.add_child(sq)
		var f := Label.new()
		f.text = str(int(e.flicks))
		f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		f.theme_type_variation = &"SoftLabel"
		f.add_theme_font_size_override("font_size", Palette.TEXT_TINY)
		col.add_child(f)
		flow.add_child(col)
	return flow


func _tiny(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"TinyCapsLabel"
	return l


## A round's square: rounded, in the winner's colour, with their initial.
class RoundSquare extends Control:
	var color := Palette.NIGHT_INK
	var letter := "P"
	var side := 76.0

	func _ready() -> void:
		custom_minimum_size = Vector2(side, side)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var box := StyleBoxFlat.new()
		box.bg_color = color
		box.set_corner_radius_all(14)
		box.shadow_color = Color(0, 0, 0, 0.25)
		box.shadow_size = 3
		box.shadow_offset = Vector2(0, 3)
		draw_style_box(box, Rect2(Vector2.ZERO, size))
		var font: Font = load("res://fonts/anton_regular.ttf")
		var fs := int(size.y * 0.5)
		var w := font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(font, Vector2((size.x - w.x) * 0.5, (size.y + font.get_ascent(fs) - font.get_descent(fs)) * 0.5),
			letter, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.WHITE)


## The badge's round red mark with a white sign drawn in it.
class BadgeIcon extends Control:
	var kind := &"steady_win"

	func _ready() -> void:
		custom_minimum_size = Vector2(104, 104)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.5
		draw_circle(c + Vector2(0, 4), r, Color(0, 0, 0, 0.2))
		draw_circle(c, r, Palette.RED)
		draw_arc(c, r - 4, 0, TAU, 48, Color(1, 1, 1, 0.25), 3, true)
		var s := r * 0.5
		var w := Palette.WHITE
		match kind:
			&"came_from_behind":      # an arrow going up
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.9, 0), c + Vector2(s * 0.35, 0),
					c + Vector2(s * 0.35, s * 0.8), c + Vector2(-s * 0.35, s * 0.8), c + Vector2(-s * 0.35, 0), c + Vector2(-s * 0.9, 0)]), w)
			&"last_round":            # a flag
				draw_line(c + Vector2(-s * 0.6, -s), c + Vector2(-s * 0.6, s), w, s * 0.22, true)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.5, -s), c + Vector2(s * 0.9, -s * 0.55),
					c + Vector2(-s * 0.5, -s * 0.1)]), w)
			&"clean_sweep":           # a star
				var pts := PackedVector2Array()
				for i in 10:
					var a := -PI / 2 + TAU * i / 10.0
					pts.append(c + Vector2(cos(a), sin(a)) * (s if i % 2 == 0 else s * 0.45))
				draw_colored_polygon(pts, w)
			&"quick_finish":          # a lightning bolt
				draw_colored_polygon(PackedVector2Array([c + Vector2(s * 0.2, -s), c + Vector2(-s * 0.55, s * 0.1),
					c + Vector2(-s * 0.05, s * 0.1), c + Vector2(-s * 0.25, s), c + Vector2(s * 0.55, -s * 0.15),
					c + Vector2(s * 0.05, -s * 0.15)]), w)
			_:                        # a tick
				draw_polyline(PackedVector2Array([c + Vector2(-s * 0.7, 0), c + Vector2(-s * 0.15, s * 0.55),
					c + Vector2(s * 0.75, -s * 0.5)]), w, s * 0.28, true)
