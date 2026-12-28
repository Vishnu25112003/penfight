class_name SoloProgress
extends RefCounted
## The player's Solo Championship (Plan/Screens/Solo Championship.md), saved in
## user://solo.json through SaveFile: how many rivals are beaten, points, the title and
## its defences, and the match being played with its stake.
##
## Rules: every match is against the next rival on the ladder (a challenger once you are
## champion). You stake a pen from your box and play with it. Win: the rival's pen goes
## in your box and you gain their points. Lose: the staked pen leaves your box and you lose
## half their points. The First Bench (the reserve) can be staked but never lost. Beating
## the eleventh rival makes you champion and gives the Triangle Crown; then challengers
## come, and losing a defence loses the title (beat the eleventh rival again to win it back).
##
## A pen can never be copied or lost by closing the app: the result is written first, then
## the pens change (adding a pen twice or taking an absent one does nothing), then points
## and the ladder are written and the match is cleared, all in one write. On loading, a
## written result that was not finished is finished. A match started but never kept is
## called off, with nothing lost.

enum State { BEATEN, NEXT, LOCKED }

const VERSION := 1
static var path := "user://solo.json"

static var _d := {}
static var _loaded := false


static func use_file(p: String) -> void:
	path = p
	_loaded = false


static func _fresh() -> Dictionary:
	return {beaten = 0, points = 0, champion = false, ever_champion = false, champion_on = "",
		defences = 0, challenger = "", pending = {}}


static func load_file() -> void:
	_loaded = true
	var d := SaveFile.read(path, VERSION, check_dict)
	_d = _fresh()
	if not d.is_empty():
		for k in _d.keys():
			_d[k] = d[k]
		_d.beaten = int(_d.beaten)
		_d.points = int(_d.points)
		_d.defences = int(_d.defences)
	var pending: Dictionary = _d.pending
	if not pending.is_empty():
		if pending.result != "":
			_apply()                     # the app closed while the result was being kept
		elif not MatchSave.exists(true):
			_d.pending = {}              # started, never kept: called off, nothing lost
			_save()


static func check_dict(d: Dictionary) -> bool:
	if not (SaveFile.is_int(d, "beaten", 0, RivalData.LADDER.size()) and SaveFile.is_int(d, "points", 0, 10000000)
			and SaveFile.is_int(d, "defences", 0, 10000000)):
		return false
	for k in ["champion", "ever_champion"]:
		if not d.get(k) is bool:
			return false
	if not d.get("champion_on") is String or d.champion_on.length() > 40:
		return false
	var ch: Variant = d.get("challenger")
	if not ch is String or (ch != "" and not StringName(ch) in RivalData.LADDER):
		return false
	var p: Variant = d.get("pending")
	if not p is Dictionary:
		return false
	if not p.is_empty():
		if not (p.get("rival") is String and StringName(p.rival) in RivalData.LADDER):
			return false
		if not (p.get("stake") is String and StringName(p.stake) in PenCollection.ORDER):
			return false
		if not p.get("defence") is bool or not p.get("result") in ["", "won", "lost"]:
			return false
	return true


static func _ensure() -> void:
	if not _loaded:
		load_file()


static func _save() -> bool:
	return SaveFile.write(path, _d, VERSION)


static func beaten() -> int:
	_ensure()
	return _d.beaten


static func points() -> int:
	_ensure()
	return _d.points


static func is_champion() -> bool:
	_ensure()
	return _d.champion


static func ever_champion() -> bool:
	_ensure()
	return _d.ever_champion


static func champion_on() -> String:
	_ensure()
	return _d.champion_on


static func defences() -> int:
	_ensure()
	return _d.defences


static func state(i: int) -> State:
	_ensure()
	if i < _d.beaten:
		return State.BEATEN
	if i == _d.beaten and not _d.champion:
		return State.NEXT
	return State.LOCKED


## Who the next match is against: the next rival on the ladder, or the challenger.
static func next_rival() -> StringName:
	_ensure()
	if _d.champion:
		if _d.challenger == "":
			_pick_challenger()
			_save()
		return StringName(_d.challenger)
	return RivalData.LADDER[mini(_d.beaten, RivalData.LADDER.size() - 1)]


static func _pick_challenger() -> void:
	var options := SoloRules.get_rules().challengers()
	if options.size() > 1:
		options.erase(StringName(_d.challenger))
	_d.challenger = String(options[randi() % options.size()])


## The match being played, or {}: {rival, stake, defence, result}.
static func pending() -> Dictionary:
	_ensure()
	return _d.pending


## A solo match was left half way and can be carried on.
static func has_kept_match() -> bool:
	return not pending().is_empty() and MatchSave.exists(true)


## Starts the match against next_rival(), staking a pen from the box. Null if the stake
## is not in the box.
static func start(stake: StringName) -> MatchSetup:
	_ensure()
	if not PenCollection.owns(stake):
		return null
	var rival := RivalData.load_rival(next_rival())
	_d.pending = {rival = String(rival.id), stake = String(stake), defence = bool(_d.champion), result = ""}
	_save()
	MatchSave.clear(true)
	var s := MatchSetup.default_for(2)
	s.names[0] = PlayerProfile.player_name() if PlayerProfile.has_name() else "you"
	s.pen_ids[0] = stake
	s.names[1] = rival.display_name
	s.pen_ids[1] = rival.pen_id
	s.rivals = [&"", rival.id] as Array[StringName]
	s.opener = 0
	s.solo = true
	return s


## The match is over. Returns what changed (see _apply).
static func finish(won: bool) -> Dictionary:
	_ensure()
	if _d.pending.is_empty():
		return {}
	_d.pending.result = "won" if won else "lost"
	_save()
	return _apply()


## Gives up a kept match: it counts as a loss.
static func give_up() -> Dictionary:
	var r := finish(false)
	MatchSave.clear(true)
	return r


## Finishes the written result: pens first, then points and the ladder in one write.
## Returns {won, rival, defence, points (signed), pen_won, pen_lost, stake, new_champion,
## crown_won, title_lost}.
static func _apply() -> Dictionary:
	var p: Dictionary = _d.pending
	var rules := SoloRules.get_rules()
	var rival := RivalData.load_rival(StringName(p.rival))
	var won: bool = p.result == "won"
	var defence: bool = p.defence
	var stake := StringName(p.stake)
	var r := {won = won, rival = rival.id, defence = defence, stake = stake, pen_won = &"", pen_lost = &"",
		new_champion = false, crown_won = false, title_lost = false, points = 0}
	var last := not defence and rival.id == RivalData.LADDER[RivalData.LADDER.size() - 1]
	if won:
		if PenCollection.add(rival.pen_id):
			r.pen_won = rival.pen_id
		if last and PenCollection.add(PenCollection.PRIZE):
			r.crown_won = true
		r.points = rules.points_for(rival.id, defence)
	else:
		if stake != PenCollection.RESERVE and PenCollection.remove(stake):
			r.pen_lost = stake
		r.points = -mini(rules.loss_for(rival.id, defence), _d.points)
	_d.points += r.points
	if won and not defence:
		_d.beaten = mini(_d.beaten + 1, RivalData.LADDER.size())
		if _d.beaten == RivalData.LADDER.size():
			_d.champion = true
			_d.ever_champion = true
			_d.champion_on = Time.get_date_string_from_system()
			r.new_champion = true
			_pick_challenger()
	elif won and defence:
		_d.defences += 1
		_pick_challenger()
	elif defence:
		_d.champion = false
		_d.beaten = RivalData.LADDER.size() - 1
		_d.challenger = ""
		r.title_lost = true
	_d.pending = {}
	_save()
	return r


## The lines for the result sheet: the headline, then what moved.
static func result_lines(r: Dictionary) -> Array[String]:
	if r.is_empty():
		return []
	var rival := RivalData.load_rival(r.rival)
	var lines: Array[String] = []
	var pts := "%+d points" % r.points if r.points != 0 else "no points"
	if r.won:
		if r.new_champion:
			lines.append("CLASS CHAMPION! The Triangle Crown is yours.")
		elif r.defence:
			lines.append("Title kept! %s goes back to their desk." % rival.display_name)
		else:
			lines.append("You beat %s!" % rival.display_name)
		var got := "The %s goes in your box. " % _pen_name(r.pen_won) if r.pen_won != &"" else ""
		lines.append(got + pts)
	else:
		lines.append(("%s takes the title." if r.title_lost else "%s wins this one.") % rival.display_name)
		if r.pen_lost != &"":
			lines.append("The %s leaves your box. %s" % [_pen_name(r.pen_lost), pts])
		else:
			lines.append("Your %s is safe. %s" % [_pen_name(r.stake), pts])
	return lines


static func _pen_name(id: StringName) -> String:
	var d := PenCollection.pen_data(id)
	return d.display_name if d else String(id)
