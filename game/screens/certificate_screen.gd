class_name CertificateScreen
extends Control
## The champion's certificate (Plan/Screens/Solo Championship.md): a framed sheet with the
## player's name, the date they took the title, their points and the Triangle Crown.
## "Save picture" writes it as a PNG in the game's own folder and, on a phone, puts a copy in
## the gallery, because players cannot open the game's folder there; sharing straight
## from the game comes with the Android share sheet.

const SHEET := Vector2(1000, 1300)
const PICTURE_PATH := "user://certificate.png"

var dim: ColorRect
var sheet: CertificateSheet
var save_button: PaperButton
var ladder_button: PaperButton
var saved_label: Label
var buttons: HBoxContainer


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not SoloProgress.ever_champion():
		App.show_screen.call_deferred(&"solo_ladder")
		return
	dim = ColorRect.new()
	dim.color = Color(0.05, 0.04, 0.03, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	sheet = CertificateSheet.new()
	sheet.name = "Sheet"
	sheet.player_name = PlayerProfile.player_name() if PlayerProfile.has_name() else "Our champion"
	sheet.date_text = SoloProgress.champion_on()
	sheet.points = SoloProgress.points()
	add_child(sheet)
	buttons = HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 22)
	add_child(buttons)
	save_button = PaperButton.new()
	save_button.name = "SavePicture"
	save_button.kind = PaperButton.Kind.SMALL       # light paper: readable over the dark room
	save_button.text = "Save picture"
	save_button.pressed.connect(save_picture)
	buttons.add_child(save_button)
	ladder_button = PaperButton.new()
	ladder_button.name = "ToLadder"
	ladder_button.text = "Defend your title" if SoloProgress.is_champion() else "To the ladder"
	ladder_button.pressed.connect(back)
	buttons.add_child(ladder_button)
	saved_label = Label.new()
	saved_label.name = "Saved"
	saved_label.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	saved_label.add_theme_color_override("font_color", Palette.PAPER_LIGHT)
	saved_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(saved_label)
	resized.connect(_layout)
	_layout()
	Motion.slide_in(sheet, Vector2(0, size.y * 0.3))
	Sound.play(&"stamp")
	_grab.call_deferred(ladder_button)


func _layout() -> void:
	if sheet == null:
		return
	var insets := ScreenFit.safe_insets(get_window())
	var bsize := buttons.get_combined_minimum_size()
	var room := size - Vector2(insets.x + insets.z + 56, insets.y + insets.w + bsize.y + 120)
	var s := minf(room.x / SHEET.x, room.y / SHEET.y)
	sheet.size = SHEET
	sheet.scale = Vector2(s, s)
	sheet.position = Vector2((size.x - SHEET.x * s) * 0.5, insets.y + 28)
	buttons.size = bsize
	buttons.position = Vector2((size.x - bsize.x) * 0.5, sheet.position.y + SHEET.y * s + 28)
	saved_label.size = Vector2(size.x, 50)
	saved_label.position = Vector2(0, buttons.position.y + bsize.y + 8)


## The sheet as a picture, at its own size.
func picture() -> Image:
	var vp := SubViewport.new()
	vp.size = Vector2i(SHEET)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var copy := CertificateSheet.new()
	copy.theme = theme
	copy.player_name = sheet.player_name
	copy.date_text = sheet.date_text
	copy.points = sheet.points
	copy.size = SHEET
	vp.add_child(copy)
	add_child(vp)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return img


func save_picture() -> void:
	var img: Image = await picture()
	if img == null or img.is_empty() or img.save_png(PICTURE_PATH) != OK:
		saved_label.text = "Could not save the picture."
		return
	saved_label.text = saved_words(_add_to_gallery(ProjectSettings.globalize_path(PICTURE_PATH)))
	Sound.play(&"paper")


## Puts a copy of the picture in the phone's gallery through Android's own MediaStore, which
## needs no permission on Android 10 and later (a plain file in Pictures is refused).
## False when it could not: not on Android, or an older one.
static func _add_to_gallery(file: String) -> bool:
	if not (OS.has_feature("android") and Engine.has_singleton("AndroidRuntime")):
		return false
	var activity: Variant = Engine.get_singleton("AndroidRuntime").getActivity()
	var media: Variant = JavaClassWrapper.wrap("android.provider.MediaStore$Images$Media")
	if activity == null or media == null:
		return false
	var added: Variant = media.insertImage(activity.getContentResolver(), file, "Pen Fighters certificate", "Class Champion")
	return added != null and String(added) != ""


static func saved_words(in_gallery: bool) -> String:
	return "Saved in your phone's gallery." if in_gallery else "Saved in the game's folder."


func back() -> void:
	App.show_screen(&"solo_ladder")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		back()


## The certificate itself: a light sheet with a double frame, words in the middle, the
## prize pen and a round stamp.
class CertificateSheet:
	extends Control

	var player_name := ""
	var date_text := ""
	var points := 0
	var box: VBoxContainer

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		box = VBoxContainer.new()
		box.add_theme_constant_override("separation", 18)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.position = Vector2(90, 110)
		box.size = Vector2(820, 1080)
		add_child(box)
		var anton: Font = load("res://fonts/anton_regular.ttf")
		_line("PEN FIGHTERS", 40, Palette.INK, anton)
		_line("CLASS CHAMPION", 112, Palette.RED_INK, anton)
		_line("This is to say that", 44, Palette.INK_SOFT)
		var n := _line(player_name, 96, Palette.INK, anton)
		n.name = "PlayerName"
		_line("beat all eleven classmates at the desk\nand won the Triangle Crown.", 44, Palette.INK)
		var pen := PenCollection.pen_data(PenCollection.PRIZE)
		var pic := TextureRect.new()
		pic.texture = pen.icon if pen else null
		pic.custom_minimum_size = Vector2(0, 150)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box.add_child(pic)
		var when := _line("%s  ·  %d points" % [_nice_date(date_text), points], 40, Palette.INK_SOFT)
		when.name = "When"

	func _line(text: String, font_size: int, color: Color, font: Font = null) -> Label:
		var l := Label.new()
		l.text = text
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", font_size)
		l.add_theme_color_override("font_color", color)
		if font:
			l.add_theme_font_override("font", font)
		box.add_child(l)
		return l

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(Rect2(r.position + Vector2(10, 16), r.size), Color(0, 0, 0, 0.25))
		draw_rect(r, Palette.PAPER_LIGHT)
		draw_rect(r.grow(-30), Palette.INK, false, 8.0)
		draw_rect(r.grow(-48), Palette.GOLD, false, 4.0)
		draw_rect(r.grow(-60), Palette.INK, false, 2.0)
		Stamp.draw(self, Vector2(size.x - 190, size.y - 170), "CHAMPION", 46, Palette.RED, -14.0, Color(1, 1, 1, 0.0))

	static func _nice_date(iso: String) -> String:
		var parts := iso.split("-")
		if parts.size() != 3:
			return iso
		const MONTHS := ["January", "February", "March", "April", "May", "June", "July", "August",
			"September", "October", "November", "December"]
		var m := int(parts[1])
		if m < 1 or m > 12:
			return iso
		return "%d %s %s" % [int(parts[2]), MONTHS[m - 1], parts[0]]


## Focus for a gamepad, if the screen is still shown by then.
func _grab(c: Control) -> void:
	if is_instance_valid(c) and c.is_inside_tree():
		c.grab_focus()
