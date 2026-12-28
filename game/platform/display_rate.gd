class_name DisplayRate
extends RefCounted
## Asks Android for the screen mode that matches the game's frame cap (60 Hz on a
## 60/90/120 Hz phone). With the screen at 90 Hz, 60 fps frames alternate between one and
## two refreshes, so every other frame has only 11.1 ms; at 60 Hz each frame gets 16.7 ms.
## Uses Godot's AndroidRuntime bridge (no plugin). Does nothing off Android.

static var log_lines: Array[String] = []


## Picks the mode id: same size as the current mode, refresh rate closest to `fps`,
## preferring an exact multiple. modes: [[id, width, height, hz], ...].
static func pick_mode(modes: Array, current: Array, fps: float) -> int:
	var best := -1
	var best_score := INF
	for m in modes:
		if m[1] != current[1] or m[2] != current[2]:
			continue
		var hz: float = m[3]
		var ratio := hz / fps
		var off := absf(ratio - roundf(ratio))
		var score := off * 1000.0 + absf(hz - fps)
		if roundf(ratio) >= 1.0 and score < best_score:
			best_score = score
			best = m[0]
	return best


static func ask(fps: float) -> void:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return
	var runtime = Engine.get_singleton("AndroidRuntime")
	var activity = runtime.getActivity()
	if activity == null:
		return
	var job = runtime.createRunnableFromGodotCallable(_apply.bind(activity, fps))
	activity.runOnUiThread(job)


static func _apply(activity, fps: float) -> void:
	var window = activity.getWindow()
	var display = activity.getWindowManager().getDefaultDisplay()
	var current = display.getMode()
	var modes := []
	for m in display.getSupportedModes():
		modes.append([m.getModeId(), m.getPhysicalWidth(), m.getPhysicalHeight(), m.getRefreshRate()])
	var cur := [current.getModeId(), current.getPhysicalWidth(), current.getPhysicalHeight(), current.getRefreshRate()]
	var id := pick_mode(modes, cur, fps)
	var params = window.getAttributes()
	if id >= 0 and id != cur[0]:
		params.preferredDisplayModeId = id
	# Android 12+ can list one mode with other rates as alternatives (60 on a 90 Hz screen);
	# a preferred refresh rate picks among those.
	params.preferredRefreshRate = fps
	window.setAttributes(params)
	var got = window.getAttributes()
	log_lines.append("modes=%s current=%s pick=%d preferredRefreshRate=%s" % [modes, cur, id, got.preferredRefreshRate])
