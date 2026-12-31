class_name LocalGroup
extends RefCounted
## The people round one phone (Plan/Screens/Local Players.md): 2 to 6, each a name and a
## face, kept in user://local_group.json so the last group is there next time. A name of ""
## means "player N", so the numbers stay right when somebody leaves the table.

const VERSION := 1

static var path := "user://local_group.json"
static var _players: Array[Dictionary] = []      # {name: String, face: StringName}
static var _loaded := false


static func use_file(p: String) -> void:
	path = p
	_loaded = false


static func load_file() -> void:
	_loaded = true
	_players = []
	var d := SaveFile.read(path, VERSION, _check)
	for e: Dictionary in d.get("players", []):
		_players.append({name = String(e.name), face = StringName(e.face)})
	while _players.size() < GameRules.MIN_PLAYERS:
		_players.append(_nobody())


static func _check(d: Dictionary) -> bool:
	var list: Variant = d.get("players")
	if not list is Array or not GameRules.is_valid_player_count(list.size()):
		return false
	for e: Variant in list:
		if not e is Dictionary or not e.get("name") is String or not e.get("face") is String:
			return false
		if NameCheck.shorten(e.name) != e.name or e.face.length() > 40:
			return false
	return true


static func _nobody() -> Dictionary:
	return {name = "", face = &""}


static func _all() -> Array[Dictionary]:
	if not _loaded:
		load_file()
	return _players


static func _store() -> void:
	SaveFile.write(path, {players = _players.map(func(e: Dictionary) -> Dictionary:
		return {name = e.name, face = String(e.face)})}, VERSION)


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
		_players[seat] = {name = kept, face = face_id}
	elif count() < GameRules.MAX_PLAYERS:
		_players.append({name = kept, face = face_id})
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


## The match these people play. Until Pen Picker exists the pens are handed out: player 1
## has the pen chosen in the Pen Box, and nobody else gets the same one.
static func to_setup() -> MatchSetup:
	var s := MatchSetup.default_for(count())
	for p in count():
		s.names[p] = display_name(p)
		s.faces.append(face(p))
	var mine := PenCollection.chosen()
	var other := s.pen_ids.find(mine)
	if other > 0:
		s.pen_ids[other] = s.pen_ids[0]
	s.pen_ids[0] = mine
	return s
