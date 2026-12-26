class_name MatchSave
extends RefCounted
## Keeps one unfinished local match on the phone (Pause Menu: "the match is kept").
## MatchDesk.build_save() makes the data; this only writes, reads and removes the file.
## The Save page will fold this into the game's main save.

static var path := "user://saved_match.json"


static func exists() -> bool:
	return not load_data().is_empty()


static func store(data: Dictionary) -> bool:
	if data.is_empty():
		return false
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	# Write then rename, so a crash mid-write never leaves half a file.
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK


## The saved match, or {} if there is none or it cannot be read.
static func load_data() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()     # parse() reports a broken file quietly, parse_string() prints an error
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		return {}
	var parsed: Variant = json.data
	if not parsed is Dictionary or int(parsed.get("version", 0)) != MatchDesk.SAVE_VERSION:
		return {}
	if MatchSetup.from_dict(parsed.get("setup", {})) == null or MatchRules.from_dict(parsed.get("rules", {})) == null:
		return {}
	return parsed


static func clear() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
