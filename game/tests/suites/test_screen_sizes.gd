extends RefCounted
## Every menu screen at small and large phones, a tablet, and portrait and landscape
## (Plan/Release/Test Plan.md: "Small phone, large phone, tablet, portrait and landscape").
## Checks that nothing visible lies off the screen (things inside a scroll list may) and
## that each screen gives something the keyboard focus.

var t: SceneTree

const SIZES := {
	"small phone": Vector2i(720, 1280),
	"large phone": Vector2i(1440, 3200),
	"tablet": Vector2i(1600, 2560),
	"tablet on its side": Vector2i(2560, 1600),
	"phone on its side": Vector2i(2340, 1080),
}
const SCREENS: Array[StringName] = [&"home_screen", &"local_players", &"pen_picker", &"solo_entry", &"solo_ladder", &"pen_box", &"certificate", &"how_to_play", &"credits", &"privacy", &"terms"]


func _inside_scroll(c: Control, root: Control) -> bool:
	var n := c.get_parent()
	while n != null and n != root:
		if n is ScrollContainer:
			return true
		n = n.get_parent()
	return false


func _off_screen(screen: Control, vp: SubViewport) -> Array[String]:
	var out: Array[String] = []
	var rect := Rect2(Vector2.ZERO, Vector2(vp.size)).grow(1.0)
	for node in screen.find_children("*", "Control", true, false):
		var c := node as Control
		if not c.is_visible_in_tree() or c.size.x < 1.0 or c.size.y < 1.0 or _inside_scroll(c, screen):
			continue
		if c.modulate.a < 0.05 or c.mouse_filter == Control.MOUSE_FILTER_IGNORE and not (c is Label or c is TextureRect):
			continue                            # invisible or decoration (torn edges, shadows)
		var r := c.get_global_rect()
		if not rect.encloses(r):
			out.append("%s %s" % [screen.get_path_to(c), r])
	return out


## Things inside a list that would swallow a swipe.
func _swipe_stoppers(scroll: Node) -> Array[String]:
	var out: Array[String] = []
	for c: Control in scroll.find_children("*", "Control", true, false):
		if c.mouse_filter == Control.MOUSE_FILTER_STOP and not (c is LineEdit or c is Range or c is ScrollContainer):
			out.append(String(scroll.get_path_to(c)))
	return out


## The certificate only opens for a champion: win all eleven (on paper) first.
func _become_champion() -> void:
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()
	SaveFile.remove(SoloProgress.path)
	MatchSave.clear(true)
	SoloProgress.load_file()
	for i in RivalData.LADDER.size():
		SoloProgress.start(&"first_bench")
		SoloProgress.finish(true)


func _clean_up() -> void:
	SaveFile.remove(PenCollection.path)
	PenCollection.load_file()
	SaveFile.remove(SoloProgress.path)
	SoloProgress.load_file()


func test_every_screen_fits_every_size() -> bool:
	_become_champion()
	t.check(SoloProgress.ever_champion(), "champion, so the certificate opens")
	for size_name: String in SIZES:
		var window: Vector2i = SIZES[size_name]
		for screen_name in SCREENS:
			var vp := SubViewport.new()
			vp.size = Vector2i(ScreenFit.canvas_for(window))
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
			t.root.add_child(vp)
			var screen: Control = load("res://screens/%s.tscn" % screen_name).instantiate()
			vp.add_child(screen)
			# Let pop-in and slide-in motions finish and the containers settle.
			for i in 480:
				await t.process_frame
			var off := _off_screen(screen, vp)
			t.check(off.is_empty(), "%s on a %s: everything on screen%s" % [screen_name, size_name, "" if off.is_empty() else " (off: %s)" % ", ".join(off.slice(0, 3))])
			t.check(vp.gui_get_focus_owner() != null, "%s on a %s: something has the keyboard focus" % [screen_name, size_name])
			for s in screen.find_children("*", "ScrollContainer", true, false):
				var stuck := _swipe_stoppers(s)
				t.check(s is TouchScroll and stuck.is_empty(), "%s on a %s: a swipe scrolls from anywhere%s" % [screen_name, size_name, "" if stuck.is_empty() else " (stopped by %s)" % ", ".join(stuck.slice(0, 3))])
			vp.free()
	_clean_up()
	return true
