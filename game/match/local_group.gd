class_name LocalGroup
extends RefCounted
## The people round one phone (Plan/Screens/Local Players.md): 2 to 6, each a name, a face
## and their last pen (Plan/Screens/Pen Picker.md), kept in user://local_group.json so the last group is there next time. A name of ""
## means "player N", so the numbers stay right when somebody leaves the table.

const VERSION := 1

static var path := "user://local_group.json"
static var _players: Array[Dictionary] = []      # {name: String, face, pen: StringName}
static var _loaded := false


static func use_file(p: String) -> void:
	path = p
	_loaded = false


static func load_file() -> void:
	_loaded = true
	_players = []
	var d := SaveFile.read(path, VERSION, _check)
	for e: Dictionary in d.get("players", []):
		_players.append({name = String(e.name), face = StringName(e.face), pen = StringName(e.get("pen", ""))})
	while _players.size() < GameRules.MIN_PLAYERS:
		_players.append(_nobody())


static func _check(d: Dictionary) -> bool:
	var list: Variant = d.get("players")
	if not list is Array or not GameRules.is_valid_player_count(list.size()):
		return false
	for e: Variant in list:
		if not e is Dictionary or not e.get("name") is String or not e.get("face") is String:
			return false
		if not e.get("pen", "") is String or e.get("pen", "").length() > 40:
			return false
		if NameCheck.shorten(e.name) != e.name or e.face.length() > 40:
			return false
	return true


static func _nobody() -> Dictionary:
	return {name = "", face = &"", pen = &""}


static func _all() -> Array[Dictionary]:
	if not _loaded:
		load_file()
	return _players


static func _store() -> void:
	SaveFile.write(path, {players = _players.map(func(e: Dictionary) -> Dictionary:
		return {name = e.name, face = String(e.face), pen = String(e.pen)})}, VERSION)


static func count() -> int:
	return _all().size()


static func display_name(seat: int) -> String:
	var n: String = _all()[seat].name
	return n if n != "" else PlayerCard.default_name(seat)


static func face(seat: int) -> StringName:
	return _all()[seat].face


## Adds a player, or changes the one in that seat.
static func put(seat: int, player_name: String, face_id: StringName) -> void:
	var kept := "" if player_name == PlayerCard.default_name(seat) else player_name
	if seat < count():
		_players[seat] = {name = kept, face = face_id, pen = _players[seat].pen}
	elif count() < GameRules.MAX_PLAYERS:
		_players.append({name = kept, face = face_id, pen = &""})
	_store()


static func remove(seat: int) -> void:
	if count() > GameRules.MIN_PLAYERS and seat >= 0 and seat < count():
		_players.remove_at(seat)
		_store()


## "new players": back to two people nobody has named.
static func reset() -> void:
	_loaded = true
	_players = [_nobody(), _nobody()]
	_store()


## Each player's pen. Whoever has not picked one yet gets one nobody else has: player 1
## the pen chosen in the Pen Box, the others the next free one.
static func pens() -> Array[StringName]:
	var offered := PenCollection.local_pens()
	var out: Array[StringName] = []
	for e in _all():
		out.append(e.pen if e.pen in offered else &"")
	if out[0] == &"":
		out[0] = PenCollection.chosen()
	for p in out.size():
		if out[p] == &"":
			var free := MatchSetup.DEFAULT_PENS.filter(func(id: StringName) -> bool: return not id in out)
			out[p] = free[0] if not free.is_empty() else MatchSetup.DEFAULT_PENS[p]
	return out


## Gives a player a pen. The others keep the pens they were showing.
static func set_pen(seat: int, pen_id: StringName) -> void:
	var now := pens()
	now[seat] = pen_id
	for p in now.size():
		_players[p].pen = now[p]
	_store()


## The match these people play.
static func to_setup() -> MatchSetup:
	var s := MatchSetup.default_for(count())
	for p in count():
		s.names[p] = display_name(p)
		s.faces.append(face(p))
	s.pen_ids = pens()
	return s
