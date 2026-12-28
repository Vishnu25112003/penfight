extends RefCounted
## Tests for PipelineCacheFix: a cache file longer than its header says is cut to the
## header's length; a right one, a short one or a strange one is left alone.

var t: SceneTree

const PATH := "user://test_pipelines.cache"


func _write(data_size: int, total_data: int) -> void:
	var b := PackedByteArray()
	b.resize(PipelineCacheFix.HEADER + total_data)
	b.encode_u32(0, 0x365)
	b.encode_u32(4, data_size)
	for i in total_data:
		b[PipelineCacheFix.HEADER + i] = i % 251
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_buffer(b)
	f.close()


func _length() -> int:
	return FileAccess.open(PATH, FileAccess.READ).get_length()


func test_trims_spare_bytes() -> bool:
	_write(1000, 1200)
	t.check(PipelineCacheFix.trim_file(PATH), "a long file is trimmed")
	t.check_eq(_length(), PipelineCacheFix.HEADER + 1000, "to the header's length")
	var b := FileAccess.get_file_as_bytes(PATH)
	t.check(b[PipelineCacheFix.HEADER + 999] == 999 % 251 and b.decode_u32(4) == 1000, "the data and header are kept")
	t.check(not PipelineCacheFix.trim_file(PATH), "a right file is left alone")
	_write(1000, 800)
	t.check(not PipelineCacheFix.trim_file(PATH) and _length() == PipelineCacheFix.HEADER + 800, "a short file is left alone")
	_write(0, 800)
	t.check(not PipelineCacheFix.trim_file(PATH), "a file with no size is left alone")
	t.check(not PipelineCacheFix.trim_file("user://no_such.cache"), "no file, nothing to do")
	t.check(not FileAccess.file_exists(PATH + ".tmp"), "no temporary file left")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	t.check(PipelineCacheFix.trim() >= 0, "trim() runs with or without a cache folder")
	return true
