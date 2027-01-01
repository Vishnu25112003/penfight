extends Node
## The player's switches (Plan/Screens/Home Menu.md), kept in user://settings.json and put
## to work at start: the three sound groups, all sound (the pause menu's switch), reduce
## motion, vibration and the battery saver. Registered after Sound, so the buses exist when it applies them.

signal changed(key: StringName, value: bool)

const DEFAULTS := {
	&"room": true,          # Room bus: fans, chatter, the bell
	&"game": true,          # Game bus: pens, chalk, paper
	&"crowd": true,         # Crowd bus: cheers, groans, whispers
	&"sound": true,         # everything (pause menu)
	&"reduce_motion": false,
	&"vibration": true,
	&"battery_saver": false,   # draw 30 frames a second everywhere (App.frame_cap)
	&"low_resolution": false,  # set by AutoResolution on phones that need it; no switch in the menu
}
const BUS_OF := {&"room": &"Room", &"game": &"Game", &"crowd": &"Crowd"}

## Tests point this elsewhere.
static var path := "user://settings.json"
const VERSION := 1

var values := DEFAULTS.duplicate()


func _ready() -> void:
	load_file()


func is_on(key: StringName) -> bool:
	return bool(values.get(key, DEFAULTS.get(key, false)))


## Changes one switch, puts it to work and saves the file.
func set_on(key: StringName, on: bool) -> void:
	if not DEFAULTS.has(key):
		push_error("Settings: no switch %s" % key)
		return
	values[key] = on
	_apply(key)
	save_file()
	changed.emit(key, on)


func load_file() -> void:
	values = DEFAULTS.duplicate()
	var d := SaveFile.read(path, VERSION)
	var saved: Variant = d.get("switches", {})
	if saved is Dictionary:
		for key: StringName in DEFAULTS:
			# Only known switches, and only true or false; anything else keeps its default.
			if saved.get(String(key)) is bool:
				values[key] = saved[String(key)]
	for key: StringName in DEFAULTS:
		_apply(key)


func save_file() -> bool:
	var switches := {}
	for key: StringName in values:
		switches[String(key)] = values[key]
	return SaveFile.write(path, {switches = switches}, VERSION)


## Keeps the switches in another file from now on, starting from the defaults (tests).
func use_file(file: String) -> void:
	path = file
	reset()


## Back to the defaults (tests).
func reset() -> void:
	values = DEFAULTS.duplicate()
	for key: StringName in DEFAULTS:
		_apply(key)


func _apply(key: StringName) -> void:
	var on := is_on(key)
	if BUS_OF.has(key):
		Sound.set_bus_on(BUS_OF[key], on)
	elif key == &"sound":
		Sound.set_all_on(on)
	elif key == &"reduce_motion":
		Motion.reduce_motion = on
