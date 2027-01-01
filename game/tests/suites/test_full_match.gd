extends RefCounted
## Whole local matches played to the end (Plan/Release/Test Plan.md: "Full local match with
## 2, 3 and 6 players", "Reduce motion on, sound off", "No open bug stops a match from
## finishing"). Each match runs on the real match desk screen with real physics: every turn
## the current pen is flicked at another pen still in play, firmly, with a little aiming
## error, as a player would. Seeded, so a failure can be played again.

var t: SceneTree

const PORTRAIT := Vector2i(1080, 2340)
## Most flicks one match may take before it counts as stuck (6 players took 120 to 477, 1 Jan 2027).
const MAX_FLICKS := 1000


func _make(count: int) -> Dictionary:
	return make_desk(t, MatchSetup.default_for(count))


## A match desk screen in its own world, for these people. Also used by test_local_players.gd.
func make_desk(tree: SceneTree, setup: MatchSetup) -> Dictionary:
	MatchDeskScreen.first_time_path = "user://test_first_time.json"
	MatchSave.path = "user://test_saved_match.json"
	MatchDeskScreen.mark_seen(MatchDeskScreen.FIRST_CARD)
	MatchDeskScreen.mark_seen(MatchDeskScreen.CANCEL_TIP)
	var vp := SubViewport.new()
	vp.size = Vector2i(ScreenFit.canvas_for(PORTRAIT))
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(vp)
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
	return {vp = vp, screen = screen}


## A flick at the nearest other pen still in play.
func _flick(desk: MatchDesk) -> void:
	var pen := desk.current_pen()
	var from := pen.balance_point()
	var best := Vector3.ZERO
	var best_d := INF
	for i in desk.pens.size():
		var other: Pen = desk.pens[i]
		if other != pen and desk.rules.in_play[i] and not other.is_out():
			var d := from.distance_to(other.balance_point())
			if d < best_d:
				best_d = d
				best = other.balance_point()
	var dir := best - from
	dir.y = 0.0
	if dir.length() < 0.01:
		dir = Vector3(0, 0, -1)
	dir = dir.normalized().rotated(Vector3.UP, randf_range(-0.12, 0.12))
	desk.aim.flicked.emit(pen, from, dir, randf_range(0.55, 1.0) * PenPhysics.MAX_PULL)


## Plays one match to its result sheet. Returns {flicks, rounds, winner} or {} if stuck.
func _play(count: int, seed_value: int) -> Dictionary:
	seed(seed_value)
	var m := _make(count)
	var screen: MatchDeskScreen = m.screen
	await t.process_frame
	var desk := screen.desk
	var flicks := 0
	var waited := 0
	while screen.result == null and flicks < MAX_FLICKS:
		await t.physics_frame
		waited += 1
		if waited > 240 * 30:
			break                                  # 30 s of game time with nothing to do
		if desk.can_aim():
			waited = 0
			flicks += 1
			_flick(desk)
	var out := {}
	if screen.result != null:
		var rounds := 0
		for w in desk.rules.round_wins:
			rounds += w
		out = {flicks = flicks, rounds = rounds, winner = desk.rules.match_winner(), wins = desk.rules.round_wins.duplicate()}
	else:
		push_warning("stuck: %d players, seed %d, flicks %d, state %s" % [count, seed_value, flicks, desk.rules.state])
	m.vp.free()
	return out


func _check_match(r: Dictionary, count: int, label: String) -> void:
	t.check(not r.is_empty(), "%s: the match reaches its result sheet" % label)
	if r.is_empty():
		return
	print("  %s: %d flicks, %d rounds, round wins %s, winner player %d" % [label, r.flicks, r.rounds, r.wins, r.winner + 1])
	t.check(r.winner >= 0 and r.winner < count, "%s: one player wins" % label)
	t.check(r.wins[r.winner] == r.wins.max(), "%s: the winner has the most rounds" % label)


func test_two_players() -> bool:
	_check_match(await _play(2, 11), 2, "2 players")
	return true


func test_three_players() -> bool:
	_check_match(await _play(3, 12), 3, "3 players")
	return true


func test_six_players() -> bool:
	_check_match(await _play(6, 13), 6, "6 players (wide desk)")
	return true


func test_reduce_motion_and_no_sound() -> bool:
	var motion := Settings.is_on(&"reduce_motion")
	var sound := Settings.is_on(&"sound")
	Settings.set_on(&"reduce_motion", true)
	Settings.set_on(&"sound", false)
	_check_match(await _play(2, 14), 2, "reduce motion on, sound off")
	Settings.set_on(&"reduce_motion", motion)
	Settings.set_on(&"sound", sound)
	return true
