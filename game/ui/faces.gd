class_name Faces
extends RefCounted
## The faces (Plan/Art/Faces.md), by id: art/faces/<id>_<mood>.png, 512 square with a clear
## background. Players pick from PLAYERS; a rival's face has the rival's own id.
## Saves keep the id, so an id that is gone later simply shows the silhouette again.

const PLAYERS: Array[StringName] = [&"player_01", &"player_02", &"player_03", &"player_04",
	&"player_05", &"player_06", &"player_07", &"player_08", &"player_09", &"player_10",
	&"player_11", &"player_12"]
const NORMAL := &"normal"
const HAPPY := &"happy"
const UPSET := &"upset"


## The picture for an id, or null (no face chosen, or no such face): Portrait then draws
## the silhouette.
static func texture(id: StringName, mood := NORMAL) -> Texture2D:
	if not (id in PLAYERS or id in RivalData.LADDER):
		return null
	var path := "res://art/faces/%s_%s.png" % [id, mood]
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
