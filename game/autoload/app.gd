extends Node
## Switches screens. Screens are 2D pages drawn on a layer above the 3D classroom,
## which stays loaded in the main scene behind every menu.

signal screen_changed(screen_name: StringName)

const SCREENS_DIR := "res://screens/"
const HOME := &"home_screen"

var current_screen: Control = null
var current_screen_name: StringName = &""
## The screen shown before this one (the Pen Box goes back to where it was opened from).
var previous_screen_name: StringName = &""
## Who plays the next match (MatchSetup), set by the screens before the match desk.
## The match desk takes it and clears it; null means the default two players.
var next_match: RefCounted = null
## A kept match to carry on (see MatchSave), set by "Carry on"; the match desk clears it.
var resume_match := {}

## Still menus (nothing moving behind them) draw at this rate to save battery.
## A screen says it is still through an `is_still() -> bool` method.
const STILL_FPS := 30
## Back requests closer together than this are one press of the back button.
const BACK_GAP_MS := 250
var _last_back_ms := -1
## Seconds between checks of the pipeline cache file.
const CACHE_CHECK_EVERY := 5.0

var _layer: CanvasLayer
var _fps: FrameRate


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "ScreenLayer"
	_layer.layer = 10
	add_child(_layer)
	_fps = FrameRate.new()
	_fps.name = "FrameRate"
	add_child(_fps)


func _ready() -> void:
	var win := get_window()
	ScreenFit.apply(win)
	win.size_changed.connect(func() -> void: ScreenFit.apply(win))
	# Godot saves the graphics pipeline cache as the game runs; on some phones the file
	# comes out a little long and is thrown away on the next start (PipelineCacheFix).
	# Trim it now and then while the game runs, and whenever it goes to the background.
	var t := Timer.new()
	t.name = "PipelineCacheTimer"
	t.wait_time = CACHE_CHECK_EVERY
	t.process_mode = Node.PROCESS_MODE_ALWAYS
	t.timeout.connect(PipelineCacheFix.trim)
	add_child(t)
	t.start()


## Android's back button (and the tests): the current screen's back() if it has one,
## otherwise the home screen. Home asks before closing the game.
func go_back() -> void:
	if is_instance_valid(current_screen) and current_screen.has_method("back"):
		current_screen.call("back")
	elif current_screen_name != HOME and has_screen(HOME):
		show_screen(HOME)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# On the phone one press of Android's back button arrived twice (seen on the Galaxy:
		# the ladder went home and at once asked "Leave the game?"), so a second request
		# within BACK_GAP_MS of the first is the same press.
		var now := Time.get_ticks_msec()
		if _last_back_ms >= 0 and now - _last_back_ms < BACK_GAP_MS:
			return
		go_back()
		# Counted from when the step is done: opening a screen can take longer than the gap,
		# and the second request waits behind it (the certificate went past the ladder, home).
		_last_back_ms = Time.get_ticks_msec()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		PipelineCacheFix.trim()


## True when res://screens/<screen_name>.tscn exists (links to pages not built yet stay hidden).
func has_screen(screen_name: StringName) -> bool:
	return ResourceLoader.exists(SCREENS_DIR + String(screen_name) + ".tscn")


## Shows res://screens/<screen_name>.tscn and frees the previous screen.
## Returns false if the screen does not exist.
func show_screen(screen_name: StringName) -> bool:
	var path := SCREENS_DIR + String(screen_name) + ".tscn"
	if not ResourceLoader.exists(path):
		push_error("App: no screen at %s" % path)
		return false
	var scene: PackedScene = load(path)
	var screen := scene.instantiate() as Control
	if screen == null:
		push_error("App: %s must have a Control as its root" % path)
		return false
	if is_instance_valid(current_screen):
		_layer.remove_child(current_screen)
		current_screen.queue_free()
	current_screen = screen
	previous_screen_name = current_screen_name
	current_screen_name = screen_name
	_layer.add_child(screen)
	screen_changed.emit(screen_name)
	return true


## True when the current screen says nothing moves (see STILL_FPS).
func is_still() -> bool:
	return is_instance_valid(current_screen) and current_screen.has_method("is_still") \
		and current_screen.call("is_still")


## The frame cap for a moving or still screen. moving_cap 0 means uncapped (desktop):
## that stays as it is. The battery saver (a setting, for older phones) draws every
## screen at STILL_FPS: half the graphics work in play. The physics keeps its own
## 240 steps a second, so the pens move the same; only fewer pictures are drawn.
static func frame_cap(moving_cap: int, still: bool, saver := false) -> int:
	if saver:
		return STILL_FPS if moving_cap <= 0 else mini(STILL_FPS, moving_cap)
	if moving_cap <= 0 or not still:
		return moving_cap
	return mini(STILL_FPS, moving_cap)


## Sets the frame cap each frame, also while the game is paused (the pause menu is still).
class FrameRate:
	extends Node
	var moving_cap := -1

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		moving_cap = Engine.max_fps

	func _process(_delta: float) -> void:
		var cap := App.frame_cap(moving_cap, (get_parent() as Node).call("is_still"), Settings.is_on(&"battery_saver"))
		if Engine.max_fps != cap:
			Engine.max_fps = cap
