class_name PenCollection
extends RefCounted
## The player's pens (Plan/Screens/Pen Box.md): which pens are in their box and which one
## they play with. Saved through SaveFile in user://pens.json. The First Bench is the
## starting pen: always in the box and never at stake.

const VERSION := 1
const RESERVE := &"first_bench"
const PRIZE := &"triangle_crown"
## The box's slots, top to bottom.
const ORDER: Array[StringName] = [&"first_bench", &"needle", &"rubber_dada", &"top_heavy", &"gel_gundu",
	&"steel_sir", &"triangle_crown"]

static var path := "user://pens.json"
static var _owned: Array[StringName] = []
static var _chosen: StringName = RESERVE
static var _loaded := false


## Tests use their own file.
static func use_file(p: String) -> void:
	path = p
	_loaded = false


static func load_file() -> void:
	_loaded = true
	_owned = [RESERVE]
	_chosen = RESERVE
	var d := SaveFile.read(path, VERSION, check_dict)
	if d.is_empty():
		return
	for id: String in d.owned:
		var sid := StringName(id)
		if sid in ORDER and not sid in _owned:
			_owned.append(sid)
	var c := StringName(d.chosen)
	if c in _owned:
		_chosen = c


static func save_file() -> bool:
	return SaveFile.write(path, {owned = _owned.map(func(x: StringName) -> String: return String(x)), chosen = String(_chosen)}, VERSION)


static func check_dict(d: Dictionary) -> bool:
	var owned: Variant = d.get("owned")
	if not owned is Array or owned.size() > 64 or not d.get("chosen") is String:
		return false
	for v: Variant in owned:
		if not v is String or (v as String).length() > 40:
			return false
	return true


static func _ensure() -> void:
	if not _loaded:
		load_file()


static func owned() -> Array[StringName]:
	_ensure()
	return _owned.duplicate()


static func owns(pen_id: StringName) -> bool:
	_ensure()
	return pen_id in _owned


## The pen the player plays with next.
static func chosen() -> StringName:
	_ensure()
	return _chosen


## Makes an owned pen the one to play with. Returns false for a pen not in the box.
static func choose(pen_id: StringName) -> bool:
	_ensure()
	if not pen_id in _owned:
		return false
	_chosen = pen_id
	save_file()
	return true


## A pen won (Solo Championship).
## Returns true when the pen was not in the box before.
static func add(pen_id: StringName) -> bool:
	_ensure()
	if pen_id in ORDER and not pen_id in _owned:
		_owned.append(pen_id)
		save_file()
		return true
	return false


## A pen lost on a stake. The reserve can never be lost; losing the chosen pen falls back
## to the reserve.
static func remove(pen_id: StringName) -> bool:
	_ensure()
	if pen_id == RESERVE or not pen_id in _owned:
		return false
	_owned.erase(pen_id)
	if _chosen == pen_id:
		_chosen = RESERVE
	save_file()
	return true


## Every pen there is, from the files in data/pens, the box's pens first: a new file shows
## up with no code change. (ResourceLoader lists them in the exported game too.)
static func all_pens() -> Array[StringName]:
	var out: Array[StringName] = []
	var found := {}
	for f in ResourceLoader.list_directory("res://data/pens/"):
		if f.ends_with(".tres"):
			found[StringName(f.get_basename())] = true
	for id in ORDER:
		if found.erase(id):
			out.append(id)
	var rest := found.keys()
	rest.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	for id: StringName in rest:
		out.append(id)
	return out


## The pens on offer in a local match: everybody may use every pen, except that the prize
## pen has to be won first.
static func local_pens() -> Array[StringName]:
	return all_pens().filter(func(id: StringName) -> bool: return id != PRIZE or owns(PRIZE))


static func pen_data(pen_id: StringName) -> PenData:
	return load("res://data/pens/%s.tres" % pen_id) as PenData


## What to do to get a pen that is not in the box yet.
static func how_to_win(pen_id: StringName) -> String:
	if pen_id == PRIZE:
		return "Win the championship to earn it."
	for rid in RivalData.LADDER:
		var r := RivalData.load_rival(rid)
		if r and r.pen_id == pen_id:
			return "Beat %s to win it." % r.display_name
	return "Not in play yet."


## The line under a pen's name on its card.
static func status_line(pen_id: StringName) -> String:
	_ensure()
	if not pen_id in _owned:
		return how_to_win(pen_id)
	var lines: Array[String] = []
	if pen_id == RESERVE:
		lines.append("The reserve. It can never be lost.")
	else:
		lines.append("In your box. You can stake it.")
	if pen_id == _chosen:
		lines.append("Playing this next match.")
	return "\n".join(lines)
