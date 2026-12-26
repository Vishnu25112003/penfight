class_name MatchMoments
extends Control
## The big moments of a match, drawn over the desk (Plan/Screens/Match Moments.md):
## - knockout: time slows for a moment as the pen goes over the edge
## - round won: the score in the players' colours slams onto the desk, the old score
##   behind it, with "PLAYER 1 TAKES IT" under it
## - match point: a large tilted "MATCH POINT" with the name, slams in and leaves
## - match won: the winner's pen rises up to the camera, paper planes fly, and
##   "PLAYER 1 / WON 3-0"
## A tap skips any moment. With reduce motion there is no slow motion, tilt, slam or
## flying paper: things fade in and out instead.

signal match_won_finished

const ANTON := preload("res://fonts/anton_regular.ttf")
## Knockout slow motion: game speed and how long it lasts in real seconds.
const SLOW := 0.3
const SLOW_TIME := 0.45
## How long each moment stays up (seconds). None may hold up play for more than 2.
const ROUND_TIME := 1.9
const MATCH_POINT_TIME := 1.4
const MATCH_WON_TIME := 2.0
const TILT := -4.0
const DARK := Color("#1C2340")

## The moment on screen now: &"", &"round", &"match_point" or &"match_won".
var playing := &""
## Whether time is slowed for a knockout now.
var slowed := false
var banner: Control
var _timer := 0.0
var _slow_timer := 0.0
var _lifted: Pen
var _lift_camera: Camera3D
var _lift_depth := 0.0
var _lift_tween: Tween
var _pen_at := Vector2.ZERO
var _banner_tween: Tween
var _fitted_to := INF
var _planes: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Make the banner letters now, not on the first knockout (Anton is a distance-field
	# font, so one set serves every size).
	var f := ANTON as FontFile
	if f:
		var size := Vector2i(f.msdf_size, 0)
		f.render_range(0, size, 0x30, 0x39)    # digits
		f.render_range(0, size, 0x41, 0x5A)    # capitals
		f.render_range(0, size, 0x2D, 0x2D)    # -
		f.render_range(0, size, 0xB7, 0xB7)    # ·


func is_playing() -> bool:
	return playing != &""


## Time slows briefly as a pen goes off.
func knockout() -> void:
	if Motion.reduce_motion:
		return
	slowed = true
	_slow_timer = SLOW_TIME
	Engine.time_scale = SLOW


## The round's score: old_scores ghosted first, then the winner's new score slams in.
func round_won(old_scores: Array[int], new_scores: Array[int], winner: int, names: PackedStringArray,
		colors: Array[Color], at: Vector2) -> void:
	_clear()
	playing = &"round"
	_timer = ROUND_TIME
	var box := _box()
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(_font_size(0.02)))
	box.add_child(row)
	var n := new_scores.size()
	var big := _font_size(0.24 if n == 2 else (0.17 if n <= 4 else 0.13))
	var winner_label: Label
	for p in n:
		if p > 0:
			var dash := _label("-", int(big * 0.5), DARK, Palette.WHITE, 10)
			dash.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(dash)
		var l := _label(str(old_scores[p]), big, colors[p], Palette.WHITE, int(big * 0.07))
		l.name = "Score%d" % (p + 1)
		row.add_child(l)
		if p == winner:
			winner_label = l
	# Big digits leave room under them; pull the caption up to the numbers.
	box.add_theme_constant_override("separation", -int(big * 0.2))
	var caption := _label("%s takes it" % names[winner], _font_size(0.085), DARK, Palette.WHITE, 12)
	caption.name = "Caption"
	caption.text = caption.text.to_upper()
	caption.modulate.a = 0.0
	box.add_child(caption)
	_place(box, at)
	Motion.tilt(box, TILT)
	# Old score first, then the new number.
	row.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(row, "modulate:a", 1.0, 0.12)
	tw.tween_interval(0.18)
	tw.tween_callback(_reveal.bind(winner_label, str(new_scores[winner])))
	tw.tween_interval(0.12)
	tw.tween_callback(_reveal.bind(caption, ""))


func _reveal(l: Variant, text: String) -> void:
	if not is_instance_valid(l):
		return
	if text != "":
		l.text = text
	l.modulate.a = 1.0
	Motion.stamp(l)


## "MATCH POINT" with the names of everyone one round from winning. Does not stop aiming.
func match_point(names: Array[String]) -> void:
	_clear()
	playing = &"match_point"
	_timer = MATCH_POINT_TIME
	var box := _box()
	var title := _label("MATCH POINT", _font_size(0.135), Palette.WHITE, DARK, 16)
	title.name = "Title"
	box.add_child(title)
	var who := _label(" · ".join(names).to_upper(), _font_size(0.075), DARK, Palette.WHITE, 10)
	who.name = "Names"
	box.add_child(who)
	_place(box, size * Vector2(0.5, 0.5))
	Motion.tilt(box, TILT)
	Motion.stamp(box)


## The winner's pen rises to the camera, paper planes fly, and "PLAYER 1 / WON 3-0" with
## the name in the winner's colour. match_won_finished follows after MATCH_WON_TIME (or a
## tap); the name and the pen stay up over the result sheet.
## at: where the banner goes; pen_at: where on screen the pen floats (the desk's far end).
func match_won(winner_name: String, color: Color, score_text: String, pen: Pen, camera: Camera3D,
		at: Vector2, pen_at: Vector2) -> void:
	_clear()
	playing = &"match_won"
	_timer = MATCH_WON_TIME
	var box := _box()
	var title := _label(winner_name.to_upper(), _font_size(0.16), color, Palette.WHITE, 16)
	title.name = "Title"
	box.add_child(title)
	var won := _label("WON %s" % score_text, _font_size(0.07), Palette.WHITE, DARK, 12)
	won.name = "Won"
	box.add_child(won)
	_place(box, at)
	_banner_tween = Motion.stamp(box)
	if pen and camera:
		_lift(pen, camera, pen_at)
	if not Motion.reduce_motion:
		_planes = PaperPlanes.new()
		_planes.name = "PaperPlanes"
		add_child(_planes)
		move_child(_planes, 0)


## Moves the banner up (and makes it smaller if it must) so it ends above y.
func fit_above(y: float) -> void:
	if not is_instance_valid(banner):
		return
	if is_equal_approx(y, _fitted_to):
		return
	_fitted_to = y
	# Finish the slam at once, so it does not undo the fit.
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	banner.modulate.a = 1.0
	banner.offset_transform_scale = Vector2.ONE
	var r := banner.get_rect()
	var room := y - 12.0
	if r.end.y <= room:
		return
	# Between the floating pen (if any) and y.
	var top_limit := _pen_at.y + size.y * 0.035 if is_instance_valid(_lifted) else 0.0
	top_limit = minf(top_limit, room - r.size.y * 0.4)
	var s := minf(1.0, (room - top_limit) / r.size.y)
	banner.offset_transform_scale = Vector2(s, s)
	# Scaled about its middle: put the scaled box's bottom on room.
	banner.position.y = room - r.size.y * (0.5 + s * 0.5)


## Ends the moment on screen now. A won match keeps its name and pen up.
func skip() -> void:
	var was := playing
	if was == &"match_won":
		playing = &""
		if is_instance_valid(_planes):
			_planes.queue_free()
		_planes = null
		match_won_finished.emit()
		return
	_clear()


func _process(delta: float) -> void:
	# Real seconds, whatever the game speed.
	var real := delta / maxf(Engine.time_scale, 0.01)
	if slowed:
		_slow_timer -= real
		if _slow_timer <= 0.0:
			_end_slow()
	if playing != &"":
		_timer -= real
		if _timer <= 0.0:
			skip()


func _end_slow() -> void:
	slowed = false
	Engine.time_scale = 1.0


func _exit_tree() -> void:
	if slowed:
		_end_slow()


func _clear() -> void:
	playing = &""
	if is_instance_valid(banner):
		var old := banner
		banner = null
		var tw := old.create_tween()
		tw.tween_property(old, "modulate:a", 0.0, Motion.FADE)
		tw.tween_callback(old.queue_free)
	if is_instance_valid(_planes):
		_planes.queue_free()
	_planes = null


func _box() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Banner"
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", -int(_font_size(0.02)))
	add_child(box)
	banner = box
	return box


## Puts the banner centred on at, kept inside the screen.
func _place(box: Control, at: Vector2) -> void:
	box.reset_size()
	var s := box.get_combined_minimum_size()
	box.size = s
	var p := at - s * 0.5
	p.x = clampf(p.x, 0.0, maxf(size.x - s.x, 0.0))
	p.y = clampf(p.y, 0.0, maxf(size.y - s.y, 0.0))
	box.position = p


## A text size as a share of the screen's short side.
func _font_size(share: float) -> int:
	return maxi(int(minf(size.x, size.y * 0.75) * share), 12)


func _label(text: String, font_size: int, fill: Color, outline: Color, outline_size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", ANTON)
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", fill)
	l.add_theme_color_override("font_outline_color", outline)
	l.add_theme_constant_override("outline_size", outline_size)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.4))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(int(font_size * 0.04), 2))
	l.add_theme_constant_override("shadow_outline_size", outline_size)
	return l


## Lifts the pen off the desk to float in front of the camera, lying across the view.
func _lift(pen: Pen, camera: Camera3D, pen_at: Vector2) -> void:
	_lifted = pen
	pen.freeze = true
	pen.linear_velocity = Vector3.ZERO
	pen.angular_velocity = Vector3.ZERO
	var shadow := pen.find_child("Shadow", true, false) as Node3D
	if shadow:
		shadow.visible = false
	var cb := camera.global_basis
	# Over the desk's far end, close enough to the camera to look big.
	var depth := camera.global_position.distance_to(pen.global_position) * 0.2
	_lift_camera = camera
	_lift_depth = depth
	_pen_at = pen_at
	var target_pos := camera.project_position(pen_at, depth)
	var target := Transform3D(cb.rotated(-cb.z, deg_to_rad(8.0)), target_pos)
	if Motion.reduce_motion:
		pen.global_transform = target
		return
	var tw := pen.create_tween()
	_lift_tween = tw
	tw.tween_property(pen, "global_transform", target, 0.8).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(pen, "global_position", target_pos + cb.y * 0.15, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Folded paper planes crossing the screen.
class PaperPlanes extends Control:
	const COUNT := 14
	const LIFE := 2.2
	var _planes: Array[Dictionary] = []
	var _age := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var s := get_parent_area_size()
		var k := minf(s.x, s.y) / 1080.0
		for i in COUNT:
			var from_left := i % 2 == 0
			var y := rng.randf_range(0.05, 0.75) * s.y
			var speed := rng.randf_range(650.0, 1100.0) * k
			var dir := Vector2(1 if from_left else -1, rng.randf_range(-0.35, 0.25)).normalized()
			_planes.append({
				pos = Vector2(-80.0 * k if from_left else s.x + 80.0 * k, y) - dir * rng.randf_range(0, 500) * k,
				vel = dir * speed,
				size = rng.randf_range(34.0, 60.0) * k,
				wobble = rng.randf_range(0.0, TAU),
			})

	func _process(delta: float) -> void:
		var real := delta / maxf(Engine.time_scale, 0.01)
		_age += real
		for p in _planes:
			p.pos += p.vel * real
			p.vel.y += 60.0 * real
			p.wobble += real * 5.0
		queue_redraw()
		if _age > LIFE:
			queue_free()

	func _draw() -> void:
		for p in _planes:
			var a: float = (p.vel as Vector2).angle() + sin(p.wobble) * 0.12
			var s: float = p.size
			var rot := Transform2D(a, p.pos)
			var nose := rot * Vector2(s, 0)
			var back_l := rot * Vector2(-s * 0.7, -s * 0.5)
			var back_r := rot * Vector2(-s * 0.7, s * 0.5)
			var fold := rot * Vector2(-s * 0.45, 0)
			draw_colored_polygon(PackedVector2Array([nose, back_l, fold]), Palette.PAPER_LIGHT)
			draw_colored_polygon(PackedVector2Array([nose, fold, back_r]), Palette.PAPER.darkened(0.12))
			draw_line(nose, fold, Palette.PAPER.darkened(0.3), maxf(s * 0.05, 1.0), true)
