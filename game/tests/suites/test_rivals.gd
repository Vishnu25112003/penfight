extends RefCounted
## Tests for computer rivals (Plan/Solo/Rivals.md).

var t: SceneTree

const IDS := ["lunchbox_lata", "sleepy_siddhu", "monitor_meena", "doodle_divya", "backbench_babu", "captain_karthik",
	"quiz_queen_zoya", "silent_sam", "fast_faiz", "head_girl_hema", "champion_chitra"]


## A match desk with this setup (no first-time cards).
func make(setup: MatchSetup) -> Dictionary:
	MatchDeskScreen.first_time_path = "user://test_first_time.json"
	MatchDeskScreen.mark_seen(MatchDeskScreen.FIRST_CARD)
	MatchDeskScreen.mark_seen(MatchDeskScreen.CANCEL_TIP)
	MatchSave.path = "user://test_saved_match.json"
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 2340)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	t.root.add_child(vp)
	var world := Node3D.new()
	world.name = "Main"
	var room: Node3D = load("res://room/classroom.tscn").instantiate()
	room.name = "Room"
	world.add_child(room)
	var desk_body: Node3D = load("res://match/desk_body.tscn").instantiate()
	desk_body.name = "Desk"
	world.add_child(desk_body)
	vp.add_child(world)
	var screen: MatchDeskScreen = load("res://screens/match_desk.tscn").instantiate()
	screen.world = world
	screen.setup = setup
	vp.add_child(screen)
	return {vp = vp, screen = screen, desk = screen.desk}


static func place(pen: Pen, x: float, z: float, yaw: float) -> void:
	pen.set_pose(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, PenPhysics.DESK_TOP_Y + pen.data.radius + 0.02, z)))
	pen.angular_velocity = Vector3.ZERO


func settle(desk: MatchDesk) -> void:
	for i in 240 * 8:
		await t.physics_frame
		if i > 30 and desk.pens.all(func(p: Pen) -> bool: return p.is_out() or p.linear_velocity.length() < 0.05):
			return


func test_rivals_are_written() -> bool:
	t.check_eq(IDS.size(), 11, "eleven rivals")
	t.check_eq(RivalData.LADDER.map(func(x: StringName) -> String: return String(x)), IDS, "the game's ladder list matches")
	var ranks := []
	var last_error := 99.0
	for id in IDS:
		var r := load("res://data/rivals/%s.tres" % id) as RivalData
		t.check(r != null and r.id == StringName(id), "%s loads" % id)
		t.check(r.display_name != "" and r.line != "", "%s has a name and a line" % id)
		t.check(ResourceLoader.exists("res://data/pens/%s.tres" % r.pen_id), "%s has a real pen" % id)
		t.check(r.aim_error <= last_error, "%s aims at least as well as the one before" % id)
		last_error = r.aim_error
		ranks.append(r.rank)
	t.check_eq(ranks, range(1, 12), "ranks 1 to 11 in ladder order")
	return true


func test_slide_table_matches_the_physics() -> bool:
	var setup := MatchSetup.default_for(2)
	setup.pen_ids = [&"needle", &"steel_sir"] as Array[StringName]
	setup.opener = 0
	var m := make(setup)
	await t.process_frame
	var desk: MatchDesk = m.desk
	for k in 2:
		var pen: Pen = desk.pens[k]
		for pull in [1.5, 2.25]:
			place(desk.pens[0], 0, 3.8 if k == 0 else -3.0, 0)
			place(desk.pens[1], 0, 3.8 if k == 1 else -3.0, 0)
			await t.physics_frame
			var start := pen.global_position
			FlickAim.apply_flick(pen, pen.balance_point(), Vector3(0, 0, -1), pull)
			await settle(desk)
			var got := start.distance_to(pen.global_position)
			var want := RivalModel.slide(pen.data.id, pull)
			t.check(absf(got - want) <= 0.15 * want + 0.05, "%s at pull %.2f slides %.2f, table says %.2f (re-measure the table if the physics changed)" % [pen.data.id, pull, got, want])
	m.vp.free()
	return true


## Random two-pen set-ups: the model's guess (is the hit pen knocked off?) against the
## real physics.
func test_model_guesses_knock_offs() -> bool:
	var setup := MatchSetup.default_for(2)
	setup.opener = 0
	var m := make(setup)
	await t.process_frame
	var desk: MatchDesk = m.desk
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var agree := 0
	var tried := 0
	var knocked := 0
	for n in 24:
		var tz := rng.randf_range(-3.2, -1.6)
		var gap := rng.randf_range(0.8, 2.4)
		place(desk.pens[1], rng.randf_range(-0.8, 0.8), tz, rng.randf_range(-0.4, 0.4))
		place(desk.pens[0], rng.randf_range(-0.3, 0.3), tz + gap, rng.randf_range(-0.4, 0.4))
		await t.physics_frame
		var states := [RivalModel.pen_state(desk.pens[0]), RivalModel.pen_state(desk.pens[1])]
		var aim: Vector2 = states[1].pos - states[0].pos
		var dir := aim.normalized()
		var pull := rng.randf_range(2.0, 2.9)
		var guess := RivalModel.predict(states, 0, dir, pull)
		if guess.hit < 0:
			continue
		var says_off: bool = RivalModel.margin(guess.target_end, PenPhysics.DESK_SIZE) < 0.0
		FlickAim.apply_flick(desk.pens[0], desk.pens[0].balance_point(), Vector3(dir.x, 0, dir.y), pull)
		await settle(desk)
		var went_off: bool = desk.pens[1].is_out()
		tried += 1
		knocked += 1 if went_off else 0
		agree += 1 if says_off == went_off else 0
	t.check(tried >= 18, "enough hits tried (%d)" % tried)
	t.check(knocked >= 3 and knocked <= tried - 3, "a mix of knock-offs and not (%d of %d)" % [knocked, tried])
	t.check(agree >= tried * 0.7, "the model guesses right %d of %d times" % [agree, tried])
	m.vp.free()
	return true


func test_brain_picks_the_easy_knock_off() -> bool:
	var r := load("res://data/rivals/champion_chitra.tres") as RivalData
	# Rival in the middle; one pen near the far edge straight ahead, one safe further in.
	var pens := [
		{id = &"first_bench", pos = Vector2(0, 0.5), axis = Vector2.RIGHT, half = 0.75, mass = 1.0},
		{id = &"first_bench", pos = Vector2(0, -3.0), axis = Vector2.RIGHT, half = 0.75, mass = 1.0},
		{id = &"first_bench", pos = Vector2(-1.2, 2.0), axis = Vector2.UP, half = 0.75, mass = 1.0},
	]
	var wins := 0
	var two := pens.slice(0, 2)
	for seed_value in range(1, 11):
		var b := RivalBrain.new(r, two, 0, PenPhysics.DESK_SIZE, seed_value)
		var shot := b.chosen()
		var guess := RivalModel.predict(two, 0, shot.dir, shot.pull)
		if shot.target == 1 and guess.hit == 1:
			wins += 1
	t.check(wins >= 8, "a good rival goes for the pen near the edge (%d of 10)" % wins)
	# An edge hunter picks whichever pen is nearest an edge.
	var hunter := load("res://data/rivals/head_girl_hema.tres") as RivalData
	pens[2].pos = Vector2(-2.0, 3.5)
	var b2 := RivalBrain.new(hunter, pens, 0, PenPhysics.DESK_SIZE, 5)
	t.check_eq(b2.chosen().target, 2, "the edge hunter goes for the pen nearest an edge")
	return true


func test_thinking_never_freezes() -> bool:
	var r := load("res://data/rivals/champion_chitra.tres") as RivalData
	var pens := []
	for i in 6:
		pens.append({id = &"needle", pos = Vector2(cos(i) * 2.5, sin(i) * 2.5), axis = Vector2.RIGHT.rotated(i), half = 0.75, mass = 0.7})
	var b := RivalBrain.new(r, pens, 0, PenPhysics.DESK_SIZE_WIDE, 7)
	var worst := 0
	while not b.done():
		var t0 := Time.get_ticks_usec()
		b.think(MatchDesk.RIVAL_THINK_USEC)
		worst = maxi(worst, Time.get_ticks_usec() - t0)
	t.check(worst < 6000, "one frame of thinking takes %.1f ms (under 6 ms, so frames keep coming)" % (worst / 1000.0))
	return true


func test_rival_takes_its_turn() -> bool:
	var setup := MatchSetup.default_for(2)
	setup.opener = 1
	setup.rivals = [&"", &"lunchbox_lata"] as Array[StringName]
	setup.pen_ids[1] = &"first_bench"
	var m := make(setup)
	await t.process_frame
	var desk: MatchDesk = m.desk
	t.check_eq(desk.rules.current_player, 1, "the rival opens")
	t.check(not desk.can_aim(), "a person cannot aim on the rival's turn")
	t.check(m.screen.chit.text.contains("is thinking"), "the chit says the rival is thinking: %s" % m.screen.chit.text)
	var t0 := desk.clock
	var flicked_at := -1.0
	for i in 240 * 4:
		await t.process_frame
		if desk.rules.state != MatchRules.State.AIM:
			flicked_at = desk.clock - t0
			break
	t.check(flicked_at >= 0.9 and flicked_at < 2.0, "the rival thinks about a second, then flicks (%.2f s)" % flicked_at)
	t.check_eq(desk.rules.flicks[1], 1, "the flick counts as the rival's")
	await settle(desk)
	for i in 30:
		await t.process_frame
	if desk.rules.state == MatchRules.State.AIM and desk.rules.current_player == 0:
		t.check(desk.can_aim(), "then the person can aim")
	m.vp.free()
	return true


func test_rivals_survive_saving() -> bool:
	var setup := MatchSetup.default_for(2)
	setup.rivals = [&"", &"silent_sam"] as Array[StringName]
	var d: Dictionary = JSON.parse_string(JSON.stringify(setup.to_dict()))
	var back := MatchSetup.from_dict(d)
	t.check(back != null and back.is_rival(1) and not back.is_rival(0), "rival seats come back from a save")
	t.check_eq(back.rival_data(1).display_name, "Silent Sam", "the same rival")
	d.rivals = ["", "../../main"]
	t.check(MatchSetup.from_dict(d) == null, "a strange rival id is refused")
	d.rivals = ["", "nobody_at_all"]
	t.check(MatchSetup.from_dict(d) == null, "an unknown rival is refused")
	d.erase("rivals")
	t.check(MatchSetup.from_dict(d) != null, "older saves without rivals still load")
	return true
