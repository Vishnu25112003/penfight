extends RefCounted
## AutoResolution: lower 3D resolution only on phones that stay slow, kept only if it helps.

var t: SceneTree


func _play(windows: Array) -> Dictionary:
	Settings.reset()
	var vp := SubViewport.new()
	t.root.add_child(vp)
	var a := AutoResolution.new()
	vp.add_child(a)
	a.set_process(false)
	for fps: float in windows:
		a.add_window(fps)
	var out := {scale = "%.1f" % vp.scaling_3d_scale, kept = Settings.is_on(AutoResolution.KEY), done = a.done}
	vp.free()
	return out


func test_decisions() -> bool:
	t.check_eq(_play([60.0, 58.0, 57.0, 60.0]), {scale = "1.0", kept = false, done = false}, "a fast phone keeps the full picture")
	t.check_eq(_play([40.0, 40.0, 57.0, 40.0, 40.0]), {scale = "1.0", kept = false, done = false}, "a short slow spell changes nothing")
	t.check_eq(_play([39.0, 39.0, 39.0]), {scale = "0.7", kept = false, done = false}, "a slow phone tries the lower resolution")
	t.check_eq(_play([39.0, 39.0, 39.0, 60.0, 59.0, 60.0]), {scale = "0.7", kept = true, done = true}, "it helps: kept and remembered")
	t.check_eq(_play([39.0, 39.0, 39.0, 38.0, 40.0, 41.0]), {scale = "1.0", kept = false, done = true}, "it does not help: back to full")
	Settings.reset()
	return true


func test_remembered() -> bool:
	Settings.reset()
	Settings.set_on(AutoResolution.KEY, true)
	var vp := SubViewport.new()
	t.root.add_child(vp)
	vp.add_child(AutoResolution.new())
	t.check_eq("%.1f" % vp.scaling_3d_scale, "0.7", "the next start begins at the lower resolution")
	vp.free()
	Settings.reset()
	return true
