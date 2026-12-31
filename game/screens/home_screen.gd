class_name HomeScreen
extends Control
## The main menu (Plan/Screens/Home Screen.md): a notebook page lying over the darkened
## classroom. Logo, heading, one line of help, then the ways to play. A row shows only
## when its screen is built, so there are no dead buttons; for now that is Local.
## Local opens a new two-player match, or the "Not over yet" card when a match is kept
## (that card offers Carry on and new match). Android's back button asks before closing.

const PAGE_MAX := 1100.0
## With the solo card beside the list the page may grow to this.
const PAGE_MAX_SIDE := 1500.0
## The space inside the page needed to put the solo card beside the list.
const SIDE_BY_SIDE_FROM := 1150.0
## Screens this wide get the wide layout (a wider page; the solo card will sit on the
## left of the list once Solo Entry exists).
const WIDE_FROM := 1250.0
const EDGE := 28.0
const ANTON := preload("res://fonts/anton_regular.ttf")

const GAME_NAME := Logo.NAME
const HEADING := "READY TO FLICK?"
const HELP := "Bring your friends to the desk."
const SECTION := "PLAY TOGETHER"
const SCROLL_HINT := "scroll for more ↓"

## Links at the foot of the page, shown once their screens exist.
const FOOTER := [["how to play", &"how_to_play"], ["credits", &"credits"]]

## The ways to play. A row shows only when App.has_screen(screen) is true.
const ROWS := [
	{id = &"local", title = "LOCAL", line = "2 to 6 players · one phone", screen = &"match_desk", icon = Icons.Kind.LOCAL},
	{id = &"instant", title = "INSTANT", line = "play someone online right now", screen = &"instant_match", icon = Icons.Kind.INSTANT},
	{id = &"friend", title = "FRIEND", line = "send a friend a link to your desk", screen = &"friend_desk", icon = Icons.Kind.FRIEND},
	{id = &"tournaments", title = "TOURNAMENTS", line = "class leagues and cups", screen = &"tournaments", icon = Icons.Kind.TOURNAMENTS},
]

var dim: ColorRect
var scroll: ScrollContainer
var column: VBoxContainer
var page: NotebookPage
var rows := {}                  # id -> HomeRow, visible rows only
var footer_links := {}          # screen -> LinkButton
var scroll_hint: Label
var quit_card: PanelContainer
var quit_shade: ColorRect = null
var menu_button: IconButton
## The small closed tin at the bottom left: opens the Pen Box.
var box_button: TextureButton
const BOX_SIZE := 280.0
var menu: HomeMenu
var wide := false
## Short screens (landscape phones, small tablets) get a tighter page, so Local shows
## without scrolling.
var compact := false
const COMPACT_BELOW := 1100.0
var heading: Label
var section: Label
var gap: Control
## The solo card (when Solo Entry exists) and the ways to play with people: side by side
## on wide screens, one above the other on phones.
var body: BoxContainer
var solo_card: SoloCard


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The room behind is darkened and cannot be touched.
	dim = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.05, 0.04, 0.03, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	scroll = TouchScroll.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	column = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)

	page = NotebookPage.new()
	page.name = "Page"
	page.tilt_degrees = 0.0
	page.paper_seed = 21
	page.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(page)
	page.add_child(_build_content())

	scroll_hint = Label.new()
	scroll_hint.name = "ScrollHint"
	scroll_hint.text = SCROLL_HINT
	scroll_hint.add_theme_color_override("font_color", Palette.RED_INK)
	scroll_hint.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	scroll_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scroll_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scroll_hint)

	menu_button = IconButton.new()
	menu_button.name = "MenuButton"
	menu_button.icon_kind = IconButton.Icon.MENU
	menu_button.tooltip_text = "settings"
	menu_button.pressed.connect(open_menu)
	add_child(menu_button)

	if App.has_screen(&"pen_box"):
		box_button = TextureButton.new()
		box_button.name = "BoxButton"
		box_button.texture_normal = load("res://room/pen_box/pen_box_closed.png")
		box_button.ignore_texture_size = true
		box_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		box_button.tooltip_text = "your pens"
		box_button.focus_mode = Control.FOCUS_ALL
		box_button.pressed.connect(open_pen_box)
		box_button.button_down.connect(func() -> void: Sound.play(&"tin"))
		add_child(box_button)

	resized.connect(_layout)
	_layout()
	_animate_in()
	_focus_first.call_deferred()


## The solo card's button: Solo Entry for a new player, else straight on.
func start_solo() -> void:
	SoloEntryScreen.open_solo()


## The small tin: opens the Pen Box (it comes back here when shut).
func open_pen_box() -> void:
	App.show_screen(&"pen_box")


## Gives the first row focus (gamepad and keyboard), if the screen is still shown.
func _focus_first() -> void:
	if not is_inside_tree():
		return
	if solo_card:
		solo_card.button.grab_focus()
	elif not rows.is_empty():
		(rows.values()[0] as Control).grab_focus()


func _build_content() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Content"
	box.add_theme_constant_override("separation", 18)

	var logo := Logo.new()
	logo.name = "Logo"
	box.add_child(logo)

	var rule := ColorRect.new()
	rule.color = Palette.INK
	rule.custom_minimum_size = Vector2(0, 4)
	box.add_child(rule)

	heading = _label(HEADING, 96, Palette.INK)
	heading.name = "Heading"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(heading)
	var help := _label(HELP, Palette.TEXT_BODY, Palette.INK_SOFT)
	help.name = "Help"
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(help)

	body = BoxContainer.new()
	body.name = "Body"
	body.vertical = true
	body.add_theme_constant_override("separation", 40)
	box.add_child(body)
	if App.has_screen(&"solo_entry"):
		var solo_column := VBoxContainer.new()
		solo_column.name = "SoloColumn"
		solo_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var solo_gap := Control.new()
		solo_gap.custom_minimum_size = Vector2(0, 14)
		solo_column.add_child(solo_gap)
		solo_card = SoloCard.new()
		solo_card.name = "SoloCard"
		solo_card.start.connect(start_solo)
		solo_column.add_child(solo_card)
		body.add_child(solo_column)
	var people := VBoxContainer.new()
	people.name = "People"
	people.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(people)
	gap = Control.new()
	gap.custom_minimum_size = Vector2(0, 30)
	people.add_child(gap)
	section = _label(SECTION, 60, Palette.INK)
	section.name = "Section"
	people.add_child(section)

	var list := VBoxContainer.new()
	list.name = "Rows"
	list.add_theme_constant_override("separation", 0)
	for r in ROWS:
		if not App.has_screen(r.screen):
			continue
		var row := HomeRow.new()
		row.name = String(r.id).capitalize().replace(" ", "")
		row.setup(r.title, r.line, r.icon)
		row.pressed.connect(_open.bind(r.id))
		list.add_child(row)
		rows[r.id] = row
	people.add_child(list)
	_show_kept_match()

	# Footer: the info pages that are built (terms, privacy and support wait for the lead).
	var footer := HFlowContainer.new()
	footer.name = "Footer"
	footer.alignment = FlowContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("h_separation", 40)
	for f in FOOTER:
		if not App.has_screen(f[1]):
			continue
		var link := LinkButton.new()
		link.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
		link.name = String(f[1]).capitalize().replace(" ", "")
		link.text = f[0]
		link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		link.add_theme_color_override("font_color", Palette.INK_SOFT)
		link.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
		link.pressed.connect(App.show_screen.bind(f[1]))
		footer.add_child(link)
		footer_links[f[1]] = link
	if footer.get_child_count() > 0:
		var gap2 := Control.new()
		gap2.custom_minimum_size = Vector2(0, 20)
		box.add_child(gap2)
		box.add_child(footer)
	return box


## The Local row says "continue" and shows the kept match's score when there is one.
func _show_kept_match() -> void:
	var row := rows.get(&"local") as HomeRow
	if row == null:
		return
	var data := MatchSave.load_data() if MatchSave.exists() else {}
	if data.is_empty():
		row.set_kept("", "")
		row.action = "play"
		return
	var setup := MatchSetup.from_dict(data.setup)
	var rules := MatchRules.from_dict(data.rules)
	var wins := rules.round_wins.map(func(w: int) -> String: return str(w))
	row.set_kept("%d-player match kept" % setup.player_count(), "score " + " - ".join(wins))
	row.action = "continue"


## Where the Local row goes: the kept match's card, the player list once it exists,
## or straight to a new two-player match.
static func local_target() -> StringName:
	if MatchSave.exists():
		return &"saved_match"
	if App.has_screen(&"local_players"):
		return &"local_players"
	return &"match_desk"


func _open(id: StringName) -> void:
	if id == &"local":
		var target := local_target()
		if target == &"match_desk":
			App.next_match = null       # the default two players
		App.show_screen(target)
		return
	for r in ROWS:
		if r.id == id:
			App.show_screen(r.screen)


## The ≡ drop-down: sound, reduce motion, vibration (HomeMenu).
func open_menu() -> void:
	if menu != null:
		return
	menu = HomeMenu.new()
	menu.name = "Menu"
	menu.anchor_top_right = menu_button.position + Vector2(menu_button.size.x, menu_button.size.y + 12)
	menu.closed.connect(_on_menu_closed)
	add_child(menu)


func _on_menu_closed() -> void:
	menu = null
	if is_inside_tree():
		menu_button.grab_focus.call_deferred()


## Android's back button (App.go_back): closes the menu, or asks before closing the game.
func back() -> void:
	if menu != null:
		menu.close()
	elif quit_card != null:
		_close_quit_card()
	else:
		ask_quit()


func ask_quit() -> void:
	if quit_card != null:
		return
	# Over the whole page, so nothing behind the question can be tapped; a tap there stays.
	quit_shade = ColorRect.new()
	quit_shade.name = "QuitShade"
	quit_shade.color = Color(0.05, 0.04, 0.03, 0.45)
	quit_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	quit_shade.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed or e is InputEventScreenTouch and e.pressed:
			_close_quit_card())
	add_child(quit_shade)
	quit_card = PanelContainer.new()
	quit_card.name = "QuitCard"
	quit_card.theme_type_variation = &"Card"
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 22)
	quit_card.add_child(box)
	var title := Label.new()
	title.text = "Leave the game?"
	title.theme_type_variation = &"HeadingLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var stay := PaperButton.new()
	stay.name = "Stay"
	stay.text = "Stay"
	stay.pressed.connect(_close_quit_card)
	box.add_child(stay)
	var leave := PaperButton.new()
	leave.name = "Leave"
	leave.kind = PaperButton.Kind.SMALL
	leave.text = "leave the game"
	leave.add_theme_color_override("font_color", Palette.RED_INK)
	leave.pressed.connect(func() -> void: get_tree().quit())
	box.add_child(leave)
	add_child(quit_card)
	quit_card.custom_minimum_size = Vector2(minf(size.x - 96, 760), 0)
	quit_card.size = quit_card.get_combined_minimum_size()
	quit_card.position = (size - quit_card.size) * 0.5
	Motion.pop_in(quit_card)
	stay.grab_focus.call_deferred()


func _close_quit_card() -> void:
	if quit_card:
		quit_card.queue_free()
		quit_card = null
		quit_shade.queue_free()
		quit_shade = null
	_focus_first.call_deferred()


func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var view := size
	wide = view.x >= WIDE_FROM
	compact = view.y < COMPACT_BELOW
	heading.add_theme_font_size_override("font_size", 70 if compact else 96)
	section.add_theme_font_size_override("font_size", 46 if compact else 60)
	gap.custom_minimum_size.y = 0.0 if compact else 30.0
	if solo_card:
		solo_card.compact = compact
	page.padding = Vector4(110, 36, 48, 40) if compact else Vector4(110, 70, 48, 80)
	# ≡ at the top right. Where the page would sit under it (phones), the page starts below.
	var bsize := menu_button.get_combined_minimum_size()
	menu_button.size = bsize
	menu_button.position = Vector2(view.x - insets.z - EDGE - bsize.x, insets.y + EDGE)
	var w := minf(view.x - insets.x - insets.z - EDGE * 2.0, PAGE_MAX_SIDE if wide and solo_card else PAGE_MAX)
	# Wide enough: narrow the page a little so ≡ sits beside it instead of above it.
	var beside_w := view.x - 2.0 * (bsize.x + EDGE * 2.0)
	if beside_w >= 760.0:
		w = minf(w, beside_w)
	var inside := w - page.padding.x - page.padding.z
	body.vertical = not (wide and solo_card and inside >= SIDE_BY_SIDE_FROM)
	if body.vertical:
		w = minf(w, PAGE_MAX)
	var beside := (view.x - w) * 0.5 >= bsize.x + EDGE * 2.0 - 0.5
	var page_top := insets.y + (0.0 if beside else bsize.y + EDGE)
	scroll.position = Vector2(insets.x, page_top)
	scroll.size = Vector2(view.x - insets.x - insets.z, view.y - page_top - insets.w)
	page.custom_minimum_size = Vector2(w, scroll.size.y - EDGE * 2.0)
	column.add_theme_constant_override("separation", 0)
	# Even margins above and below the page.
	if column.get_child(0) == page:
		var top := Control.new()
		top.custom_minimum_size = Vector2(0, EDGE)
		column.add_child(top)
		column.move_child(top, 0)
		var bottom := Control.new()
		bottom.custom_minimum_size = Vector2(0, EDGE)
		column.add_child(bottom)
	if box_button:
		box_button.size = Vector2(BOX_SIZE, BOX_SIZE)
		box_button.position = Vector2(insets.x + EDGE * 0.5, view.y - insets.w - BOX_SIZE - EDGE * 0.5)
	scroll_hint.size = Vector2(view.x, 60)
	scroll_hint.position = Vector2(0, view.y - insets.w - 70)
	if quit_card:
		quit_card.position = (size - quit_card.size) * 0.5


func _process(_delta: float) -> void:
	# "scroll for more" while some of the page is below the bottom edge.
	var bar := scroll.get_v_scroll_bar()
	var more := bar.max_value - bar.page > 4.0 and scroll.scroll_vertical < bar.max_value - bar.page - 4.0
	scroll_hint.visible = more


func is_still() -> bool:
	return quit_card != null or menu != null


func _animate_in() -> void:
	Motion.slide_in(page, Vector2(0, size.y * 0.35))
	var i := 0
	for row: Control in rows.values():
		if Motion.reduce_motion:
			break
		row.modulate.a = 0.0
		var tw := row.create_tween()
		tw.tween_interval(0.25 + 0.07 * i)
		tw.tween_property(row, "modulate:a", 1.0, 0.2)
		i += 1


func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l


## One way to play: icon, name, a short line, the kept match (Local), and a red arrow.
class HomeRow:
	extends Button

	var icon_kind := 0
	var title_label: Label
	var line_label: Label
	var kept_label: Label
	var score_label: Label
	var action_label: Label
	var action := "play":
		set(v):
			action = v
			if action_label:
				action_label.text = v + "  →"

	func setup(title: String, line: String, kind: int) -> void:
		icon_kind = kind
		flat = true
		focus_mode = Control.FOCUS_ALL
		custom_minimum_size = Vector2(0, 170)
		var hbox := HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.add_theme_constant_override("separation", 24)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pic := IconView.new()
		pic.kind = kind
		pic.custom_minimum_size = Vector2(96, 96)
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(pic)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		words.add_theme_constant_override("separation", -4)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_label = _text(title, 56, Palette.INK)
		line_label = _text(line, Palette.TEXT_SMALL, Palette.INK_SOFT)
		kept_label = _text("", Palette.TEXT_TINY, Palette.RED_INK)
		score_label = _text("", Palette.TEXT_TINY, Palette.INK_SOFT)
		for l in [title_label, line_label, kept_label, score_label]:
			words.add_child(l)
		# Only the description wraps; names, the kept line and the arrow stay on one line.
		line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hbox.add_child(words)
		action_label = _text(action + "  →", Palette.TEXT_SMALL, Palette.RED_INK)
		action_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(action_label)
		add_child(hbox)
		# A Button is not a container: grow the row to its words when they change.
		hbox.minimum_size_changed.connect(_fit)
		set_kept("", "")
		button_down.connect(func() -> void: Motion.press(self))

	func set_kept(kept: String, score: String) -> void:
		kept_label.text = kept
		score_label.text = score
		kept_label.visible = kept != ""
		score_label.visible = score != ""
		_fit()

	func _fit() -> void:
		var hb := get_child(0) as Control
		custom_minimum_size.y = maxf(170.0, hb.get_combined_minimum_size().y + 30.0)

	func _draw() -> void:
		# A faint line under each row, like the page's rules; a soft wash when focused.
		draw_line(Vector2(0, size.y - 1), Vector2(size.x, size.y - 1), Palette.RULE_BLUE, 2.0)
		if has_focus() or is_hovered():
			draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.INK, 0.06))

	func _text(t: String, font_size: int, color: Color) -> Label:
		var l := Label.new()
		l.text = t
		l.add_theme_font_size_override("font_size", font_size)
		l.add_theme_color_override("font_color", color)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return l
