extends Node3D
## Root of the game. Holds the 3D classroom (added on the Classroom page)
## and opens the first screen.

const FIRST_SCREEN := &"empty_screen"


func _ready() -> void:
	App.show_screen(FIRST_SCREEN)
