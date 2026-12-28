extends RefCounted
## Tests for the phone performance probe (Plan/Release/Phone Performance.md).

var t: SceneTree


func test_config_is_read() -> bool:
	var path := "user://probe_test.cfg"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("phases=all, no_room,bogus,no_3d\nseconds=3\nstart=2\npush=1\n")
	f.close()
	var probe := PerfProbe.new()
	probe.configure(PerfProbe.read_config(path))
	t.check_eq(probe.phases, ["all", "no_room", "no_3d"] as Array[String], "probe keeps known phases only")
	t.check_eq(probe.seconds, 3.0, "probe phase length")
	t.check_eq(probe.start, 2.0, "probe start delay")
	t.check(probe.push, "probe push on")
	probe.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return true


func test_no_probe_without_file() -> bool:
	t.check(not FileAccess.file_exists("user://probe.cfg"), "no probe file on this machine")
	var main := t.root.get_node_or_null("Main")
	if main:
		t.check(main.find_children("*", "PerfProbe", false, false).is_empty(), "the game runs without the probe")
	return true
