class_name PlayerProfile
extends RefCounted
## The player's own name for solo play (Plan/Screens/Solo Entry.md), saved through SaveFile
## in user://profile.json. It stays on this phone until online play exists.

const VERSION := 1
const NAME_MIN := 2
const NAME_MAX := 16

static var path := "user://profile.json"
static var _name := ""
static var _loaded := false


static func use_file(p: String) -> void:
	path = p
	_loaded = false


static func load_file() -> void:
	_loaded = true
	_name = ""
	var d := SaveFile.read(path, VERSION, func(x: Dictionary) -> bool: return x.get("name") is String)
	if not d.is_empty() and NameCheck.problem(d.name) == "":
		_name = NameCheck.clean(d.name)


static func player_name() -> String:
	if not _loaded:
		load_file()
	return _name


static func has_name() -> bool:
	return player_name() != ""


## Saves a name. Returns "" when it was taken, or what is wrong with it.
static func set_player_name(text: String) -> String:
	var problem := NameCheck.problem(text)
	if problem != "":
		return problem
	_loaded = true
	_name = NameCheck.clean(text)
	SaveFile.write(path, {name = _name}, VERSION)
	return ""
