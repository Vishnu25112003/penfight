extends Node
## Switches screens. Screens are 2D pages drawn on a layer above the 3D classroom,
## which stays loaded in the main scene behind every menu.

signal screen_changed(screen_name: StringName)

const SCREENS_DIR := "res://screens/"

var current_screen: Control = null
var current_screen_name: StringName = &""
## Who plays the next match (MatchSetup), set by the screens before the match desk.
## The match desk takes it and clears it; null means the default two players.
var next_match: RefCounted = null
## A kept match to carry on (see MatchSave), set by "Carry on"; the match desk clears it.
var resume_match := {}

var _layer: CanvasLayer


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "ScreenLayer"
	_layer.layer = 10
	add_child(_layer)


func _ready() -> void:
	var win := get_window()
	ScreenFit.apply(win)
	win.size_changed.connect(func() -> void: ScreenFit.apply(win))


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
	current_screen_name = screen_name
	_layer.add_child(screen)
	screen_changed.emit(screen_name)
	return true
