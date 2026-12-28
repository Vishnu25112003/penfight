class_name RivalData
extends Resource
## One computer rival (Plan/Solo/Rivals.md): who they are, their pen, how well they aim
## and how much risk they take, and one habit. Files in data/rivals/.

## Every rival, first to last on the ladder (data/rivals/<id>.tres). A list, because an
## exported game cannot list its own folders reliably.
const LADDER: Array[StringName] = [&"lunchbox_lata", &"sleepy_siddhu", &"monitor_meena", &"doodle_divya",
	&"backbench_babu", &"captain_karthik", &"quiz_queen_zoya", &"silent_sam", &"fast_faiz",
	&"head_girl_hema", &"champion_chitra"]

enum Habit {
	NONE,
	HARD_HITTER,     ## always flicks hard
	MIDDLE,          ## keeps their own pen near the middle of the desk
	NEAREST,         ## always goes for the closest pen
	EDGE_HUNTER,     ## goes for whichever pen is nearest an edge
	GLANCER,         ## likes catching pens at the ends, to spin them off
}

@export var id: StringName = &""
@export var display_name := ""
## One line about them, for the rival card.
@export_multiline var line := ""
@export var pen_id: StringName = &"first_bench"
## Their place on the ladder, 1 (first) to 11 (last).
@export_range(1, 11) var rank := 1
## How far their aim wanders, in degrees (one standard deviation).
@export_range(0.0, 20.0, 0.1) var aim_error := 6.0
## How far their pull wanders, as a fraction (one standard deviation).
@export_range(0.0, 0.5, 0.01) var pull_error := 0.12
## 0 = wild (does not mind falling off), 1 = careful.
@export_range(0.0, 1.0, 0.05) var risk := 0.5
## How many shots they think about (more = better choices).
@export_range(4, 200) var considered := 30
@export var habit := Habit.NONE
## Points for beating them (Solo Championship).
@export var points := 10


static func load_rival(rival_id: StringName) -> RivalData:
	return load("res://data/rivals/%s.tres" % rival_id) as RivalData
