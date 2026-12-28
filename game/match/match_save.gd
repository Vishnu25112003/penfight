class_name MatchSave
extends RefCounted
## Keeps one unfinished local match on the phone (Pause Menu: "the match is kept"), through
## SaveFile: JSON with a version, written then renamed, with a backup; every value is
## checked on loading (MatchDesk.check_save). MatchDesk.build_save() makes the data.
## Kept apart from the settings file, so clearing a finished match never touches them.

static var path := "user://saved_match.json"


static func exists() -> bool:
	return not load_data().is_empty()


static func store(data: Dictionary) -> bool:
	if data.is_empty():
		return false
	return SaveFile.write(path, data, MatchDesk.SAVE_VERSION)


## The saved match (or its backup), or {} if neither can be read.
static func load_data() -> Dictionary:
	return SaveFile.read(path, MatchDesk.SAVE_VERSION, MatchDesk.check_save)


static func clear() -> void:
	SaveFile.remove(path)
