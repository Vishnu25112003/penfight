class_name Faces
extends RefCounted
## The faces a player can pick (Plan/Art/Faces.md), by id: art/faces/<id>.png, 512 square.
## Saves keep the id, so an id that is gone later simply shows the silhouette again.
## Until the lead approves the style, the two faces of the style test stand in for the set.

const PLAYERS: Array[StringName] = [&"style_test_a", &"style_test_b"]


## The picture for an id, or null (no face chosen, or no such face): Portrait then draws
## the silhouette.
static func texture(id: StringName) -> Texture2D:
	if not id in PLAYERS:
		return null
	var path := "res://art/faces/%s.png" % id
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
