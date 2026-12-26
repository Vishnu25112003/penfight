@tool
extends EditorScenePostImport
## Runs when classroom.glb is imported. The glTF occlusion map was baked on the second
## UV set, so point every material's AO at UV2 and let it darken a little direct light too.

func _post_import(scene: Node) -> Object:
	var fixed := 0
	for n in scene.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(i) as StandardMaterial3D
			if m and m.ao_enabled:
				m.ao_on_uv2 = true
				m.ao_light_affect = 0.35
				fixed += 1
		mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	print("classroom import: AO on UV2 for %d surfaces" % fixed)
	return scene
