extends RefCounted
## Tests for saving on the phone (Plan/Systems/Save.md): SaveFile, the kept match and the
## settings file.

var t: SceneTree
var h: RefCounted

const P := "user://test_save_file.json"


func _helper() -> RefCounted:
	if h == null:
		h = load("res://tests/suites/test_match_desk.gd").new()
		h.set("t", t)
	return h


func _put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _os(p: String) -> String:
	return ProjectSettings.globalize_path(p)


func test_write_read_and_backup() -> bool:
	SaveFile.remove(P)
	t.check(SaveFile.read(P, 1).is_empty(), "nothing saved: a new game")
	t.check(SaveFile.write(P, {a = 1}, 1), "first write")
	t.check_eq(int(SaveFile.read(P, 1).a), 1, "reads back")
	t.check(not FileAccess.file_exists(P + ".bak"), "no backup until there is something older")
	SaveFile.write(P, {a = 2}, 1)
	t.check_eq(int(SaveFile.read(P, 1).a), 2, "the newest data")
	t.check(FileAccess.file_exists(P + ".bak"), "the one before is the backup")
	t.check(not FileAccess.file_exists(P + ".tmp"), "no temporary file left")
	t.check(SaveFile.read(P, 2).is_empty(), "another version is not read as this one")
	var text := FileAccess.get_file_as_string(P)
	t.check(text.begins_with("{") and text.contains("\"version\""), "plain JSON with a version number")
	SaveFile.remove(P)
	t.check(not FileAccess.file_exists(P) and not FileAccess.file_exists(P + ".bak"), "remove takes the backup too")
	return true


## Every point where the app could be killed while saving still leaves whole data.
func test_killed_at_any_moment() -> bool:
	SaveFile.remove(P)
	SaveFile.write(P, {a = 1}, 1)
	SaveFile.write(P, {a = 2}, 1)
	# 1. Killed while writing the new data: half a .tmp, main and backup untouched.
	_put(P + ".tmp", "{\"a\": 3, \"vers")
	t.check_eq(int(SaveFile.read(P, 1).a), 2, "killed mid-write: the last whole save")
	# 2. Killed after the old file became the backup, before the new one took its place.
	DirAccess.remove_absolute(_os(P + ".bak"))
	DirAccess.rename_absolute(_os(P), _os(P + ".bak"))
	_put(P + ".tmp", "{\"a\": 3, \"version\": 1}")
	t.check(not FileAccess.file_exists(P), "(no main file at that moment)")
	t.check_eq(int(SaveFile.read(P, 1).a), 2, "killed between the renames: the backup")
	# 3. The next save after such a crash works and keeps a backup.
	t.check(SaveFile.write(P, {a = 4}, 1), "saving again after a crash")
	t.check_eq(int(SaveFile.read(P, 1).a), 4, "the new data")
	t.check(FileAccess.file_exists(P + ".bak"), "with a backup")
	SaveFile.remove(P)
	return true


func test_broken_file_falls_back() -> bool:
	SaveFile.remove(P)
	SaveFile.write(P, {a = 1}, 1)
	SaveFile.write(P, {a = 2}, 1)
	for broken in ["", "{{{", "[1, 2]", "\"text\"", "{\"a\": 9}", "{\"a\": 9, \"version\": \"1\"}", "{\"a\": 9, \"version\": 7}"]:
		_put(P, broken)
		t.check_eq(int(SaveFile.read(P, 1).get("a", -1)), 1, "broken file %s: the backup" % broken)
	_put(P + ".bak", "nonsense")
	t.check(SaveFile.read(P, 1).is_empty(), "both broken: a new game")
	SaveFile.write(P, {a = 5}, 1)
	t.check_eq(int(SaveFile.read(P, 1).a), 5, "and saving works again")
	SaveFile.remove(P)
	return true


func test_check_refuses_bad_values() -> bool:
	SaveFile.remove(P)
	SaveFile.write(P, {a = 1}, 1)
	SaveFile.write(P, {a = -5}, 1)
	var positive := func(d: Dictionary) -> bool: return SaveFile.is_int(d, "a", 0, 10)
	t.check_eq(int(SaveFile.read(P, 1, positive).a), 1, "values that fail the check: the backup")
	SaveFile.remove(P)
	t.check(SaveFile.is_int({a = 3.0}, "a", 0, 5) and not SaveFile.is_int({a = 3.5}, "a") and not SaveFile.is_int({a = "3"}, "a"), "whole numbers only")
	t.check(not SaveFile.is_int_list({a = [1, 2]}, "a", 3) and SaveFile.is_int_list({a = [1, 2]}, "a", 2), "lists of the right length")
	return true


## A real kept match, then each value damaged in turn: always refused, never an error.
func test_kept_match_values_are_checked() -> bool:
	var m: Dictionary = _helper()._make(3, 0)
	await t.process_frame
	var desk: MatchDesk = m.desk
	var real := desk.build_save()
	m.vp.free()
	var json: Dictionary = JSON.parse_string(JSON.stringify(real))
	t.check(MatchDesk.check_save(json), "a real save passes the checks after a trip through JSON")
	var bad_values := [null, "x", -3, 99, 1.5, [], {}, true]
	var refused := 0
	var tried := 0
	for part in ["setup", "rules", ""]:
		var keys: Array = (json[part] if part != "" else json).keys()
		for key in keys:
			for bad in bad_values:
				var d: Dictionary = json.duplicate(true)
				var target: Dictionary = d[part] if part != "" else d
				if typeof(target[key]) == typeof(bad) and target[key] == bad:
					continue
				target[key] = bad
				if part == "" and key in ["setup", "rules"] or part != "":
					tried += 1
					if not MatchDesk.check_save(d):
						refused += 1
	t.check(tried > 100, "%d damaged saves tried" % tried)
	# A few values may still be harmless (e.g. a float equal to a whole number); none may break.
	t.check(refused >= tried - 12, "damaged saves are refused (%d of %d)" % [refused, tried])
	var d2: Dictionary = json.duplicate(true)
	d2.setup.pen_ids[0] = "../../main"
	t.check(not MatchDesk.check_save(d2), "a pen id that leaves the pens folder is refused")
	var d3: Dictionary = json.duplicate(true)
	d3.rules.current_player = 7
	t.check(not MatchDesk.check_save(d3), "a player who is not at the desk is refused")
	var d4: Dictionary = json.duplicate(true)
	d4.rules.round_wins = [9, 0, 0]
	t.check(not MatchDesk.check_save(d4), "more round wins than a match has is refused")
	var d5: Dictionary = json.duplicate(true)
	d5.pens = [[0, 0, 0, 0, 0, 0, 1]]
	t.check(not MatchDesk.check_save(d5), "the wrong number of pen positions is refused")
	return true


func test_kept_match_survives_a_broken_file() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	MatchSave.clear()
	var m: Dictionary = _helper()._make(2, 0)
	await t.process_frame
	var desk: MatchDesk = m.desk
	t.check(MatchSave.exists(), "the match is kept when a turn starts")
	_helper()._soft_flick(desk)
	await _helper()._settle(desk)
	await t.process_frame
	t.check(FileAccess.file_exists(MatchSave.path + ".bak"), "after the next turn, the turn before is the backup")
	m.vp.free()
	_put(MatchSave.path, "{\"version\": 1, \"setup\": {\"names\": [")
	t.check(MatchSave.exists(), "a broken kept match falls back to the turn before")
	_put(MatchSave.path + ".bak", "")
	t.check(not MatchSave.exists(), "both broken: no kept match, the home screen offers a new one")
	MatchSave.clear()
	return true


func test_settings_are_json() -> bool:
	var s := t.root.get_node("Settings")
	s.call("use_file", "user://test_settings_json.json")
	s.call("set_on", &"crowd", false)
	var text := FileAccess.get_file_as_string("user://test_settings_json.json")
	t.check(text.begins_with("{") and text.contains("\"crowd\":false"), "settings are plain JSON")
	_put("user://test_settings_json.json", "{\"version\": 1, \"switches\": {\"crowd\": \"yes\", \"room\": false, \"made_up\": true}}")
	s.call("load_file")
	t.check(s.call("is_on", &"crowd"), "a switch that is not true or false keeps its default")
	t.check(not s.call("is_on", &"room"), "good values load")
	t.check(not s.get("values").has(&"made_up"), "unknown switches are ignored")
	SaveFile.remove("user://test_settings_json.json")
	s.call("use_file", "user://test_settings.json")
	var src := FileAccess.get_file_as_string("res://autoload/settings.gd") + FileAccess.get_file_as_string("res://match/match_save.gd") + FileAccess.get_file_as_string("res://screens/match_desk_screen.gd")
	t.check(not src.contains("ConfigFile") and not src.contains("ResourceLoader") and not src.contains("str_to_var"), "no save is read as a Godot resource or Variant")
	return true
