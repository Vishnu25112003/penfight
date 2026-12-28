class_name PipelineCacheFix
extends RefCounted
## Makes Godot's Vulkan pipeline cache usable on phones whose driver reports a bigger cache
## than it writes (the Galaxy test phone, Mali-G68; Plan/Systems/Phone Performance.md).
##
## Godot saves the cache (user://vulkan/pipelines.*.cache) as a 48-byte header, then the
## driver's data. It sizes the file by the driver's size query, but the driver writes
## less, so the file ends with spare bytes; on the next start Godot finds the length does
## not match the header and throws the whole cache away. Every start then rebuilds every
## pipeline: 2.5 s on the first frame of the classroom instead of 0.1 s.
##
## trim() cuts the spare bytes so the length matches the header again. Godot still checks
## its hash of the data when it loads the file, so if this were ever wrong the cache would
## only be ignored, as it was before. Only a clean quit saved a good file, and Android
## players rarely quit cleanly. Cheap when there is nothing to do (reads 8 bytes a file).

const DIR := "user://vulkan"
const HEADER := 48


## Trims every cache file that is longer than its header says. Returns how many it fixed.
static func trim() -> int:
	var fixed := 0
	var dir := DirAccess.open(DIR)
	if dir == null:
		return 0
	for file_name in dir.get_files():
		if file_name.begins_with("pipelines.") and file_name.ends_with(".cache") and trim_file(DIR.path_join(file_name)):
			fixed += 1
	return fixed


static func trim_file(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var length := f.get_length()
	if length <= HEADER:
		return false
	f.seek(4)
	var data_size := f.get_32()
	if data_size == 0 or HEADER + data_size >= length:
		return false               # already right (or not a file we understand)
	f.seek(0)
	var bytes := f.get_buffer(HEADER + data_size)
	f.close()
	if bytes.size() != HEADER + data_size:
		return false
	# Written beside it, then renamed over it, so a half-written file is never left.
	var tmp := path + ".tmp"
	var w := FileAccess.open(tmp, FileAccess.WRITE)
	if w == null:
		return false
	w.store_buffer(bytes)
	w.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK
