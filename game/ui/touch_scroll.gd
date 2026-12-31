class_name TouchScroll
extends ScrollContainer
## A ScrollContainer a finger can swipe from anywhere, also from on top of a button or a card.
## Those stop the touch by default, so the list under them never moves (found on the Galaxy,
## 31 Dec 2026). Everything inside passes the touch on; a swipe does not press the button.

## A finger may wobble this far (canvas pixels) and still count as a tap.
const DEADZONE := 16


func _init() -> void:
	scroll_deadzone = DEADZONE


func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node_added)
	for c in find_children("*", "Control", true, false):
		_let_through(c as Control)


func _exit_tree() -> void:
	get_tree().node_added.disconnect(_on_node_added)


func _on_node_added(n: Node) -> void:
	if n is Control and is_ancestor_of(n):
		_let_through(n as Control)


## Text fields, sliders and lists inside the list keep their own drags.
func _let_through(c: Control) -> void:
	if c.mouse_filter == Control.MOUSE_FILTER_STOP and not (c is LineEdit or c is Range or c is ScrollContainer):
		c.mouse_filter = Control.MOUSE_FILTER_PASS
