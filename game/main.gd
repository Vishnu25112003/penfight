extends Node3D
## Root of the game. Holds the 3D classroom and the desk, and opens the first screen.

const FIRST_SCREEN := &"match_desk"
## Debug builds on phones print the frame rate to the log this often (seconds),
## so `adb logcat -s godot` shows it during phone tests.
const FPS_LOG_EVERY := 5.0

var _fps_timer := 0.0
var _log_perf := false
var _worst := 0.0                  # longest frame since the last PERF line (seconds)


func _ready() -> void:
	# An unfinished match comes first, so it can be carried on.
	App.show_screen(&"saved_match" if MatchSave.exists() else FIRST_SCREEN)
	Sound.start_room()
	_log_perf = OS.is_debug_build() and OS.has_feature("mobile")
	if _log_perf:
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)


func _process(delta: float) -> void:
	if not _log_perf:
		return
	_fps_timer += delta
	# Real frame time, whatever the game speed (knockouts slow time down).
	_worst = maxf(_worst, delta / maxf(Engine.time_scale, 0.01))
	if _fps_timer >= FPS_LOG_EVERY:
		_fps_timer = 0.0
		var vp := get_viewport().get_viewport_rid()
		print("PERF fps=%d worst_ms=%.0f draw_calls=%d cpu_ms=%.1f gpu_ms=%.1f physics_ms=%.1f" % [
			Engine.get_frames_per_second(), _worst * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			RenderingServer.viewport_get_measured_render_time_gpu(vp),
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		_worst = 0.0
