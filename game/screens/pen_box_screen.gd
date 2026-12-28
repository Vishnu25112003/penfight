class_name PenBoxScreen
extends Control
## The Pen Box (Plan/Screens/Pen Box.md): the orange tin opens over the darkened room,
## one slot per pen. Pens in the box are bright, the others are dark shapes. Tap a pen to
## see its card; tap it again (or "This is your pen") to play with it. "Shut the box"
## closes the lid and goes back to where it was opened from.
## Phones: the card sits under the tin. Wide screens: beside it.

const EDGE := 28.0
const LIFT := 0.09               # how far the picked pen rises out of its slot
const CARD_MAX := 760.0
const WIDE_ASPECT := 1.15        # wider than this: card beside the tin
const LOCKED := Color(0.035, 0.035, 0.04)
## Tabs on the reference (share, ranking, community) show once their screens exist.
const TABS := [["SHARE", &"share"], ["RANKING", &"class_ranking"], ["COMMUNITY", &"community"]]

var dim: ColorRect
var view: SubViewportContainer
var viewport: SubViewport
var camera: Camera3D
var box: PenBoxModel
var side: VBoxContainer
var tabs: HBoxContainer
var card: NotebookPage
var picture: TextureRect
var name_label: Label
var kind_label: Label
var status_label: Label
var card_logo: Logo
var choose_button: PaperButton
var shut_button: PaperButton
var pens: Array[Node3D] = []     # one per slot, in PenCollection.ORDER
var selected := -1
var _lifts := {}                 # slot -> Tween
var _shutting := false
var _age := 0.0


func _ready() -> void:
	theme = load("res://ui/theme.tres")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.04, 0.03, 0.02, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_build_view()
	_build_side()
	resized.connect(_layout)
	# The card's height is known only once its text has wrapped to the width.
	side.minimum_size_changed.connect(_layout, CONNECT_DEFERRED)
	_layout()
	var start := PenCollection.ORDER.find(PenCollection.chosen())
	select(maxi(start, 0))
	box.open()
	Sound.play(&"tin")
	_focus_first.call_deferred()


func _focus_first() -> void:
	if is_inside_tree():
		(choose_button if not choose_button.disabled else shut_button).grab_focus()


# ------------------------------------------------------------------ the tin

func _build_view() -> void:
	view = SubViewportContainer.new()
	view.name = "View"
	view.stretch = true
	view.mouse_filter = Control.MOUSE_FILTER_STOP
	view.gui_input.connect(_on_view_input)
	add_child(view)
	viewport = SubViewport.new()
	viewport.name = "Viewport"
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_2X
	view.add_child(viewport)

	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 0.96, 0.9)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	viewport.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-62, -28, 0)
	sun.light_energy = 1.05
	viewport.add_child(sun)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = 24.0
	viewport.add_child(camera)

	box = load("res://room/pen_box/pen_box.tscn").instantiate()
	viewport.add_child(box)
	for i in PenCollection.ORDER.size():
		var pen := _pen_visual(PenCollection.ORDER[i])
		pen.name = "Pen%d" % (i + 1)
		box.add_child(pen)
		if i < box.slot_count():
			pen.transform = box.slot_transform(i)
		pens.append(pen)
	_paint_pens()


## A pen's model for the box: no player band (painted the pen's own colour), and dark
## when the pen is not in the player's box yet.
func _pen_visual(pen_id: StringName) -> Node3D:
	var data := PenCollection.pen_data(pen_id)
	var holder := Node3D.new()
	holder.set_meta(&"pen_id", pen_id)
	if data == null or data.model == null:
		return holder
	var model: Node3D = data.model.instantiate()
	model.name = "Model"
	holder.add_child(model)
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(s)
			if m and m.resource_name.begins_with("band_"):
				var band := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				band.albedo_color = data.body_color
				mi.set_surface_override_material(s, band)
	return holder


func _paint_pens() -> void:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = LOCKED
	dark.roughness = 0.9
	for pen in pens:
		var owned := PenCollection.owns(pen.get_meta(&"pen_id"))
		for mi: MeshInstance3D in pen.find_children("*", "MeshInstance3D", true, false):
			if not owned:
				mi.material_override = dark
			elif mi.material_override != null:
				mi.material_override = null


## Frames the open tin (base and lid, 2.2 wide and about 3.5 deep) in the view.
func _frame_camera() -> void:
	var vs := Vector2(viewport.size)
	if vs.x < 2 or vs.y < 2:
		return
	var aspect := vs.x / vs.y
	var half_v := tan(deg_to_rad(camera.fov) * 0.5)
	var need_h := 3.75 * 0.5
	var need_w := 2.45 * 0.5
	var dist := maxf(need_h / half_v, need_w / (half_v * aspect))
	var centre := Vector3(0.0, 0.1, -0.85)
	var tilt := deg_to_rad(14.0)
	camera.position = centre + Vector3(0.0, cos(tilt), sin(tilt)) * dist
	camera.look_at(centre, Vector3.FORWARD if absf(cos(tilt)) > 0.999 else Vector3.UP)


## Which slot is under a point of the view (in its pixels), or -1.
func slot_at(p: Vector2) -> int:
	var best := -1
	var best_d := INF
	for i in mini(pens.size(), box.slot_count()):
		var xf := box.global_transform * box.slot_transform(i)
		var a := camera.unproject_position(xf * Vector3(-0.8, 0, 0))
		var b := camera.unproject_position(xf * Vector3(0.8, 0, 0))
		var d := _segment_distance(p, a, b)
		if d < best_d:
			best_d = d
			best = i
	var step := slot_spacing_px()
	return best if best_d <= maxf(step * 0.6, 24.0) else -1


## Screen distance between two slots: how big a pen is to tap.
func slot_spacing_px() -> float:
	if box.slot_count() < 2:
		return 60.0
	var p0 := camera.unproject_position(box.global_transform * box.slot_transform(0).origin)
	var p1 := camera.unproject_position(box.global_transform * box.slot_transform(1).origin)
	return p0.distance_to(p1)


## Where slot i's middle is, in this screen's coordinates (tests tap there).
func slot_screen_point(i: int) -> Vector2:
	var p := camera.unproject_position(box.global_transform * box.slot_transform(i).origin)
	return view.position + p * (view.size / Vector2(viewport.size))


static func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _on_view_input(event: InputEvent) -> void:
	var tap: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	tap = tap or (event is InputEventScreenTouch and event.pressed)
	if not tap or _shutting:
		return
	var local: Vector2 = event.position * (Vector2(viewport.size) / view.size)
	var i := slot_at(local)
	if i < 0:
		return
	view.accept_event()
	tap_slot(i)


## Tap a pen: the first tap shows its card, a second tap on the same pen chooses it.
func tap_slot(i: int) -> void:
	if i == selected:
		choose()
	else:
		select(i)


# ------------------------------------------------------------------ the card

func _build_side() -> void:
	side = VBoxContainer.new()
	side.name = "Side"
	side.add_theme_constant_override("separation", 22)
	add_child(side)

	tabs = HBoxContainer.new()
	tabs.name = "Tabs"
	tabs.add_theme_constant_override("separation", 16)
	for tab in TABS:
		if App.has_screen(tab[1]):
			var b := PaperButton.new()
			b.kind = PaperButton.Kind.SMALL
			b.text = tab[0]
			b.pressed.connect(App.show_screen.bind(tab[1]))
			tabs.add_child(b)
	tabs.visible = tabs.get_child_count() > 0
	side.add_child(tabs)

	card = NotebookPage.new()
	card.name = "Card"
	card.tilt_degrees = 0.0
	card.paper_seed = 45
	card.padding = Vector4(96, 30, 36, 34)
	side.add_child(card)
	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 6)
	card.add_child(inner)
	card_logo = Logo.new()
	card_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card_logo.font_size = 46
	inner.add_child(card_logo)
	picture = TextureRect.new()
	picture.name = "Picture"
	picture.custom_minimum_size = Vector2(0, 120)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inner.add_child(picture)
	name_label = Label.new()
	name_label.name = "Name"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
	name_label.add_theme_font_size_override("font_size", 72)
	name_label.add_theme_color_override("font_color", Palette.INK)
	inner.add_child(name_label)
	kind_label = Label.new()
	kind_label.name = "Kind"
	kind_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kind_label.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
	kind_label.add_theme_color_override("font_color", Palette.INK_SOFT)
	inner.add_child(kind_label)
	var rule := ColorRect.new()
	rule.color = Palette.INK
	rule.custom_minimum_size = Vector2(0, 4)
	inner.add_child(rule)
	status_label = Label.new()
	status_label.name = "Status"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", Palette.TEXT_BODY)
	status_label.add_theme_color_override("font_color", Palette.INK)
	inner.add_child(status_label)

	var buttons := HBoxContainer.new()
	buttons.name = "Buttons"
	buttons.add_theme_constant_override("separation", 20)
	side.add_child(buttons)
	choose_button = PaperButton.new()
	choose_button.name = "Choose"
	choose_button.kind = PaperButton.Kind.SMALL     # light paper: readable over the dark room
	choose_button.text = "This is your pen"
	choose_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choose_button.pressed.connect(choose)
	choose_button.add_theme_color_override("font_disabled_color", Palette.INK_SOFT)
	buttons.add_child(choose_button)
	shut_button = PaperButton.new()
	shut_button.name = "Shut"
	shut_button.kind = PaperButton.Kind.MAIN
	shut_button.text = "Shut the box"
	shut_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shut_button.pressed.connect(shut)
	buttons.add_child(shut_button)


func select(i: int) -> void:
	if i < 0 or i >= pens.size():
		return
	var old := selected
	selected = i
	if old >= 0 and old != i:
		_lift(old, false)
	_lift(i, true)
	_show_card()


func _lift(i: int, up: bool) -> void:
	if i >= box.slot_count():
		return
	var pen := pens[i]
	var to := box.slot_transform(i).origin + Vector3(0, LIFT if up else 0.0, 0)
	if _lifts.has(i):
		(_lifts[i] as Tween).kill()
	if Motion.reduce_motion or not is_inside_tree():
		pen.position = to
		return
	var tw := create_tween()
	tw.tween_property(pen, "position", to, 0.18).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	_lifts[i] = tw


func _show_card() -> void:
	var pen_id: StringName = PenCollection.ORDER[selected]
	var data := PenCollection.pen_data(pen_id)
	var owned := PenCollection.owns(pen_id)
	name_label.text = data.display_name.to_upper() if data else String(pen_id)
	kind_label.text = data.kind if data else ""
	picture.texture = data.icon if data else null
	picture.modulate = Color.WHITE if owned else Color(0.05, 0.05, 0.06)
	status_label.text = PenCollection.status_line(pen_id)
	var is_chosen := PenCollection.chosen() == pen_id
	choose_button.disabled = not owned or is_chosen
	choose_button.text = "Your pen" if is_chosen else "This is your pen"


## Plays with the selected pen from now on (only a pen in the box).
func choose() -> void:
	if selected < 0:
		return
	if PenCollection.choose(PenCollection.ORDER[selected]):
		_show_card()
		Sound.play(&"paper")


## Closes the lid, then goes back to the screen the box was opened from.
func shut() -> void:
	if _shutting:
		return
	_shutting = true
	if selected >= 0:
		_lift(selected, false)
	box.closed.connect(_leave, CONNECT_ONE_SHOT)
	box.close()
	Sound.play(&"tin")


func _leave() -> void:
	var to := App.previous_screen_name
	if to == &"" or to == &"pen_box" or not App.has_screen(to):
		to = App.HOME
	App.show_screen(to)


## Android back, Escape: shut the box.
func back() -> void:
	shut()


func _unhandled_input(event: InputEvent) -> void:
	if _shutting:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		shut()
	elif event.is_action_pressed("ui_up") and selected > 0:
		get_viewport().set_input_as_handled()
		select(selected - 1)
	elif event.is_action_pressed("ui_down") and selected < pens.size() - 1:
		get_viewport().set_input_as_handled()
		select(selected + 1)


func _process(delta: float) -> void:
	_age += delta


func is_still() -> bool:
	if _age < 1.0 or box.is_moving():
		return false
	for tw: Tween in _lifts.values():
		if tw.is_running():
			return false
	return true


# ------------------------------------------------------------------ layout

func _layout() -> void:
	var insets := ScreenFit.safe_insets(get_window())
	var area := Rect2(Vector2(insets.x, insets.y), size - Vector2(insets.x + insets.z, insets.y + insets.w)).grow(-EDGE)
	var wide := area.size.x / maxf(area.size.y, 1.0) > WIDE_ASPECT
	# Short screens (a phone on its side, small laptops): a smaller card without the logo.
	var compact := area.size.y < 900.0
	card_logo.visible = not compact
	picture.custom_minimum_size.y = 80.0 if compact else 120.0
	name_label.add_theme_font_size_override("font_size", 58 if compact else 72)
	card.padding = Vector4(80, 18, 30, 22) if compact else Vector4(96, 30, 36, 34)
	var side_w := minf(CARD_MAX, area.size.x * (0.42 if wide else 1.0))
	side.custom_minimum_size = Vector2(side_w, 0)
	side.size = Vector2(side_w, 0)
	side_w = maxf(side_w, side.get_combined_minimum_size().x)    # the buttons may need more
	var side_h := side.get_combined_minimum_size().y
	if wide:
		view.position = area.position
		view.size = Vector2(area.size.x - side_w - EDGE, area.size.y)
		side.position = Vector2(area.end.x - side_w, area.position.y + (area.size.y - side_h) * 0.5)
	else:
		var view_h := maxf(area.size.y - side_h - EDGE, area.size.y * 0.3)
		view.position = area.position
		view.size = Vector2(area.size.x, view_h)
		side.position = Vector2(area.position.x + (area.size.x - side_w) * 0.5, area.position.y + view_h + EDGE)
	side.size = Vector2(side_w, side_h)
	_frame_camera.call_deferred()
