extends Node
## Plays every sound in the game. Autoload "Sound".
##
## Sounds live in res://sound/ as name_1.wav, name_2.wav ... (or name.wav for a single one)
## and are made by sound_src/make_sounds.py. Each play picks a version that was not the last
## one played, with a small random change of pitch, so a hit never sounds the same twice.
## Three buses, set in default_bus_layout.tres: Room (fan, voices, bell), Game (pens, desk,
## chalk, paper) and Crowd (the class watching). Each can be switched off.

const DIR := "res://sound/"
const BUSES: Array[StringName] = [&"Room", &"Game", &"Crowd"]
## name: [versions, bus, loudness in dB at full strength, pitch spread]
const SOUNDS := {
	&"flick": [4, &"Game", -5.0, 0.06],
	&"pen_hit_soft": [4, &"Game", -3.0, 0.08],
	&"pen_hit_hard": [4, &"Game", -1.0, 0.06],
	&"desk_tap": [4, &"Game", -4.0, 0.08],
	&"floor_fall": [4, &"Game", -2.0, 0.05],
	&"paper": [4, &"Game", -9.0, 0.05],
	&"chalk": [3, &"Game", -7.0, 0.04],
	&"stamp": [3, &"Game", -4.0, 0.03],
	&"tin": [3, &"Game", -8.0, 0.04],
	&"cheer": [3, &"Crowd", -5.0, 0.03],
	&"groan": [3, &"Crowd", -5.0, 0.03],
	&"ooh": [3, &"Crowd", -6.0, 0.03],
	&"whispers": [3, &"Crowd", -10.0, 0.03],
	&"school_bell": [1, &"Room", -9.0, 0.0],
}
## Loops: name: [bus, loudness in dB]
const LOOPS := {
	&"slide_loop": [&"Game", -6.0],
	&"fan_loop": [&"Room", -16.0],
	&"voices_loop": [&"Room", -21.0],
}
## The most copies of one sound playing at once; a new one replaces the oldest.
const MAX_AT_ONCE := 3
const QUIETEST := 0.05
const HISTORY_SIZE := 200

## What was played, newest last: {name, version, db} (tests read this).
var history: Array[Dictionary] = []

var _streams := {}               # name -> Array[AudioStream]
var _players := {}               # name -> Array[AudioStreamPlayer]
var _last := {}                  # name -> version played last
var _loops := {}                 # name -> AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
## With no sound device (headless tests) nothing is started, as the dummy driver never
## frees what it was given; history and loop states still work.
var _silent := false
var _loop_on := {}               # name -> true while a loop is on (when silent)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_silent = AudioServer.get_driver_name() == "Dummy"
	for sound_name in SOUNDS:
		var list: Array[AudioStream] = []
		var count: int = SOUNDS[sound_name][0]
		for v in count:
			var path := DIR + (String(sound_name) if count == 1 else "%s_%d" % [sound_name, v + 1]) + ".wav"
			var s := load(path) as AudioStream
			if s == null:
				push_error("Sound: missing %s" % path)
				continue
			list.append(s)
		_streams[sound_name] = list
		_players[sound_name] = []
	for loop_name in LOOPS:
		var s := load(DIR + String(loop_name) + ".wav") as AudioStreamWAV
		if s == null:
			push_error("Sound: missing loop %s" % loop_name)
			continue
		var p := AudioStreamPlayer.new()
		p.name = String(loop_name)
		p.stream = s
		p.bus = LOOPS[loop_name][0]
		p.volume_db = LOOPS[loop_name][1]
		# The slide belongs to the pens, so it stops when the game is paused.
		p.process_mode = Node.PROCESS_MODE_PAUSABLE if loop_name == &"slide_loop" else Node.PROCESS_MODE_ALWAYS
		add_child(p)
		_loops[loop_name] = p


## Plays a sound. strength 0..1 sets the loudness (1 = full). Returns the version played
## (0-based), or -1 when nothing was played.
func play(sound_name: StringName, strength := 1.0) -> int:
	var list: Array = _streams.get(sound_name, [])
	if list.is_empty():
		return -1
	var v := pick_version(list.size(), _last.get(sound_name, -1), _rng)
	_last[sound_name] = v
	var info: Array = SOUNDS[sound_name]
	var db: float = info[2] + linear_to_db(clampf(strength, QUIETEST, 1.0))
	var player := _free_player(sound_name)
	player.stream = list[v]
	player.bus = info[1]
	player.volume_db = db
	player.pitch_scale = 1.0 + _rng.randf_range(-info[3], info[3])
	if not _silent:
		player.play()
	history.append({name = sound_name, version = v, db = db})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	return v


## A version from 0..count-1 that is not last (when there is more than one).
static func pick_version(count: int, last: int, rng: RandomNumberGenerator) -> int:
	if count <= 1:
		return 0
	var v := rng.randi_range(0, count - 2)
	return v + 1 if v >= last and last >= 0 else v


## Sets a loop's loudness 0..1; 0 stops it.
func set_loop(loop_name: StringName, level: float) -> void:
	var p: AudioStreamPlayer = _loops.get(loop_name)
	if p == null:
		return
	if level <= 0.001:
		_loop_on.erase(loop_name)
		if p.playing:
			p.stop()
		return
	p.volume_db = LOOPS[loop_name][1] + linear_to_db(minf(level, 1.0))
	_loop_on[loop_name] = true
	if not p.playing and not _silent:
		p.play(_rng.randf() * p.stream.get_length())


func loop_level_db(loop_name: StringName) -> float:
	var p: AudioStreamPlayer = _loops.get(loop_name)
	return p.volume_db if is_loop_playing(loop_name) else -80.0


func is_loop_playing(loop_name: StringName) -> bool:
	var p: AudioStreamPlayer = _loops.get(loop_name)
	return p != null and (p.playing or (_silent and _loop_on.has(loop_name)))


## The room's own sound: the ceiling fan and the class talking outside.
func start_room() -> void:
	set_loop(&"fan_loop", 1.0)
	set_loop(&"voices_loop", 1.0)


func set_bus_on(bus: StringName, on: bool) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i >= 0:
		AudioServer.set_bus_mute(i, not on)


func is_bus_on(bus: StringName) -> bool:
	var i := AudioServer.get_bus_index(bus)
	return i >= 0 and not AudioServer.is_bus_mute(i)


## All sound on or off (the pause menu's switch).
func set_all_on(on: bool) -> void:
	AudioServer.set_bus_mute(0, not on)


func is_all_on() -> bool:
	return not AudioServer.is_bus_mute(0)


func _free_player(sound_name: StringName) -> AudioStreamPlayer:
	var list: Array = _players[sound_name]
	for p: AudioStreamPlayer in list:
		if not p.playing:
			list.erase(p)
			list.append(p)
			return p
	if list.size() < MAX_AT_ONCE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		list.append(p)
		return p
	var oldest: AudioStreamPlayer = list.pop_front()
	list.append(oldest)
	return oldest


## Stops every sound and loop.
func stop_all() -> void:
	for p in find_children("*", "AudioStreamPlayer", false, false):
		(p as AudioStreamPlayer).stop()
	_loop_on.clear()


func _exit_tree() -> void:
	# Stop and drop everything, so no sound is still held when the game closes.
	for p in find_children("*", "AudioStreamPlayer", false, false):
		(p as AudioStreamPlayer).stop()
		(p as AudioStreamPlayer).stream = null
	_streams.clear()
	_players.clear()
	_loops.clear()
