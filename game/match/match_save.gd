class_name MatchSave
extends RefCounted
## Keeps one unfinished local match on the phone (Pause Menu: "the match is kept"), through
## SaveFile: JSON with a version, written then renamed, with a backup; every value is
## checked on loading (MatchDesk.check_save). MatchDesk.build_save() makes the data.
## Kept apart from the settings file, so clearing a finished match never touches them.

static var path := "user://saved_match.json"
## A solo match is kept in its own file, so it never takes a local match's place
## (Solo Championship).
static var solo_path := "user://saved_solo_match.json"


static func _file(solo: bool) -> String:
	return solo_path if solo else path


static func exists(solo := false) -> bool:
	return not load_data(solo).is_empty()


static func store(data: Dictionary, solo := false) -> bool:
	if data.is_empty():
		return false
	return SaveFile.write(_file(solo), data, MatchDesk.SAVE_VERSION)


## The saved match (or its backup), or {} if neither can be read.
static func load_data(solo := false) -> Dictionary:
	return SaveFile.read(_file(solo), MatchDesk.SAVE_VERSION, MatchDesk.check_save)


static func clear(solo := false) -> void:
	SaveFile.remove(_file(solo))
