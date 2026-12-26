class_name MatchSetup
extends RefCounted
## Who plays a match: names, colours and pens in seat order, and who opens round 1.
## Local Players and Pen Picker fill this in; until they exist the match desk uses
## default_for(). App.next_match carries it to the match desk screen.

var names: PackedStringArray = []
var colors: Array[Color] = []
var pen_ids: Array[StringName] = []
## Who flicks first in round 1, or -1 to pick at random when the match starts.
var opener := -1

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


func pen_data(player: int) -> PenData:
	return load("res://data/pens/%s.tres" % pen_ids[player]) as PenData
