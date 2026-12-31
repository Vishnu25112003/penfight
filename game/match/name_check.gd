class_name NameCheck
extends RefCounted
## Checks a player's name (Plan/Screens/Solo Entry.md): 2 to 16 letters, numbers, spaces
## and . _ -, at least one letter, no links, no rude words. Letters of any script are
## fine (Tamil, Hindi and others). Rude words are caught through spaces, dots, repeated
## letters and number-for-letter swaps.

const MIN := 2
const MAX := 16

## Rude words in English and in Indian languages written in English letters. Kept short
## on purpose: it catches the common ones; more can be added here.
const BLOCKED: Array[String] = [
	"fuck", "fuk", "shit", "bitch", "bastard", "cunt", "dick", "cock", "pussy", "slut", "whore",
	"asshole", "arsehole", "nigger", "nigga", "fag", "rape", "porn", "sex", "penis", "vagina", "boob",
	"chutiya", "chutia", "madarchod", "mc", "bc", "behenchod", "bhenchod", "bsdk", "bhosdi", "gandu",
	"randi", "lund", "lauda", "loda", "harami",
	"punda", "thevidiya", "otha", "oombu", "koothi",
	"modda", "dengu", "lanja",
	"nazi", "hitler",
]
## Short words, or words inside ordinary names (grape, dengue), only count as a whole word.
const WHOLE_WORD_ONLY: Array[String] = ["mc", "bc", "fag", "sex", "dick", "cock", "otha", "rape", "dengu", "loda", "lund"]
const SWAPS := {"0": "o", "1": "i", "3": "e", "4": "a", "5": "s", "7": "t", "8": "b", "@": "a", "$": "s", "!": "i"}


## The longest name on the Player Card, in letters as people count them.
const CARD_MAX := 12
static var _letter: RegEx
## The most characters a kept match takes for a name (MatchSetup.check_dict).
const KEPT_MAX := 40


## Where each whole letter ends. "\\X" is a letter with its vowel signs and marks. The text
## server could tell too, but only with language data that is not in the phone build: there it
## counted every Tamil and Hindi vowel sign as a letter (found on the Galaxy, 31 Dec 2026).
static func letter_ends(text: String) -> PackedInt32Array:
	if _letter == null:
		_letter = RegEx.create_from_string("(?s)\\X")
	var ends := PackedInt32Array()
	for m in _letter.search_all(text):
		ends.append(m.get_end())
	return ends


## Cuts a name to CARD_MAX letters. Indian letters are often two or three characters
## (கா, कि), so whole letters are counted and never cut in half.
static func shorten(text: String) -> String:
	var ends := letter_ends(text)
	var last := mini(ends.size(), CARD_MAX)
	while last > 0 and ends[last - 1] > KEPT_MAX:
		last -= 1
	if last == ends.size():
		return text
	return text.substr(0, ends[last - 1]) if last > 0 else ""


## The name as it will be kept: trimmed, single spaces.
static func clean(text: String) -> String:
	var parts := text.strip_edges().split(" ", false)
	return " ".join(parts)


## "" when the name is fine, or a short message saying what is wrong.
static func problem(text: String) -> String:
	var name := clean(text)
	if name.length() < MIN:
		return "Write at least %d letters." % MIN
	if name.length() > MAX:
		return "Keep it to %d letters or fewer." % MAX
	var has_letter := false
	for i in name.length():
		var c := name.unicode_at(i)
		var ch := name[i]
		if _is_letter(c):
			has_letter = true
		elif not (ch.is_valid_int() or ch in " ._-"):
			return "Use letters, numbers, spaces and . _ - only."
	if not has_letter:
		return "Put at least one letter in it."
	var low := name.to_lower()
	if low.contains("www") or low.contains("http") or low.contains(".com") or low.contains(".in"):
		return "No links in names, please."
	if is_rude(name):
		return "Pick a kinder name."
	return ""


static func is_rude(text: String) -> bool:
	var low := text.to_lower()
	var swapped := ""
	for i in low.length():
		swapped += SWAPS.get(low[i], low[i])
	# Whole words, then everything squeezed together (f.u.c.k, f u c k), then with repeated
	# letters folded (fuuuck).
	var words := swapped.replace(".", " ").replace("_", " ").replace("-", " ").split(" ", false)
	var squeezed := "".join(words)
	var folded := _fold(squeezed)
	for w in BLOCKED:
		if w in words or squeezed == w or folded == w:
			return true
		if w in WHOLE_WORD_ONLY:
			continue
		if squeezed.contains(w) or folded.contains(w):
			return true
	return false


static func _fold(s: String) -> String:
	var out := ""
	for i in s.length():
		if out.is_empty() or out[out.length() - 1] != s[i]:
			out += s[i]
	return out


## Letters of any script (not digits, spaces or marks like @ # %).
static func _is_letter(c: int) -> bool:
	var ch := char(c)
	if ch.to_lower() != ch.to_upper():
		return true            # cased scripts: Latin, Greek, Cyrillic...
	return c >= 0x0900 and c <= 0x0DFF or c >= 0x3040 and c <= 0x9FFF or c >= 0xAC00 and c <= 0xD7AF \
		or c >= 0x0600 and c <= 0x06FF   # Indian scripts, Japanese, Chinese, Korean, Arabic
