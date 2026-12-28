class_name PerfProbe
extends Node
## Phone performance probe, for debug builds only. main.gd adds it when the file
## user://probe.cfg exists (tools/phone/probe.sh puts it there). It switches parts of the
## scene off in turn, each phase `seconds` long, and prints the mean graphics time and the
## number of slow frames of each phase. The phone moves its graphics clock to keep the chip
## about 80 % busy, so read these lines together with the clock and busy files
## (tools/phone/probe.sh does).
##
## probe.cfg lines (key=value): phases=all,no_room,no_3d  seconds=5  start=18  push=1
## start = seconds to wait first (to open a match); push = flick every pen at each phase start.

const PHASES := ["all", "no_ui", "no_room", "no_desk", "no_pens", "no_shadow", "no_3d",
	"scale50", "linear", "no_env", "empty3d", "t120", "no_report", "room_flat", "room_noaniso", "room_simple", "scale75"]
const SLOW_FRAME := 0.025

var phases: Array[String] = ["all", "no_room", "no_3d"]
var seconds := 5.0
var start := 18.0
var push := false

var _t := 0.0
var _phase := -1
var _gpu := 0.0
var _frames := 0
var _slow := 0
var _env: Environment
var _ticks := 240
var _tonemap := Environment.TONE_MAPPER_FILMIC
var _last := ""


static func read_config(path: String) -> Dictionary:
	var out := {}
	var text := FileAccess.get_file_as_string(path)
	for line in text.split("\n", false):
		var kv := line.strip_edges().split("=", true, 1)
		if kv.size() == 2:
			out[kv[0].strip_edges()] = kv[1].strip_edges()
	return out


func configure(cfg: Dictionary) -> void:
	if cfg.has("phases"):
		phases.clear()
		for p in String(cfg.phases).split(",", false):
			if p.strip_edges() in PHASES:
				phases.append(p.strip_edges())
	seconds = float(cfg.get("seconds", seconds))
	start = float(cfg.get("start", start))
	push = String(cfg.get("push", "0")) == "1"


func _ready() -> void:
	_ticks = Engine.physics_ticks_per_second
	print("PROBE start phases=%s seconds=%.1f push=%s" % [",".join(phases), seconds, push])


func _process(delta: float) -> void:
	_t += delta
	var since := _t - start
	if since < 0.0 or phases.is_empty():
		return
	var index := int(floor(since / seconds))
	if index != _phase:
		_report()
		if index >= phases.size() * 2:
			_set_phase("all")
			print("PROBE done")
			set_process(false)
			return
		_phase = index
		_set_phase(phases[index % phases.size()])
		if push:
			_push_pens()
	var t := fmod(since, seconds)
	if t > 0.5 and t < seconds - 0.2:
		_gpu += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
		_frames += 1
		if delta / maxf(Engine.time_scale, 0.01) > SLOW_FRAME:
			_slow += 1


func _report() -> void:
	if _phase >= 0 and _frames > 0:
		print("PROBE %d %s gpu=%.2f slow=%d" % [Time.get_ticks_msec(),
			phases[_phase % phases.size()], _gpu / _frames, _slow])
	_gpu = 0.0
	_frames = 0
	_slow = 0


func _pens() -> Array[Node]:
	return get_tree().root.find_children("*", "Pen", true, false)


func _push_pens() -> void:
	for node in _pens():
		var pen := node as Pen
		var to := -pen.global_position
		to.y = 0.0
		var dir := to.normalized().rotated(Vector3.UP, randf_range(-1.2, 1.2))
		pen.flick(pen.balance_point() + Vector3(randf_range(-0.3, 0.3), 0, 0),
			dir * pen.mass * randf_range(2.0, 4.0))


func _set_phase(n: String) -> void:
	var root := get_tree().current_scene
	var room := root.get_node_or_null("Room") as Node3D
	var desk := root.get_node_or_null("Desk") as Node3D
	var we := room.get_node_or_null("Environment") as WorldEnvironment if room else null
	if we and _env == null:
		_env = we.environment
		_tonemap = _env.tonemap_mode
	var prev := _last
	_last = n
	var empty := n == "empty3d"
	get_viewport().disable_3d = n == "no_3d"
	get_viewport().scaling_3d_scale = 0.5 if n == "scale50" else (0.75 if n == "scale75" else 1.0)
	Engine.physics_ticks_per_second = 120 if n == "t120" else _ticks
	if room:
		room.visible = n != "no_room"
		for c in ["Model", "Chalkboard"]:
			var part := room.get_node_or_null(c) as Node3D
			if part:
				part.visible = not empty
	if desk:
		desk.visible = n != "no_desk" and not empty
	for c in get_tree().root.find_children("*", "CanvasLayer", true, false):
		(c as CanvasLayer).visible = n != "no_ui"
	for node in _pens():
		var pen := node as Pen
		pen.visible = n != "no_pens" and not empty
		var shadow := pen.find_child("Shadow", true, false) as Node3D
		if shadow:
			shadow.visible = n != "no_shadow"
		if n == "no_report" or prev == "no_report":
			pen.report_impacts = n != "no_report"
	if room:
		_room_materials(room, n)
	if _env:
		_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if n == "linear" else _tonemap
		we.environment = null if n == "no_env" else _env


## room_flat: the room in one flat unshaded colour (the cost of covering the screen).
## room_noaniso: the room's own shader without anisotropic filtering.
var _room_swaps := {}      # MeshInstance3D -> original surface override materials
var _flat: StandardMaterial3D
var _noaniso := {}         # original ShaderMaterial -> copy on the plain-filter shader


func _room_materials(room: Node3D, n: String) -> void:
	var model := room.get_node_or_null("Model")
	if model == null:
		return
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if not _room_swaps.has(mi):
			var keep := []
			for i in mi.mesh.get_surface_count():
				keep.append(mi.get_surface_override_material(i))
			_room_swaps[mi] = keep
		for i in mi.mesh.get_surface_count():
			var original: Material = _room_swaps[mi][i]
			var used: Material = original if original else mi.mesh.surface_get_material(i)
			if n == "room_flat":
				mi.set_surface_override_material(i, _flat_material())
			elif n == "room_noaniso" and used is ShaderMaterial:
				mi.set_surface_override_material(i, _plain_filter(used as ShaderMaterial))
			elif n == "room_simple" and used is ShaderMaterial:
				mi.set_surface_override_material(i, _simple(used as ShaderMaterial))
			else:
				mi.set_surface_override_material(i, original)


func _flat_material() -> StandardMaterial3D:
	if _flat == null:
		_flat = StandardMaterial3D.new()
		_flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_flat.albedo_color = Color(0.55, 0.5, 0.4)
	return _flat


func _plain_filter(m: ShaderMaterial) -> ShaderMaterial:
	if not _noaniso.has(m):
		var copy := m.duplicate() as ShaderMaterial
		var shader := Shader.new()
		shader.code = m.shader.code.replace("filter_linear_mipmap_anisotropic", "filter_linear_mipmap")
		copy.shader = shader
		_noaniso[m] = copy
	return _noaniso[m]


## room_simple: the room's textures without the lighting maths (albedo x baked light only).
var _simple_copies := {}
func _simple(m: ShaderMaterial) -> ShaderMaterial:
	if not _simple_copies.has(m):
		var copy := m.duplicate() as ShaderMaterial
		var shader := Shader.new()
		var code := m.shader.code
		var i := code.find("void fragment()")
		shader.code = code.substr(0, i) + """void fragment() {
	vec3 albedo = albedo_color.rgb;
	if (use_albedo_texture) {
		albedo *= texture(albedo_texture, UV).rgb;
	}
	vec3 baked = texture(lightmap, UV2).rgb;
	ALBEDO = albedo * (room_ambient * baked.r + room_sun_color * 0.6 * baked.g) + emission.rgb;
}
"""
		copy.shader = shader
		_simple_copies[m] = copy
	return _simple_copies[m]
