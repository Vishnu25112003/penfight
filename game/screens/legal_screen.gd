class_name LegalScreen
extends InfoScreen
## The privacy policy and the terms (Plan/Screens/Info Pages.md), read from legal/*.txt so
## they can be read offline. tools/release/make_pages.py writes those files from the drafts
## on Plan/Release/Store Listing.md. The lead approved the words on 31 Dec 2026;
## until the support e-mail and date are filled in, only debug builds link to them.

const DIR := "res://legal/"
const NOT_READY := "DRAFT: the support e-mail and date are still missing"
const UNFILLED := ["(support address)", "(date of publishing)"]

@export var doc: StringName = &"privacy"

var mail_link: LinkButton


static func words(which: StringName) -> String:
	var path := DIR + String(which) + ".txt"
	# A copy checked out or written on Windows has \r\n, which hides the blank lines between paragraphs.
	return FileAccess.get_file_as_string(path).replace("\r\n", "\n") if FileAccess.file_exists(path) else ""


## True when the e-mail and date are filled in.
static func is_final(which: StringName) -> bool:
	var text := words(which)
	return text != "" and not UNFILLED.any(func(u: String) -> bool: return text.contains(u))


static func may_show(which: StringName) -> bool:
	return is_final(which) or (OS.is_debug_build() and words(which) != "")


func _title() -> String:
	return String(doc).to_upper()


func _build() -> void:
	if not is_final(doc):
		content.add_child(_text(NOT_READY, Palette.TEXT_SMALL, Palette.RED_INK))
	var paras := words(doc).split("\n\n", false)
	for i in paras.size():
		var para := paras[i].strip_edges()
		if i == 0:      # the document's own name and its date; the heading says the name
			para = para.get_slice("\n", para.count("\n"))
			content.add_child(_text(para, Palette.TEXT_SMALL, Palette.INK_SOFT))
			continue
		# "**What the game keeps.** You can..." : the bold start is a small heading.
		if para.begins_with("**") and para.find("**", 2) > 0:
			var end := para.find("**", 2)
			var head := _text(para.substr(2, end - 2).trim_suffix("."), Palette.TEXT_BODY, Palette.INK)
			head.add_theme_font_override("font", load("res://fonts/anton_regular.ttf"))
			content.add_child(head)
			para = para.substr(end + 2).strip_edges()
		if para.contains("@") and not para.contains(" "):
			mail_link = LinkButton.new()
			mail_link.name = "Mail"
			mail_link.focus_mode = Control.FOCUS_ALL
			mail_link.text = para
			mail_link.underline = LinkButton.UNDERLINE_MODE_ALWAYS
			mail_link.add_theme_color_override("font_color", Palette.RED_INK)
			mail_link.add_theme_font_size_override("font_size", Palette.TEXT_BODY)
			mail_link.pressed.connect(func() -> void: OS.shell_open("mailto:" + mail_link.text))
			content.add_child(mail_link)
		else:
			content.add_child(_text(para, Palette.TEXT_SMALL, Palette.INK_SOFT))
