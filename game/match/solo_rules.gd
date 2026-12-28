class_name SoloRules
extends Resource
## The Solo Championship's numbers, all in one file (data/solo/solo_rules.tres): the
## points each rival pays, what a loss costs, and how title defences pay.

## Points for beating each rival, by id (RivalData.LADDER order).
@export var win_points := {}
## A loss costs this share of what a win would pay (rounded up).
@export_range(0.0, 1.0, 0.05) var loss_share := 0.5
## A title defence pays this share of the challenger's points.
@export_range(0.0, 2.0, 0.05) var defence_share := 0.5
## Champions are challenged by the rivals from this place on the ladder (1 = first).
@export_range(1, 11) var challengers_from := 6

const PATH := "res://data/solo/solo_rules.tres"


static func get_rules() -> SoloRules:
	return load(PATH) as SoloRules


func points_for(rival_id: StringName, defence := false) -> int:
	var p := int(win_points.get(rival_id, 0))
	return roundi(p * defence_share) if defence else p


func loss_for(rival_id: StringName, defence := false) -> int:
	return ceili(points_for(rival_id, defence) * loss_share)


func challengers() -> Array[StringName]:
	return RivalData.LADDER.slice(challengers_from - 1)
