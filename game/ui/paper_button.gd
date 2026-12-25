@tool
class_name PaperButton
extends Button
## A themed button with the right look and a press motion.
## MAIN: red block (tilted slightly). SECOND: blue double outline. SMALL: light box.

enum Kind { MAIN, SECOND, SMALL }

@export var kind := Kind.MAIN:
	set(value):
		kind = value
		_apply()


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size.y = maxf(custom_minimum_size.y, 136.0)   # 48 dp is about 133 canvas px on a 390-wide phone
	_apply()
	if not Engine.is_editor_hint():
		button_down.connect(func() -> void: Motion.press(self))


func _apply() -> void:
	match kind:
		Kind.MAIN:
			theme_type_variation = &"MainButton"
		Kind.SECOND:
			theme_type_variation = &"SecondButton"
		Kind.SMALL:
			theme_type_variation = &""
	if is_inside_tree():
		Motion.tilt(self, -0.6 if kind == Kind.MAIN else 0.0)
