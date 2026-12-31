class_name PenData
extends Resource
## One pen's size, shape and physics. One .tres per pen in res://data/pens/.
## Units: 1 unit = 10 cm. The pen's long axis is local X; the cap end is +X.

enum Shape { CAPSULE, TRIANGLE, BIG_CAP }

@export var id: StringName = &""
@export var display_name: String = ""
## Type shown in the plan: Standard, Slim, Rubber grip, Big cap, Gel, Metal, Triangle.
@export var kind: String = ""

@export_group("Shape")
@export var shape: Shape = Shape.CAPSULE
@export var length: float = 1.5
## Barrel radius. For TRIANGLE this is the radius of the circle through the corners.
@export var radius: float = 0.05
## BIG_CAP only.
@export var cap_radius: float = 0.08
@export var cap_length: float = 0.35

@export_group("Physics")
@export_range(0.3, 3.0, 0.01) var mass: float = 1.0
@export_range(0.0, 1.0, 0.01) var friction: float = 0.35
@export_range(0.0, 1.0, 0.01) var bounce: float = 0.2
## Balance point as a fraction of the length from the middle. +0.25 = a quarter
## of the length towards the cap end.
@export_range(-0.45, 0.45, 0.01) var balance: float = 0.0
@export_range(0.0, 10.0, 0.01) var linear_damp: float = 0.5
@export_range(0.0, 20.0, 0.01) var angular_damp: float = 1.0
## Slows spin around the pen's own long axis only (rolling). Stands in for the
## clip and the small bumps that stop a real pen rolling, which the engine lacks.
@export_range(0.0, 60.0, 0.1) var roll_damp: float = 20.0



## The three bars on Pen Picker, 0 to 1. The ends of the scales leave room for pens lighter,
## heavier or more slippery than today's. Slide is what a flick gives: the push grows with
## the square root of the mass (PenPhysics), so the way slid goes with 1 / (mass x friction).
func weight_bar() -> float:
	return clampf(inverse_lerp(0.5, 1.8, mass), 0.05, 1.0)


func grip_bar() -> float:
	return clampf(inverse_lerp(0.15, 0.6, friction), 0.05, 1.0)


func slide_bar() -> float:
	return clampf(log(1.0 / maxf(mass * friction, 0.01) / 1.4) / log(6.0 / 1.4), 0.05, 1.0)


@export_group("Look")
## The pen's model from blender/build_pens.py (res://art/pens/<id>.glb). Without one,
## the pen is drawn with plain placeholder shapes in body_color and cap_color.
@export var model: PackedScene
## Picture for menus (res://art/pens/<id>_icon.png).
@export var icon: Texture2D
@export var body_color: Color = Color.WHITE
@export var cap_color: Color = Color(0.15, 0.3, 0.8)
