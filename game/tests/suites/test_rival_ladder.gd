extends RefCounted
## Rival against rival, to measure how hard each one is (Plan/Solo/Rivals.md). Slow
## (about 2 s a match), so it only runs when asked:
##   PF_LADDER=40 godot --headless --fixed-fps 240 --script res://tests/test_runner.gd -- test_rival_ladder
## Every rival plays the REFERENCE player (a middling player with the First Bench, the
## pen a new player starts with) PF_LADDER times and prints how often the rival wins.
## PF_LADDER_PAIRS=1 plays neighbours on the ladder against each other instead.
## PF_LADDER_ONLY=<id> measures just that rival.

var t: SceneTree


## A middling player with the starting pen: the yardstick for every rival.
static func yardstick() -> RivalData:
	var r := RivalData.new()
	r.id = &"reference"
	r.display_name = "Reference"
	r.pen_id = &"first_bench"
	r.aim_error = 7.0
	r.pull_error = 0.12
	r.risk = 0.6
	r.considered = 28
	return r


## Plays one match; b may be null for the reference player. Returns the winner's seat.
func _play(a: RivalData, b: RivalData, seed_value: int) -> int:
	var rv: RefCounted = load("res://tests/suites/test_rivals.gd").new()
	rv.set("t", t)
	if b == null:
		b = yardstick()
	var setup := MatchSetup.default_for(2)
	setup.rivals = [a.id, &"lunchbox_lata"] as Array[StringName]
	setup.pen_ids = [a.pen_id, b.pen_id] as Array[StringName]
	setup.opener = seed_value % 2
	seed(seed_value)
	var m: Dictionary = rv.make(setup)
	var desk: MatchDesk = m.desk
	desk.rivals[0] = a
	desk.rivals[1] = b
	await t.process_frame
	var winner := -1
	for i in 240 * 60 * 6:
		await t.process_frame
		if desk.rules.state == MatchRules.State.MATCH_WON:
			winner = desk.rules.match_winner()
			break
	m.vp.free()
	return winner


func test_ladder() -> bool:
	var n := int(OS.get_environment("PF_LADDER"))
	if n <= 0:
		return true
	var ids: Array = load("res://tests/suites/test_rivals.gd").IDS
	var rivals: Array[RivalData] = []
	for id in ids:
		rivals.append(load("res://data/rivals/%s.tres" % id))
	var report := []
	if OS.get_environment("PF_LADDER_PAIRS") != "":
		for i in rivals.size() - 1:
			var wins := [0, 0]
			for k in n:
				var w := await _play(rivals[i], rivals[i + 1], 1000 + k)
				if w >= 0:
					wins[w] += 1
			report.append("LADDER %s %d - %d %s" % [ids[i], wins[0], wins[1], ids[i + 1]])
	else:
		var only := OS.get_environment("PF_LADDER_ONLY")
		for r in rivals:
			if only != "" and String(r.id) != only:
				continue
			var won := 0
			for k in n:
				won += 1 if await _play(r, null, 2000 + k) == 0 else 0
			report.append("LADDER %2d %-16s wins %d of %d against the reference player" % [r.rank, r.id, won, n])
	for line in report:
		print(line)
	return true


## Quick, fixed seeds: the last rival on the ladder clearly beats the first.
func test_champion_beats_the_first_rival() -> bool:
	var first := load("res://data/rivals/lunchbox_lata.tres") as RivalData
	var champ := load("res://data/rivals/champion_chitra.tres") as RivalData
	var champ_wins := 0
	for k in 12:
		if await _play(champ, first, 3000 + k) == 0:
			champ_wins += 1
	# Measured 25 of 30 over a longer run.
	t.check(champ_wins >= 8, "the champion beats the first rival %d of 12 times" % champ_wins)
	return true
