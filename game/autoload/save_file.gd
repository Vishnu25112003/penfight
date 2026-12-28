class_name SaveFile
extends RefCounted
## Every save on the phone goes through here (Plan/Systems/Save.md): plain JSON (never
## Godot resources or ConfigFile values, which can build objects), a version number, and
## a backup.
##
## Writing: the new data goes to <file>.tmp; the old file becomes <file>.bak; the .tmp
## becomes <file>. Killed at any moment, there is always a whole file to read: the main
## one, or the backup.
## Reading: the main file if it parses, has the right version and passes `check`;
## otherwise the backup; otherwise {} (a new game).

const VERSION_KEY := "version"


static func write(path: String, data: Dictionary, version: int) -> bool:
	var body := data.duplicate()
	body[VERSION_KEY] = version
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(body))
	f.flush()
	f.close()
	if FileAccess.get_file_as_string(tmp).length() == 0:
		return false
	if FileAccess.file_exists(path):
		var bak := path + ".bak"
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(_os(bak))
		if DirAccess.rename_absolute(_os(path), _os(bak)) != OK:
			return false
	return DirAccess.rename_absolute(_os(tmp), _os(path)) == OK


## The saved data, from the main file or else the backup, or {}.
## check: optional Callable(Dictionary) -> bool for the values inside.
static func read(path: String, version: int, check := Callable()) -> Dictionary:
	for p in [path, path + ".bak"]:
		var d := _read_one(p, version, check)
		if not d.is_empty():
			return d
	return {}


## True when the main file or its backup can be read.
static func exists(path: String, version: int, check := Callable()) -> bool:
	return not read(path, version, check).is_empty()


## Removes the file and its backup (a finished match, a reset).
static func remove(path: String) -> void:
	for p in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(_os(p))


static func _read_one(p: String, version: int, check: Callable) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var json := JSON.new()     # parse() reports a broken file quietly
	if json.parse(FileAccess.get_file_as_string(p)) != OK:
		return {}
	var d: Variant = json.data
	if not d is Dictionary:
		return {}
	var v: Variant = d.get(VERSION_KEY)
	if not (v is float or v is int) or int(v) != version:
		return {}
	if check.is_valid() and not check.call(d):
		return {}
	return d


static func _os(p: String) -> String:
	return ProjectSettings.globalize_path(p)


# --- Value checks, for the `check` callables ---------------------------------

## d[key] is a number (JSON numbers come back as floats) with a whole value in [lo, hi].
static func is_int(d: Dictionary, key: String, lo := -2147483648, hi := 2147483647) -> bool:
	var v: Variant = d.get(key)
	if not (v is float or v is int):
		return false
	var f := float(v)
	return f == floorf(f) and f >= lo and f <= hi


static func is_num(d: Dictionary, key: String, lo := -1.0e12, hi := 1.0e12) -> bool:
	var v: Variant = d.get(key)
	return (v is float or v is int) and float(v) >= lo and float(v) <= hi


static func is_bool(d: Dictionary, key: String) -> bool:
	return d.get(key) is bool


## d[key] is an array of `size` whole numbers in [lo, hi] (size -1: any length).
static func is_int_list(d: Dictionary, key: String, size: int, lo := 0, hi := 100000) -> bool:
	var a: Variant = d.get(key)
	if not a is Array or (size >= 0 and a.size() != size):
		return false
	for v: Variant in a:
		if not (v is float or v is int) or float(v) != floorf(float(v)) or float(v) < lo or float(v) > hi:
			return false
	return true


static func is_bool_list(d: Dictionary, key: String, size: int) -> bool:
	var a: Variant = d.get(key)
	if not a is Array or a.size() != size:
		return false
	return a.all(func(v: Variant) -> bool: return v is bool)
