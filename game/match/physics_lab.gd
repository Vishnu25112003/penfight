extends Node3D
## Pen Physics test bench: a desk, two pens, a mouse flick and a slider for every value.
## Run: godot --path game res://match/physics_lab.tscn
## Drag from a pen and let go to flick it (FlickAim). Let go near where you started to cancel.

const PEN_SCENE := preload("res://match/pen.tscn")
const PEN_DIR := "res://data/pens/"

const PEN_FIELDS: Array[Array] = [
	# [property, label, min, max, step]
	["mass", "Mass", 0.3, 3.0, 0.01],
	["friction", "Friction", 0.0, 1.0, 0.01],
	["bounce", "Bounce", 0.0, 1.0, 0.01],
	["balance", "Balance point", -0.45, 0.45, 0.01],
	["linear_damp", "Slide damping", 0.0, 5.0, 0.01],
	["angular_damp", "Turn damping", 0.0, 10.0, 0.01],
	["roll_damp", "Roll damping", 0.0, 60.0, 0.5],
]
const FLICK_FIELDS: Array[Array] = [
	["max_impulse", "Flick strength", 5.0, 60.0, 0.5],
	["pull_curve", "Pull curve", 1.0, 3.0, 0.05],
	["spin_factor", "Spin from end hits", 0.0, 1.0, 0.01],
]

var pen_types: Array[PenData] = []
var pens: Array[Pen] = []
var editing := 0
var watch: PenWatch
var shot_time := -1.0
var rng := RandomNumberGenerator.new()


@onready var camera: Camera3D = $Camera3D
@onready var aim: FlickAim = %FlickAim
@onready var pull_label: Label = %PullLabel
@onready var status: Label = %Status
@onready var fields_box: VBoxContainer = %Fields
@onready var pen_a: OptionButton = %PenA
@onready var pen_b: OptionButton = %PenB
@onready var edit_choice: OptionButton = %EditChoice

var _sliders: Dictionary[String, HSlider] = {}
var _values: Dictionary[String, Label] = {}


func _ready() -> void:
	rng.randomize()
	# list_directory, not DirAccess: in an exported build the files are renamed (.remap).
	for f in ResourceLoader.list_directory(PEN_DIR):
		if f.ends_with(".tres"):
			# Copies, so sliders never change the files until "Save pen" is pressed.
			pen_types.append((load(PEN_DIR + f) as PenData).duplicate())
	for d in pen_types:
		pen_a.add_item(d.display_name)
		pen_b.add_item(d.display_name)
	for i in 2:
		var pen: Pen = PEN_SCENE.instantiate()
		pen.data = pen_types[0]
		add_child(pen)
		pens.append(pen)
	pen_a.select(0)
	pen_b.select(0)
	edit_choice.add_item("Pen A")
	edit_choice.add_item("Pen B")
	pen_a.item_selected.connect(func(i: int) -> void: _set_pen(0, i))
	pen_b.item_selected.connect(func(i: int) -> void: _set_pen(1, i))
	edit_choice.item_selected.connect(func(i: int) -> void:
		editing = i
		_refresh_sliders())
	%Reset.pressed.connect(reset_positions)
	%RandomShot.pressed.connect(random_shot)
	%Save.pressed.connect(save_pen)
	_build_sliders()
	watch = PenWatch.new(pens)
	aim.camera = camera
	aim.pens = pens
	aim.aim_changed.connect(_on_aim_changed)
	aim.aim_cancelled.connect(func() -> void: pull_label.visible = false)
	aim.flicked.connect(func(_pen: Pen, _point: Vector3, _dir: Vector3, _pull: float) -> void:
		pull_label.visible = false
		_start_watch())
	reset_positions()


func _set_pen(index: int, type_index: int) -> void:
	pens[index].data = pen_types[type_index]
	reset_positions()
	_refresh_sliders()


func reset_positions() -> void:
	pens[0].place(Vector2(0.0, 2.2), 0.0)
	pens[1].place(Vector2(0.3, -1.2), 0.25)
	watch.reset()
	shot_time = -1.0
	aim.enabled = true


func random_shot() -> void:
	var shooter := pens[0]
	var dir := (pens[1].global_position - shooter.global_position)
	dir.y = 0
	dir = dir.normalized().rotated(Vector3.UP, rng.randf_range(-0.3, 0.3))
	var pull := rng.randf_range(1.0, PenPhysics.MAX_PULL)
	FlickAim.apply_flick(shooter, shooter.axis_point(rng.randf_range(-0.8, 0.8)), dir, pull)
	_start_watch()


func save_pen() -> void:
	var d := pens[editing].data
	var path := PEN_DIR + String(d.id) + ".tres"
	var err := ResourceSaver.save(d, path)
	status.text = "Saved %s" % path if err == OK else "Could not save %s (error %d)" % [path, err]


func _start_watch() -> void:
	watch.reset()
	shot_time = 0.0
	aim.enabled = false                         # ignore touches while pens move


func _on_aim_changed(_pull: float, power: float, cancelling: bool) -> void:
	pull_label.text = "let go to cancel" if cancelling else "%d%%" % roundi(power * 100.0)
	pull_label.position = get_viewport().get_mouse_position() + Vector2(30, -60)
	pull_label.visible = true


func _physics_process(delta: float) -> void:
	if shot_time < 0.0:
		return
	shot_time += delta
	watch.step(delta)
	if watch.is_stopped():
		_show_result()
		shot_time = -1.0
		aim.enabled = true


func _process(_delta: float) -> void:
	if shot_time >= 0.0:
		var parts: Array[String] = []
		for i in pens.size():
			parts.append("%s %.2f u/s" % ["AB"[i], pens[i].linear_velocity.length()])
		status.text = "Moving %.2f s   %s" % [shot_time, "   ".join(parts)]


func _show_result() -> void:
	var parts: Array[String] = []
	for i in pens.size():
		parts.append("%s %s" % ["AB"[i], "OUT" if pens[i] in watch.out_pens else "in"])
	status.text = "Stopped after %.2f s   %s" % [shot_time, "   ".join(parts)]


func _build_sliders() -> void:
	_add_header("Pen values (the pen chosen above)")
	for f in PEN_FIELDS:
		_add_slider(f, func(v: float) -> void:
			pens[editing].data.set(f[0], v)
			pens[editing].apply_data())
	_add_header("Flick (all pens)")
	for f in FLICK_FIELDS:
		_add_slider(f, func(v: float) -> void: _set_flick(f[0], v))
	_refresh_sliders()


func _add_header(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	fields_box.add_child(l)


func _add_slider(f: Array, on_change: Callable) -> void:
	var row := HBoxContainer.new()
	var name_label := Label.new()
	name_label.text = f[1]
	name_label.custom_minimum_size.x = 300
	var slider := HSlider.new()
	slider.min_value = f[2]
	slider.max_value = f[3]
	slider.step = f[4]
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 40
	var value := Label.new()
	value.custom_minimum_size.x = 120
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(v: float) -> void:
		value.text = "%.2f" % v
		on_change.call(v))
	row.add_child(name_label)
	row.add_child(slider)
	row.add_child(value)
	fields_box.add_child(row)
	_sliders[f[0]] = slider
	_values[f[0]] = value


func _refresh_sliders() -> void:
	var d := pens[editing].data
	for f in PEN_FIELDS:
		_sliders[f[0]].set_value_no_signal(d.get(f[0]))
		_values[f[0]].text = "%.2f" % d.get(f[0])
	for f in FLICK_FIELDS:
		_sliders[f[0]].set_value_no_signal(_get_flick(f[0]))
		_values[f[0]].text = "%.2f" % _get_flick(f[0])


# Static vars cannot be read or written by name, so each one is listed here.
static func _get_flick(field: String) -> float:
	match field:
		"max_impulse": return PenPhysics.max_impulse
		"pull_curve": return PenPhysics.pull_curve
		"spin_factor": return PenPhysics.spin_factor
	return 0.0


static func _set_flick(field: String, v: float) -> void:
	match field:
		"max_impulse": PenPhysics.max_impulse = v
		"pull_curve": PenPhysics.pull_curve = v
		"spin_factor": PenPhysics.spin_factor = v
