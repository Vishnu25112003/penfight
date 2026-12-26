extends RefCounted
## Tests for sound (Plan/Systems/Sound.md).

var t: SceneTree
var h: RefCounted


func _helper() -> RefCounted:
	if h == null:
		h = load("res://tests/suites/test_match_desk.gd").new()
		h.set("t", t)
	return h


func _sound() -> Node:
	return t.root.get_node("Sound")


## Names played since the last _mark().
func _played(_from: int) -> Array[StringName]:
	var a: Array[StringName] = []
	for e in _sound().history:
		a.append(e.name)
	return a


func _mark() -> int:
	_sound().history.clear()
	return 0


func test_buses_and_files() -> bool:
	for bus in [&"Room", &"Game", &"Crowd"]:
		var i := AudioServer.get_bus_index(bus)
		t.check(i > 0 and AudioServer.get_bus_send(i) == &"Master", "bus %s sends to Master" % bus)
	var missing: Array[String] = []
	for sound_name in _sound().SOUNDS:
		var info: Array = _sound().SOUNDS[sound_name]
		t.check(AudioServer.get_bus_index(info[1]) > 0, "%s plays on a real bus" % sound_name)
		if _sound()._streams[sound_name].size() != info[0]:
			missing.append(String(sound_name))
	t.check(missing.is_empty(), "every version of every sound is there %s" % [missing])
	for hit in [&"pen_hit_soft", &"pen_hit_hard", &"desk_tap", &"floor_fall", &"flick"]:
		t.check(_sound().SOUNDS[hit][0] >= 4, "%s has at least 4 versions" % hit)
	for loop_name in _sound().LOOPS:
		var s := load("res://sound/%s.wav" % loop_name) as AudioStreamWAV
		t.check(s != null and s.loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s loops" % loop_name)
	return true


func test_no_version_twice_in_a_row() -> bool:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var last := -1
	var repeats := 0
	var seen := {}
	for i in 400:
		var v: int = _sound().pick_version(4, last, rng)
		if v == last:
			repeats += 1
		seen[v] = true
		last = v
	t.check_eq(repeats, 0, "never the same version twice in a row")
	t.check_eq(seen.size(), 4, "every version gets played")
	t.check_eq(_sound().pick_version(1, 0, rng), 0, "a single sound is always version 0")
	_mark()
	var prev := -1
	var ok := true
	for i in 20:
		var v: int = _sound().play(&"desk_tap", 0.5)
		ok = ok and v != prev and v >= 0
		prev = v
	t.check(ok, "play() never repeats the last version")
	t.check(_sound().get_children().filter(func(c: Node) -> bool: return c is AudioStreamPlayer).size() < 40, "players are reused")
	return true


func test_loudness_follows_strength() -> bool:
	t.check(MatchSounds.hit_level(Pen.IMPACT_MIN) < MatchSounds.hit_level(4.0), "a harder hit is louder")
	t.check(MatchSounds.hit_level(4.0) < MatchSounds.hit_level(MatchSounds.HIT_FULL), "and louder still up to full")
	t.check_eq(MatchSounds.hit_level(50.0), 1.0, "full loudness at most")
	t.check(MatchSounds.hit_level(0.0) > 0.0, "the softest hit is still heard")
	t.check_eq(MatchSounds.slide_level(0.0), 0.0, "a still pen makes no slide")
	t.check(MatchSounds.slide_level(2.0) < MatchSounds.slide_level(5.0), "a faster slide is louder")
	t.check_eq(MatchSounds.slide_level(20.0), 1.0, "slide at full loudness at most")
	_mark()
	_sound().play(&"pen_hit_soft", 0.2)
	_sound().play(&"pen_hit_soft", 1.0)
	var hist: Array = _sound().history
	t.check(hist[0].db < hist[1].db - 10.0, "strength 0.2 plays about 14 dB quieter than 1.0")
	var pen := Pen.new()
	t.check_eq(MatchSounds.hit_sound(pen, 1.5), &"pen_hit_soft", "a light pen on pen is the soft click")
	t.check_eq(MatchSounds.hit_sound(pen, 6.0), &"pen_hit_hard", "a hard pen on pen is the hard click")
	pen.free()
	return true


func test_bus_switches() -> bool:
	for bus in [&"Room", &"Game", &"Crowd"]:
		_sound().set_bus_on(bus, false)
		t.check(not _sound().is_bus_on(bus), "%s can be switched off" % bus)
		_sound().set_bus_on(bus, true)
		t.check(_sound().is_bus_on(bus), "%s can be switched on" % bus)
	var was: bool = _sound().is_all_on()
	_sound().set_all_on(false)
	t.check(AudioServer.is_bus_mute(0), "all sound off mutes Master")
	_sound().set_all_on(was)
	return true


func test_pens_make_hit_sounds() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	await t.process_frame
	for i in 240:
		await t.physics_frame
	_mark()
	for i in 240:
		await t.physics_frame
	t.check(_played(0).is_empty(), "pens resting on the desk make no sound")
	t.check(not _sound().is_loop_playing(&"slide_loop"), "no slide sound at rest")
	# Drop pen 2 from 5 cm onto the desk.
	var pen := desk.pens[1]
	pen.set_pose(pen.global_transform.translated(Vector3(0, 0.5, 0)))
	for i in 120:
		await t.physics_frame
	var taps := _played(0).count(&"desk_tap")
	t.check(taps >= 1 and taps <= 4, "a pen dropped on the desk taps it (%d)" % taps)
	# Pen 1 flicked hard into pen 2.
	_mark()
	var a := desk.pens[0]
	var b := desk.pens[1]
	b.set_pose(Transform3D(b.global_transform.basis, a.global_position + Vector3(0, 0, -1.5)))
	for i in 60:
		await t.physics_frame
	_mark()
	desk.aim.flicked.emit(a, a.balance_point(), Vector3(0, 0, -1), PenPhysics.MAX_PULL)
	var slid := false
	for i in 240:
		await t.physics_frame
		slid = slid or _sound().is_loop_playing(&"slide_loop")
	var heard := _played(0)
	t.check(heard[0] == &"flick", "the flick is heard first")
	t.check(heard.has(&"pen_hit_hard") or heard.has(&"pen_hit_soft"), "pen on pen clicks %s" % [heard])
	t.check(heard.count(&"pen_hit_hard") + heard.count(&"pen_hit_soft") <= 3, "one hit is one click, not one per pen")
	t.check(slid, "the slide sound plays while the pen slides")
	await _helper()._settle(desk)
	for i in 120:
		await t.physics_frame
	t.check(not _sound().is_loop_playing(&"slide_loop"), "slide stops when the pens stop")
	m.vp.free()
	return true


func test_crowd_floor_and_chalk() -> bool:
	var m: Dictionary = _helper()._make(2, 0)
	var desk: MatchDesk = m.desk
	await t.process_frame
	_mark()
	_helper()._soft_flick(desk)
	_helper()._drop(desk.pens[1])
	await _helper()._settle(desk)
	for i in 240:
		await t.physics_frame
	var heard := _played(0)
	t.check(heard.has(&"cheer"), "another player's pen off: the class cheers %s" % [heard])
	t.check(heard.count(&"floor_fall") == 1, "the pen lands on the floor once %s" % [heard])
	t.check(heard.has(&"chalk"), "the new score goes on the board in chalk")
	desk.skip_wait()
	await t.process_frame
	await t.process_frame
	# Round 2: player 2 opens and drops their own pen.
	_mark()
	_helper()._soft_flick(desk)
	_helper()._drop(desk.current_pen())
	await _helper()._settle(desk)
	t.check(_played(0).has(&"groan"), "your own pen off: the class groans")
	m.vp.free()
	return true


func test_close_call() -> bool:
	var size := PenPhysics.DESK_SIZE
	var pen := Pen.new()
	pen.position = Vector3(size.x * 0.5 - 0.2, 0, 0)
	t.root.add_child(pen)
	t.check(MatchSounds.is_close_call(pen, Vector3(0, 0, 0), size), "a pen pushed to 2 cm from the edge is a close call")
	t.check(not MatchSounds.is_close_call(pen, pen.position, size), "a pen that did not move is not")
	pen.position = Vector3(0, 0, 0)
	t.check(not MatchSounds.is_close_call(pen, Vector3(0, 0, 2), size), "a pen in the middle is not")
	pen.free()
	return true


func test_cards_room_and_bell() -> bool:
	_mark()
	var m: Dictionary = _helper()._make(2, 0)
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	t.check(_played(0).has(&"school_bell"), "a new match starts with the bell")
	_mark()
	screen.menu_button.pressed.emit()
	t.check(_played(0).has(&"paper"), "a card opening rustles paper")
	screen._menu_back()
	m.vp.free()
	_sound().start_room()
	t.check(_sound().is_loop_playing(&"fan_loop") and _sound().is_loop_playing(&"voices_loop"), "the room plays the fan and the class outside")
	return true
