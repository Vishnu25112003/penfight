class_name LoadingScreen
extends CanvasLayer
## The first thing a player sees (Plan/Screens/Loading Screen.md). A torn notebook strip on
## a dark background while the classroom loads; a pen slides along under the strip as the
## progress bar. The classroom loads on the main thread once the strip is showing: loading
## it on a background thread froze the Galaxy test phone (Mali-G68) for good on its first
## frame, so the pen runs to a third, the screen holds still while the room loads, and the
## pen then runs to the end. When loading ends it puts the game in the tree, waits
## until the game has drawn, then fades away, so there is no flash between the two.
## It is the project's main scene (loading.tscn). It sits on a layer above the game's
## screens until it has faded out.

signal loaded(scene: PackedScene)
signal finished

const NEXT_SCENE := "res://main.tscn"
const THEME := preload("res://ui/theme.tres")
const PEN_PICTURE := preload("res://art/pens/needle_icon.png")
## Background: dark brown-grey, darker in the corners. The boot splash uses BG too
## (application/boot_splash/bg_color), so the switch from the splash shows no flash.
const BG := Color("#38342C")
const BG_EDGE := Color("#24211C")
const HEADING := "THE BELL IS ABOUT TO RING."
const LINE := "Getting the desk ready for you."
const FAIL_HEADING := "THE CLASSROOM DOOR IS STUCK."
const FAIL_LINE := "Something went wrong while loading."
## How fast the pen may move along the strip (share of the strip a second), so a jump in
## loading progress still reads as the pen sliding.
const PEN_SPEED := 1.6
## Once the room has loaded, the pen runs the rest of the way this much faster: nothing is
## left to wait for.
const DONE_SPEED := 4.0
const STRIP_WIDTH := 0.84       # share of the screen width, at most STRIP_MAX
const STRIP_MAX := 1100.0
const FADE_TIME := 0.25

## The scene to load; tests point it elsewhere.
var target_path := NEXT_SCENE
## When the scene has loaded: put it in the tree and fade away. Tests turn it off.
var auto_enter := true

var root: Control
var strip: NotebookPage
var heading: Label
var line: Label
var pen: TextureRect
var try_again: PaperButton

var progress := 0.0             # real loading progress, 0 to 1
var shown := 0.0                # where the pen is, 0 to 1
var failed := false
var _loading := false
var _done := false
var _scene: PackedScene
## Where the pen waits while the room loads, and how many frames it waits there first, so
## the strip and pen are on the screen before the screen holds still.
const LOAD_AT := 0.35
const SETTLE_FRAMES := 3
var _settle := 0


func _ready() -> void:
	layer = 100
	_build()
	start()


func _build() -> void:
	root = Control.new()
	root.name = "Root"
	root.theme = THEME
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var bg := TextureRect.new()
	bg.name = "Background"
	var grad := Gradient.new()
	grad.set_color(0, BG)
	grad.set_color(1, BG_EDGE)
	grad.set_offset(0, 0.25)
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.15, 1.15)
	tex.width = 256
	tex.height = 256
	bg.texture = tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	strip = NotebookPage.new()
	strip.name = "Strip"
	strip.tilt_degrees = -1.0
	strip.rule_spacing = 44.0
	strip.margin_x = 40.0
	strip.tear_depth = 22.0
	strip.paper_seed = 11
	strip.padding = Vector4(70, 40, 40, 44)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	heading = Label.new()
	heading.name = "Heading"
	heading.text = HEADING
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", Palette.TEXT_HEADING - 16)
	heading.add_theme_color_override("font_color", Palette.INK)
	box.add_child(heading)
	line = Label.new()
	line.name = "Line"
	line.text = LINE
	line.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	line.add_theme_color_override("font_color", Palette.INK_SOFT)
	box.add_child(line)
	strip.add_child(box)
	root.add_child(strip)

	pen = TextureRect.new()
	pen.name = "Pen"
	pen.texture = PEN_PICTURE
	pen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pen)

	try_again = PaperButton.new()
	try_again.name = "TryAgain"
	try_again.text = "Try again"
	try_again.visible = false
	try_again.pressed.connect(retry)
	root.add_child(try_again)

	root.resized.connect(_layout)
	_layout()
	Motion.slide_in(strip, Vector2(0, -root.size.y * 0.5))


## Starts (or restarts) loading target_path.
func start() -> void:
	failed = false
	progress = 0.0
	_done = false
	_scene = null
	_settle = 0
	if not ResourceLoader.exists(target_path):
		_fail("missing")
		return
	_loading = true


func retry() -> void:
	try_again.visible = false
	heading.text = HEADING
	line.text = LINE
	shown = 0.0
	start()


func _process(delta: float) -> void:
	if _loading:
		progress = LOAD_AT
		if shown >= LOAD_AT:
			_settle += 1
		if _settle > SETTLE_FRAMES:
			_loading = false
			_scene = load(target_path) as PackedScene
			if _scene == null:
				_fail("loading")
			else:
				progress = 1.0
	shown = move_toward(shown, progress, PEN_SPEED * (DONE_SPEED if progress >= 1.0 else 1.0) * delta)
	_place_pen()
	if not failed and not _loading and not _done and progress >= 1.0 and shown >= 1.0:
		_done = true
		_enter()


func _fail(why: String) -> void:
	failed = true
	_loading = false
	push_warning("LoadingScreen: %s failed (%s)" % [target_path, why])
	heading.text = FAIL_HEADING
	line.text = FAIL_LINE
	try_again.visible = true
	_layout()
	try_again.grab_focus.call_deferred()


func _enter() -> void:
	var scene := _scene
	if scene == null:
		_done = false
		_fail("not a scene")
		return
	loaded.emit(scene)
	if not auto_enter:
		return
	var game := scene.instantiate()
	if game == null:
		_done = false
		_fail("instantiate")
		return
	var tree := get_tree()
	tree.root.add_child(game)
	tree.current_scene = game
	# Stay on top until the game has drawn its first frames, then fade away.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var tw := root.create_tween()
	tw.tween_property(root, "modulate:a", 0.0, 0.0 if Motion.reduce_motion else FADE_TIME)
	await tw.finished
	finished.emit()
	queue_free()


func _layout() -> void:
	if root == null:
		return
	var view := root.size
	var w := minf(view.x * STRIP_WIDTH, STRIP_MAX)
	strip.size = Vector2(w, 0)
	strip.size = Vector2(w, strip.get_combined_minimum_size().y)
	strip.position = (view - strip.size) * 0.5
	var b := try_again.get_combined_minimum_size()
	try_again.size = Vector2(minf(w * 0.6, 560.0), b.y)
	try_again.position = Vector2((view.x - try_again.size.x) * 0.5, strip.position.y + strip.size.y + 90.0)
	_place_pen()


## The pen lies under the strip; its tip moves from the strip's left end to its right end.
func _place_pen() -> void:
	if pen == null or strip == null:
		return
	var pen_w := strip.size.x * 0.34
	var pen_h := pen_w * float(PEN_PICTURE.get_height()) / float(PEN_PICTURE.get_width())
	pen.size = Vector2(pen_w, pen_h)
	var left := strip.position.x - pen_w * 0.55
	var right := strip.position.x + strip.size.x - pen_w * 0.95
	pen.position = Vector2(lerpf(left, right, shown), strip.position.y + strip.size.y + 6.0)
	pen.visible = not failed
