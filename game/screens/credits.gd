class_name CreditsScreen
extends InfoScreen
## Credits (Plan/Screens/Info Pages.md), read from CREDITS.md, which ships with the game
## together with the font licences (export include filter). Each outside file gets a row
## with its source and licence; "licence ›" shows the licence text.

const CREDITS_FILE := "res://CREDITS.md"
const MADE_BY := "Pen Fighters is made by a small team. The models, textures, pictures, faces, sounds and code are all our own."

var rows: Array[Dictionary] = []      # {file, source, licence}
var licence_boxes := {}               # file -> Label (hidden until asked)


## The table rows of CREDITS.md: [{file, source, licence}], plus the lines that follow it.
static func read_credits(path := CREDITS_FILE) -> Dictionary:
	var out := {rows = [] as Array[Dictionary], notes = [] as Array[String]}
	if not FileAccess.file_exists(path):
		return out
	var after_table := false
	for raw in FileAccess.get_file_as_string(path).split("\n"):
		var line := raw.strip_edges()
		if line.begins_with("|"):
			var cells := line.trim_prefix("|").trim_suffix("|").split("|")
			if cells.size() < 3 or cells[0].strip_edges() in ["File", "---"] or cells[0].strip_edges().begins_with("-"):
				continue
			out.rows.append({file = cells[0].strip_edges().replace("`", ""), source = cells[1].strip_edges(), licence = cells[2].strip_edges().replace("`", "")})
			after_table = true
		elif after_table and line != "":
			out.notes.append(line.replace("`", ""))
	return out


## The licence file a row names ("see fonts/anton_ofl.txt"), or "".
static func licence_path(licence: String) -> String:
	var at := licence.find("see ")
	if at < 0:
		return ""
	return "res://" + licence.substr(at + 4).strip_edges()


func _title() -> String:
	return "CREDITS"


func _build() -> void:
	content.add_child(_text(MADE_BY, Palette.TEXT_BODY, Palette.INK_SOFT))
	var data := read_credits()
	rows = data.rows
	var section := _text("FONTS AND OTHER OUTSIDE FILES", Palette.TEXT_SMALL, Palette.INK)
	section.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
	content.add_child(section)
	for r in rows:
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		var name_label := _text(String(r.file).get_file(), Palette.TEXT_BODY, Palette.INK)
		box.add_child(name_label)
		box.add_child(_text(r.source, Palette.TEXT_TINY, Palette.INK_SOFT))
		box.add_child(_text(r.licence, Palette.TEXT_TINY, Palette.INK_SOFT))
		var path := licence_path(r.licence)
		if path != "" and FileAccess.file_exists(path):
			var link := LinkButton.new()
			link.focus_mode = Control.FOCUS_ALL   # links only take focus for screen readers by default
			link.text = "licence ›"
			link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
			link.add_theme_color_override("font_color", Palette.RED_INK)
			link.add_theme_font_size_override("font_size", Palette.TEXT_SMALL)
			box.add_child(link)
			var full := _text(FileAccess.get_file_as_string(path), Palette.TEXT_TINY, Palette.INK_SOFT)
			full.visible = false
			box.add_child(full)
			licence_boxes[r.file] = full
			link.pressed.connect(func() -> void: full.visible = not full.visible)
		content.add_child(box)
	for note: String in data.notes:
		content.add_child(_text(note, Palette.TEXT_SMALL, Palette.INK_SOFT))
