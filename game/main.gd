extends Node3D
## Root of the game. Holds the 3D classroom and the desk, and opens the first screen.

const FIRST_SCREEN := &"home_screen"
## Debug builds on phones print the frame rate to the log this often (seconds),
## so `adb logcat -s godot` shows it during phone tests.
const FPS_LOG_EVERY := 5.0
const PROBE_CONFIG := "user://probe.cfg"
const AUTOPLAY_CONFIG := "user://autoplay.cfg"

var _fps_timer := 0.0
var _log_perf := false
var _worst := 0.0                  # longest frame since the last PERF line (seconds)
var _slow := 0                     # frames over 25 ms since the last PERF line


func _ready() -> void:
	# The home screen shows a kept match on its Local row ("continue").
	App.show_screen(FIRST_SCREEN)
	Sound.start_room()
	DisplayRate.ask(60.0)
	_log_perf = OS.is_debug_build() and OS.has_feature("mobile")
	if _log_perf:
		RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
		# tools/phone/probe.sh puts this file on the phone to start the performance probe.
		if FileAccess.file_exists(PROBE_CONFIG):
			var probe := PerfProbe.new()
			probe.configure(PerfProbe.read_config(PROBE_CONFIG))
			add_child(probe)
		# tools/phone/heat.sh puts this file on the phone to let the game play by itself.
		if FileAccess.file_exists(AUTOPLAY_CONFIG):
			var auto := AutoPlay.new()
			auto.configure(PerfProbe.read_config(AUTOPLAY_CONFIG))
			add_child(auto)
		_log_first_frame()
	# Last, so an experiment that sets its own resolution (probe, autoplay) is left alone.
	if OS.has_feature("mobile") and get_viewport().scaling_3d_scale == 1.0 and not FileAccess.file_exists(PROBE_CONFIG):
		add_child(AutoResolution.new())


## Start time check: tools/phone/start_time.sh reads this line's log time against the launch.
func _log_first_frame() -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	print("FIRST_FRAME engine_ms=%d" % Time.get_ticks_msec())
	for line in DisplayRate.log_lines:
		print("DISPLAY ", line)


func _process(delta: float) -> void:
	if not _log_perf:
		return
	_fps_timer += delta
	# Real frame time, whatever the game speed (knockouts slow time down).
	var real := delta / maxf(Engine.time_scale, 0.01)
	_worst = maxf(_worst, real)
	# Still screens run at 30 fps on purpose (App.STILL_FPS); their frames are not slow.
	if real > PerfProbe.SLOW_FRAME and not App.is_still():
		_slow += 1
	if _fps_timer >= FPS_LOG_EVERY:
		_fps_timer = 0.0
		var vp := get_viewport().get_viewport_rid()
		print("PERF fps=%d worst_ms=%.0f slow=%d draw_calls=%d cpu_ms=%.1f gpu_ms=%.1f physics_ms=%.1f" % [
			Engine.get_frames_per_second(), _worst * 1000.0, _slow,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			RenderingServer.viewport_get_measured_render_time_gpu(vp),
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
		_worst = 0.0
		_slow = 0
