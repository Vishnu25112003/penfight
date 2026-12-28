class_name SoloEntryScreen
extends InfoScreen
## Solo Entry (Plan/Screens/Solo Entry.md): the sign-up sheet for the class ladder. The prize
## pen, who stands in the way, how points work, and a name field. "I'm in" keeps the name
## and goes on to the first rival. A player who already has a name never sees this page:
## open_solo() goes straight on. The small tin in the corner opens the Pen Box.
## The name stays on this phone; the page says so. Sign in shows once Sign In is built.

const PAGE_W := 860.0
const BOX_SIZE := 220.0
const NOTE_LOCAL := "Your name stays on this phone. Nobody else sees it."
## Where the match is played (tests point this at an empty screen: the desk needs the room).
static var match_screen := &"match_desk"

var name_field: LineEdit
var note: Label
var deal_button: PaperButton
var sign_in_link: LinkButton
var box_button: TextureButton
var kicker: Label
var prize_picture: TextureRect
var prize_name: Label
var points_line: Label
var prize_kicker: Label


## The solo button on the home screen: this page for a new player, else straight on.
static func open_solo() -> void:
	if PlayerProfile.has_name():
		go_on()
	else:
		App.show_screen(&"solo_entry")


## The ladder once it exists; until then, a match against the first rival.
static func go_on() -> void:
	if App.has_screen(&"solo_ladder"):
		App.show_screen(&"solo_ladder")
		return
	App.next_match = first_match()
	App.show_screen(match_screen)


## The player (their name and chosen pen) against the first rival on the ladder.
static func first_match() -> MatchSetup:
	var s := MatchSetup.default_for(2)
	var rival := RivalData.load_rival(RivalData.LADDER[0])
	s.names[0] = PlayerProfile.player_name()
	s.pen_ids[0] = PenCollection.chosen()
	s.names[1] = rival.display_name
	s.pen_ids[1] = rival.pen_id
	s.rivals = [&"", rival.id] as Array[StringName]
	s.opener = 0
	return s


func _title() -> String:
	return "BEAT THE CLASS"


func _page_max() -> float:
	return PAGE_W


func _build() -> void:
	content.add_theme_constant_override("separation", 14)
	var prize := PenCollection.pen_data(PenCollection.PRIZE)
	kicker = _center(_text("ELEVEN CLASSMATES. ONE PRIZE.", Palette.TEXT_SMALL, Palette.INK_SOFT))
	content.add_child(kicker)
	var picture := TextureRect.new()
	prize_picture = picture
	picture.name = "Prize"
	picture.texture = prize.icon if prize else null
	picture.custom_minimum_size = Vector2(0, 120)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(picture)
	prize_kicker = _center(_text("THE PRIZE PEN", Palette.TEXT_SMALL, Palette.INK_SOFT))
	content.add_child(prize_kicker)
	prize_name = _center(_text(prize.display_name.to_upper() if prize else "", 80, Palette.INK))
	prize_name.name = "PrizeName"
	prize_name.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
	content.add_child(prize_name)
	content.add_child(_center(_text("Beat all %d of them, one desk at a time, and it is yours." % RivalData.LADDER.size())))
	points_line = _center(_text("Every win earns points, more for the tougher ones. Every loss takes some away.", Palette.TEXT_SMALL, Palette.INK_SOFT))
	content.add_child(points_line)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 16)
	content.add_child(gap)
	name_field = LineEdit.new()
	name_field.name = "NameField"
	name_field.placeholder_text = "WRITE YOUR NAME"
	name_field.max_length = NameCheck.MAX
	name_field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_field.custom_minimum_size = Vector2(0, 110)
	name_field.add_theme_font_size_override("font_size", 56)
	name_field.add_theme_color_override("font_color", Palette.INK)
	name_field.add_theme_color_override("font_placeholder_color", Color(Palette.INK_SOFT, 0.55))
	name_field.add_theme_color_override("caret_color", Palette.INK)
	var under := StyleBoxFlat.new()
	under.bg_color = Color(1, 1, 1, 0.0)
	under.border_color = Palette.INK_SOFT
	under.border_width_bottom = 4
	for st in [&"normal", &"read_only"]:
		name_field.add_theme_stylebox_override(st, under)
	var focus := under.duplicate() as StyleBoxFlat
	focus.border_color = Palette.INK
	focus.border_width_bottom = 6
	name_field.add_theme_stylebox_override(&"focus", focus)
	name_field.text_submitted.connect(func(_t: String) -> void: deal_in())
	name_field.text_changed.connect(func(_t: String) -> void: _show_note(""))
	content.add_child(name_field)
	note = _center(_text(NOTE_LOCAL, Palette.TEXT_TINY, Palette.INK_SOFT))
	note.name = "Note"
	content.add_child(note)

	deal_button = PaperButton.new()
	deal_button.name = "DealIn"
	deal_button.kind = PaperButton.Kind.SECOND
	deal_button.text = "I'M IN"
	deal_button.pressed.connect(deal_in)
	content.add_child(deal_button)

	if App.has_screen(&"sign_in"):
		sign_in_link = LinkButton.new()
		sign_in_link.name = "SignIn"
		sign_in_link.text = "Played on another phone? Sign in  ›"
		sign_in_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
		sign_in_link.add_theme_color_override("font_color", Palette.INK)
		sign_in_link.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sign_in_link.pressed.connect(App.show_screen.bind(&"sign_in"))
		content.add_child(sign_in_link)

	# The tin in the corner of the empty desk: opens the Pen Box, which comes back here.
	if App.has_screen(&"pen_box"):
		box_button = TextureButton.new()
		box_button.name = "BoxButton"
		box_button.texture_normal = load("res://room/pen_box/pen_box_closed.png")
		box_button.ignore_texture_size = true
		box_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		box_button.tooltip_text = "your pens"
		box_button.focus_mode = Control.FOCUS_ALL
		box_button.pressed.connect(App.show_screen.bind(&"pen_box"))
		box_button.button_down.connect(func() -> void: Sound.play(&"tin"))
		add_child(box_button)


func _focus_target() -> Control:
	return name_field


## Keeps the name and goes on, or says what is wrong with it.
func deal_in() -> void:
	var problem := PlayerProfile.set_player_name(name_field.text)
	if problem != "":
		_show_note(problem)
		Motion.shake(name_field)
		return
	Sound.play(&"paper")
	go_on()


func _show_note(problem: String) -> void:
	note.text = problem if problem != "" else NOTE_LOCAL
	note.add_theme_color_override("font_color", Palette.RED_INK if problem != "" else Palette.INK_SOFT)


func _layout() -> void:
	# Short screens: a tighter sheet, so the name and "I'm in" show without scrolling.
	var short := size.y < 1300.0
	var very_short := size.y < 900.0
	kicker.visible = not short
	points_line.visible = not very_short
	prize_kicker.visible = not very_short
	prize_picture.visible = not very_short
	prize_picture.custom_minimum_size.y = 70.0 if short else 150.0
	prize_name.add_theme_font_size_override("font_size", 60 if short else 80)
	heading.add_theme_font_size_override("font_size", 56 if short else 72)
	page.padding = Vector4(110, 30, 48, 30) if short else Vector4(110, 70, 48, 80)
	super._layout()
	if box_button:
		var insets := ScreenFit.safe_insets(get_window())
		box_button.size = Vector2(BOX_SIZE, BOX_SIZE)
		box_button.position = Vector2(insets.x + EDGE * 0.5, size.y - insets.w - BOX_SIZE - EDGE * 0.5)


func _center(l: Label) -> Label:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
