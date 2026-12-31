extends RefCounted
## Tests for the info pages: How to Play and Credits (Plan/Screens/Info Pages.md).

var t: SceneTree

const SIZES := [Vector2i(1080, 2340), Vector2i(1080, 1920), Vector2i(2340, 1080), Vector2i(1280, 800)]


func _open(scene: String, size := Vector2i(1080, 2340)) -> Dictionary:
	var vp := SubViewport.new()
	vp.size = size
	t.root.add_child(vp)
	var screen: InfoScreen = load(scene).instantiate()
	vp.add_child(screen)
	return {vp = vp, screen = screen}


func _fits(m: Dictionary, label: String) -> void:
	var screen: InfoScreen = m.screen
	var pr := Rect2(screen.page.global_position, screen.page.size)
	var size := Vector2(m.vp.size)
	t.check(pr.position.x >= -1.0 and pr.end.x <= size.x + 1.0, "%s: no sideways scrolling" % label)
	var bad := []
	for l in screen.page.find_children("*", "Label", true, false):
		var lab := l as Label
		if not lab.is_visible_in_tree():
			continue
		var r := Rect2(lab.global_position, lab.size)
		if r.position.x < pr.position.x - 1.0 or r.end.x > pr.end.x + 1.0:
			bad.append(lab.text.left(30))
		if lab.get_theme_font_size("font_size") < Palette.TEXT_TINY:
			bad.append("%s too small" % lab.text.left(30))
	t.check(bad.is_empty(), "%s: text inside the page and readable %s" % [label, bad])


func test_how_to_play_cards() -> bool:
	var m := _open("res://screens/how_to_play.tscn")
	var h: HowToPlay = m.screen
	await t.process_frame
	await t.process_frame
	t.check_eq(HowToPlay.CARDS.size(), 4, "four cards: goal, flick, turns, out")
	t.check_eq(h.counter.text, "1 of 4", "starts on card 1")
	t.check(h.prev_button.disabled, "no Back on the first card")
	t.check(m.vp.gui_get_focus_owner() == h.next_button, "Next has focus")
	t.check(HowToPlay.card_text_for(3).contains("First to 3 rounds") and HowToPlay.card_text_for(3).contains("first to 2"), "the rounds come from the rules")
	for i in 3:
		h.next_button.pressed.emit()
	t.check_eq(h.counter.text, "4 of 4", "Next goes through the cards")
	t.check_eq(h.next_button.text, "Let's play", "the last card starts a match")
	h.prev_button.pressed.emit()
	t.check_eq(h.index, 2, "Back goes to the card before")
	h.back()
	t.check_eq(h.index, 1, "Android back goes to the card before too")
	# A swipe to the left shows the next card.
	var down := InputEventScreenTouch.new()
	down.pressed = true
	down.position = Vector2(800, 1000)
	h._swipe(down)
	var up := InputEventScreenTouch.new()
	up.pressed = false
	up.position = Vector2(500, 1020)
	h._swipe(up)
	t.check_eq(h.index, 2, "a swipe to the left shows the next card")
	h._swipe(down)
	up.position = Vector2(820, 1300)
	h._swipe(up)
	t.check_eq(h.index, 2, "a downward drag does not change card")
	m.vp.free()
	return true


func test_how_to_play_needs_nothing_from_outside() -> bool:
	var src := FileAccess.get_file_as_string("res://screens/how_to_play.gd") + FileAccess.get_file_as_string("res://screens/info_screen.gd")
	for word in ["HTTPRequest", "http://", "https://", "OS.shell_open"]:
		t.check(not src.contains(word), "How to Play works offline (no %s)" % word)
	return true


func test_info_pages_fit() -> bool:
	for scene in ["res://screens/how_to_play.tscn", "res://screens/credits.tscn", "res://screens/privacy.tscn", "res://screens/terms.tscn"]:
		for size: Vector2i in SIZES:
			var m := _open(scene, size)
			await t.process_frame
			await t.process_frame
			_fits(m, "%s %s" % [scene.get_file(), size])
			if m.screen is HowToPlay:
				var h: HowToPlay = m.screen
				for i in 4:
					h.show_card(i)
					await t.process_frame
					var nb := Rect2(h.next_button.global_position, h.next_button.size)
					var visible := Rect2(h.scroll.global_position, h.scroll.size)
					t.check(visible.encloses(nb) or h.scroll.get_v_scroll_bar().max_value > h.scroll.size.y, "%s card %d: Next is on screen or can be scrolled to" % [size, i + 1])
			m.vp.free()
	return true


func test_credits_from_the_file() -> bool:
	var data := CreditsScreen.read_credits()
	t.check_eq(data.rows.size(), 3, "three outside files in CREDITS.md (the fonts)")
	var m := _open("res://screens/credits.tscn")
	var c: CreditsScreen = m.screen
	await t.process_frame
	var texts := c.page.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	for r: Dictionary in data.rows:
		t.check(String(r.file).get_file() in texts, "credits name %s" % r.file)
		t.check(r.source in texts and r.licence in texts, "with its source and licence")
		var path := CreditsScreen.licence_path(r.licence)
		t.check(FileAccess.file_exists(path), "its licence file is there: %s" % path)
		t.check(c.licence_boxes.has(r.file) and not c.licence_boxes[r.file].visible, "licence text hidden until asked")
	t.check(texts.any(func(s: String) -> bool: return s.begins_with("Sounds:")), "the note about our own sounds")
	var cfg := ConfigFile.new()
	cfg.load("res://export_presets.cfg")
	var include: String = cfg.get_value("preset.0", "include_filter", "")
	t.check(include.contains("CREDITS.md") and include.contains("fonts/*_ofl.txt"), "CREDITS.md and the font licences ship with the game")
	m.vp.free()
	return true


func test_reached_from_home_and_back() -> bool:
	MatchSave.path = "user://test_saved_match.json"
	MatchSave.clear()
	var vp := SubViewport.new()
	vp.size = Vector2i(1080, 2340)
	t.root.add_child(vp)
	var home: HomeScreen = load("res://screens/home_screen.tscn").instantiate()
	vp.add_child(home)
	await t.process_frame
	t.check_eq(home.footer_links.keys(), [&"how_to_play", &"credits"], "home's footer links to How to Play and Credits")
	vp.free()
	for scene in ["res://screens/how_to_play.tscn", "res://screens/credits.tscn"]:
		var m := _open(scene)
		await t.process_frame
		t.check(m.screen.back_link.pressed.is_connected(m.screen.back), "%s: '‹ back' goes home" % scene.get_file())
		m.vp.free()
	return true


## The game's copy of the words must be the same as the drafts the lead reads.
func test_legal_words_match_the_plan() -> bool:
	var plan := ProjectSettings.globalize_path("res://").path_join("../Plan/Release/Store Listing.md")
	if not FileAccess.file_exists(plan):
		return true
	var draft := FileAccess.get_file_as_string(plan)
	for doc: StringName in [&"privacy", &"terms"]:
		var paras := LegalScreen.words(doc).split("\n\n", false)
		t.check(paras.size() >= 5, "%s has its words" % doc)
		var gone := []
		for para in paras:
			var line := para.strip_edges().get_slice("\n", 0)
			if not line.contains("@") and not draft.contains("> " + line):
				gone.append(line.left(40))
		t.check(gone.is_empty(), "%s is the same as Store Listing (else run tools/release/make_pages.py) %s" % [doc, gone])
	return true


func test_legal_pages() -> bool:
	for doc: StringName in [&"privacy", &"terms"]:
		var m := _open("res://screens/%s.tscn" % doc)
		var screen: LegalScreen = m.screen
		await t.process_frame
		t.check_eq(screen.heading.text, String(doc).to_upper(), "the heading")
		var texts: Array = screen.page.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
		t.check(not texts.any(func(s: String) -> bool: return s.contains("**")), "%s: no star marks left in the words" % doc)
		t.check_eq(texts.has("DRAFT: not approved yet"), not LegalScreen.is_final(doc), "%s: a draft says so" % doc)
		t.check(LegalScreen.is_final(doc) == LegalScreen.may_show(doc) or OS.is_debug_build(), "only a debug build shows a draft")
		m.vp.free()
	t.check(not LegalScreen.is_final(&"nothing_here") and not LegalScreen.may_show(&"nothing_here"), "a missing page is never shown")
	for preset in FileAccess.get_file_as_string("res://export_presets.cfg").split("include_filter=\"").slice(1):
		if preset.begins_with("CREDITS"):
			t.check(preset.get_slice("\"", 0).contains("legal/*.txt"), "the words ship with the game")
	return true
