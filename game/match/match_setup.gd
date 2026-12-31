class_name MatchSetup
extends RefCounted
## Who plays a match: names, colours and pens in seat order, and who opens round 1.
## Local Players and Pen Picker fill this in; until they exist the match desk uses
## default_for(). App.next_match carries it to the match desk screen.

var names: PackedStringArray = []
var colors: Array[Color] = []
var pen_ids: Array[StringName] = []
## Each seat's face (Faces.texture), &"" for the silhouette. Empty means nobody has one.
var faces: Array[StringName] = []
## Who flicks first in round 1, or -1 to pick at random when the match starts.
var opener := -1
## Online matches do not freeze when paused and cannot replay a round (Pause Menu).
var online := false
## A computer rival's id (data/rivals/<id>.tres) for each seat, or &"" for a person.
## Empty means everyone is a person.
var rivals: Array[StringName] = []
## A Solo Championship match (player 1 against a rival, a pen at stake): kept in its own
## save, and its result goes to SoloProgress.
var solo := false

## Pens handed out in seat order when nobody has picked yet (all different shapes).
const DEFAULT_PENS: Array[StringName] = [&"first_bench", &"needle", &"rubber_dada", &"top_heavy", &"gel_gundu", &"steel_sir"]


static func default_for(count: int) -> MatchSetup:
	var s := MatchSetup.new()
	for p in count:
		s.names.append("player %d" % (p + 1))
		s.colors.append(Palette.PLAYER_COLORS[p % Palette.PLAYER_COLORS.size()])
		s.pen_ids.append(DEFAULT_PENS[p % DEFAULT_PENS.size()])
	return s


func player_count() -> int:
	return names.size()


func is_valid() -> bool:
	var n := names.size()
	return GameRules.is_valid_player_count(n) and colors.size() == n and pen_ids.size() == n


## A seat's picture: a rival's own face, or the one the player picked. Null for the silhouette.
func face(player: int, mood := Faces.NORMAL) -> Texture2D:
	if is_rival(player):
		return Faces.texture(rivals[player], mood)
	return Faces.texture(faces[player], mood) if player >= 0 and player < faces.size() else null


## The face for the end of a match: the winner happy, the others upset.
func end_face(player: int, winner: int) -> Texture2D:
	if winner < 0:
		return face(player)
	return face(player, Faces.HAPPY if player == winner else Faces.UPSET)


## The same people with the same pens, for another match.
func same_players() -> MatchSetup:
	var next := MatchSetup.new()
	next.names = names.duplicate()
	next.colors = colors.duplicate()
	next.pen_ids = pen_ids.duplicate()
	next.faces = faces.duplicate()
	return next


func is_rival(player: int) -> bool:
	return player >= 0 and player < rivals.size() and rivals[player] != &""


func rival_data(player: int) -> RivalData:
	return load("res://data/rivals/%s.tres" % rivals[player]) as RivalData if is_rival(player) else null


func pen_data(player: int) -> PenData:
	return load("res://data/pens/%s.tres" % pen_ids[player]) as PenData



func to_dict() -> Dictionary:
	return {
		names = Array(names),
		colors = colors.map(func(c: Color) -> String: return c.to_html(false)),
		pen_ids = pen_ids.map(func(id: StringName) -> String: return String(id)),
		faces = faces.map(func(id: StringName) -> String: return String(id)),
		opener = opener,
		online = online,
		rivals = rivals.map(func(id: StringName) -> String: return String(id)),
		solo = solo,
	}


## Rebuilds a setup from to_dict(), also after a trip through JSON. Null if not usable.
static func from_dict(d: Dictionary) -> MatchSetup:
	if not check_dict(d):
		return null
	var s := MatchSetup.new()
	for n in d.get("names", []):
		s.names.append(String(n))
	for c in d.get("colors", []):
		s.colors.append(Color.html(String(c)))
	for id in d.get("pen_ids", []):
		s.pen_ids.append(StringName(id))
	for id in d.get("faces", []):
		s.faces.append(StringName(id))
	for id in d.get("rivals", []):
		s.rivals.append(StringName(id))
	s.opener = int(d.get("opener", -1))
	s.online = bool(d.get("online", false))
	s.solo = bool(d.get("solo", false))
	if not s.is_valid():
		return null
	for id in s.pen_ids:
		if not ResourceLoader.exists("res://data/pens/%s.tres" % id):
			return null
	for id in s.rivals:
		if id != &"" and not ResourceLoader.exists("res://data/rivals/%s.tres" % id):
			return null
	return s


## True when d looks like to_dict(): names (short text), html colours, known pen ids.
static func check_dict(d: Dictionary) -> bool:
	for key in ["names", "colors", "pen_ids"]:
		if not d.get(key) is Array:
			return false
	var n: int = d.names.size()
	if not GameRules.is_valid_player_count(n) or d.colors.size() != n or d.pen_ids.size() != n:
		return false
	for v: Variant in d.names:
		if not v is String or v.length() > 40:
			return false
	for v: Variant in d.colors:
		if not v is String or not Color.html_is_valid(v):
			return false
	var ok_id := RegEx.create_from_string("^[a-z0-9_]{1,40}$")
	for v: Variant in d.pen_ids:
		if not v is String or ok_id.search(v) == null:
			return false
	if not SaveFile.is_int(d, "opener", -1, n - 1):
		return false
	for key in ["rivals", "faces"]:                # matches kept before faces existed have none
		var ids: Variant = d.get(key, [])
		if not ids is Array or not (ids.is_empty() or ids.size() == n):
			return false
		for v: Variant in ids:
			if not v is String or (v != "" and ok_id.search(v) == null):
				return false
	return d.get("online", false) is bool and d.get("solo", false) is bool
