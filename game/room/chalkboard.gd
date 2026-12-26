@tool
class_name Chalkboard
extends Node3D
## The idle chalkboard: class, subject, date, thought for the day, homework and a
## small score. All text is ours. Sits on the slate made by blender/build_classroom.py
## (slate x -6.3..6.3, y -5.4..0.2, front face at z -12.14).

const FONT := preload("res://fonts/patrick_hand_regular.ttf")
const CHALK := Color(0.93, 0.94, 0.9, 0.88)
const SLATE_Z := -12.13
const PX := 0.0045            # world units per font pixel

@export var class_name_text := "Class 8 - C"
@export var subject := "Sub : Science"
@export var thought := "\"Try again. Try better.\""
@export var homework: PackedStringArray = ["Ex. 3.2  Q. 1 - 8", "Draw the water cycle", "Spelling test - Mon"]
@export var monitor := "Monitor : Meena"

var _score_labels: Array[Label3D] = []
var _date_label: Label3D
var _best_label: Label3D
var _idle: Node3D
var _match: Node3D
var _parent: Node3D              # where _text and _line add their nodes

## What the match board shows (kept for tests): names, scores and the line.
var match_names: PackedStringArray = []
var match_scores: Array[int] = []
var match_line := ""
var match_crossed: Array[int] = []
var match_circled := -1


func _ready() -> void:
	for c in get_children():
		c.queue_free()
	_idle = Node3D.new()
	_idle.name = "Idle"
	add_child(_idle)
	_match = Node3D.new()
	_match.name = "Match"
	_match.visible = false
	add_child(_match)
	_parent = _idle
	_build()
	_warm_glyphs()


## Draws the score digits and names once now, so the first score change does not stall
## a frame (big glyphs are slow to make the first time, about 40 ms on the test phone).
func _warm_glyphs() -> void:
	var f := FONT as FontFile
	if f == null:
		return
	f.render_range(0, Vector2i(200, 0), 0x30, 0x39)   # scores
	for size in [80, 56]:                              # names, the line under them
		f.render_range(0, Vector2i(size, 0), 0x20, 0x7E)


## The board during a match: each player's name over a big chalk score, and one line
## under them ("first to 3", "player 1 needs one more"). Names and scores sit in columns.
## crossed: players whose score is struck through and dimmed (they lost the round);
## circled: the match winner, whose score gets a chalk ring.
func show_match(names: PackedStringArray, scores: Array[int], line: String,
		crossed: Array[int] = [], circled := -1) -> void:
	# A new mark in chalk when a score goes up on the same match.
	if _match.visible and names == match_names and scores != match_scores:
		Sound.play(&"chalk")
	match_names = names.duplicate()
	match_scores = scores.duplicate()
	match_line = line
	match_crossed = crossed.duplicate()
	match_circled = circled
	for c in _match.get_children():
		c.queue_free()
	_parent = _match
	var n := names.size()
	# Sizes from the reference: names about 0.6 units tall, scores about 1.8, the line 0.3.
	var span := 4.4 if n == 2 else 9.4        # distance between the outer columns
	var k := 1.0 if n == 2 else (0.8 if n <= 4 else 0.62)
	for i in n:
		var x := 0.0 if n == 1 else -span * 0.5 + span * i / (n - 1)
		var nl := _text(names[i], Vector2(x, -0.55), 80, HORIZONTAL_ALIGNMENT_CENTER)
		nl.pixel_size = 0.0105 * k
		var sl := _text(str(scores[i]), Vector2(x, -1.35), 200, HORIZONTAL_ALIGNMENT_CENTER)
		sl.pixel_size = 0.0125 * k
		var mid := Vector2(x, -1.35 - 1.3 * k)       # middle of the score's digits
		if i in crossed:
			var dim := Color(CHALK, CHALK.a * 0.45)
			nl.modulate = dim
			sl.modulate = dim
			_line(mid + Vector2(-0.75, -0.45) * k, mid + Vector2(0.75, 0.45) * k, 0.05 * k)
		if i == circled:
			_ring(mid, Vector2(0.95, 1.05) * k, 0.045 * k)
	var ll := _text(line, Vector2(0, -4.2), 56, HORIZONTAL_ALIGNMENT_CENTER)
	ll.pixel_size = 0.011
	_parent = _idle
	_idle.visible = false
	_match.visible = true


## Back to the everyday board (class, thought for the day, homework).
func show_idle() -> void:
	_match.visible = false
	_idle.visible = true


func is_showing_match() -> bool:
	return _match != null and _match.visible


func _build() -> void:
	_text(class_name_text, Vector2(-5.9, -0.25), 54, HORIZONTAL_ALIGNMENT_LEFT)
	_text(subject, Vector2(-5.9, -0.6), 54, HORIZONTAL_ALIGNMENT_LEFT)
	_date_label = _text("", Vector2(3.5, -0.25), 54, HORIZONTAL_ALIGNMENT_LEFT)
	_text("Thought for the day :", Vector2(-0.6, -0.95), 64, HORIZONTAL_ALIGNMENT_CENTER)
	_text(thought, Vector2(-0.6, -1.45), 70, HORIZONTAL_ALIGNMENT_CENTER)
	# Homework column behind a chalk line.
	_line(Vector2(3.1, -0.5), Vector2(3.1, -5.1), 0.035)
	_text("H.W.", Vector2(3.5, -0.85), 70, HORIZONTAL_ALIGNMENT_LEFT)
	_line(Vector2(3.5, -1.15), Vector2(4.6, -1.15), 0.03)
	for i in homework.size():
		_text(homework[i], Vector2(3.5, -1.6 - i * 0.5), 52, HORIZONTAL_ALIGNMENT_LEFT)
	_text(monitor, Vector2(3.5, -4.85), 44, HORIZONTAL_ALIGNMENT_LEFT)
	# Score corner.
	_text("PEN FIGHTERS", Vector2(-5.4, -2.6), 66, HORIZONTAL_ALIGNMENT_LEFT)
	_line(Vector2(-5.4, -2.92), Vector2(-3.3, -2.92), 0.03)
	_best_label = _text("best of 5", Vector2(-5.3, -3.2), 44, HORIZONTAL_ALIGNMENT_LEFT)
	_score_labels = [
		_text("you   0", Vector2(-5.2, -3.7), 62, HORIZONTAL_ALIGNMENT_LEFT),
		_text("...    0", Vector2(-5.2, -4.3), 62, HORIZONTAL_ALIGNMENT_LEFT),
	]
	for i in 5:
		var x := -3.4 + i * 0.42
		_box(Rect2(x, -3.85, 0.3, 0.3))
	update_date()


## Writes today's date in the corner, as a teacher would: "Date : 26 / 12".
func update_date() -> void:
	var d := Time.get_date_dict_from_system()
	_date_label.text = "Date : %d / %d" % [d.day, d.month]


## Shows a match score on the board.
func set_score(you: int, them: int, them_name := "...", best_of := 5) -> void:
	_score_labels[0].text = "you   %d" % you
	_score_labels[1].text = "%s    %d" % [them_name, them]
	_best_label.text = "best of %d" % best_of


func _text(s: String, at: Vector2, size: int, align: HorizontalAlignment) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font = FONT
	l.font_size = size
	l.pixel_size = PX
	l.modulate = CHALK
	l.outline_size = 0
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	l.position = Vector3(at.x, at.y, SLATE_Z)
	_parent.add_child(l)
	return l


func _line(a: Vector2, b: Vector2, width: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	var d := b - a
	q.size = Vector2(d.length(), width)
	q.material = _chalk_material()
	m.mesh = q
	m.position = Vector3((a.x + b.x) / 2, (a.y + b.y) / 2, SLATE_Z)
	m.rotation.z = d.angle()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_parent.add_child(m)
	return m


## A hand-drawn chalk ring: an oval that overlaps itself a little where it closes.
func _ring(center: Vector2, radius: Vector2, width: float) -> void:
	var steps := 28
	var prev := Vector2.ZERO
	for i in steps + 3:
		var a := -PI * 0.6 + TAU * i / steps
		var wobble := 1.0 + 0.04 * sin(a * 3.0) + 0.02 * i / steps
		var p := center + Vector2(cos(a) * radius.x, sin(a) * radius.y) * wobble
		if i > 0:
			_line(prev, p, width)
		prev = p


func _box(r: Rect2) -> void:
	var p := r.position
	var e := r.end
	_line(Vector2(p.x, p.y), Vector2(e.x, p.y), 0.025)
	_line(Vector2(p.x, e.y), Vector2(e.x, e.y), 0.025)
	_line(Vector2(p.x, p.y), Vector2(p.x, e.y), 0.025)
	_line(Vector2(e.x, p.y), Vector2(e.x, e.y), 0.025)


var _mat: StandardMaterial3D

func _chalk_material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat.albedo_color = CHALK
	return _mat
