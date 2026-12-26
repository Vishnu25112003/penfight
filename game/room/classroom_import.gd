@tool
extends EditorScenePostImport
## Runs when classroom.glb is imported. Gives every room surface the baked-light shader
## (room_baked.gdshader) with its lightmap from room/lightmaps/, and stops the room from
## casting live shadows: its shadows are baked. Only the pens cast live shadows.

const SHADER := preload("res://room/room_baked.gdshader")
const LIGHTMAPS := {
	&"floor": "res://room/lightmaps/light_floor.png",
	&"wall": "res://room/lightmaps/light_wall.png",
	&"room_walls": "res://room/lightmaps/light_sides.png",
}
const PROPS_LIGHTMAP := "res://room/lightmaps/light_props.png"


func _post_import(scene: Node) -> Object:
	var count := 0
	for n in scene.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		var lightmap: Texture2D = load(LIGHTMAPS.get(mi.name, PROPS_LIGHTMAP))
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
			mi.mesh.surface_set_material(i, baked_material(src, lightmap))
			count += 1
	print("classroom import: baked light on %d surfaces" % count)
	return scene


static func baked_material(src: BaseMaterial3D, lightmap: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.resource_name = src.resource_name if src else "room"
	if src:
		m.set_shader_parameter("albedo_color", src.albedo_color)
		m.set_shader_parameter("use_albedo_texture", src.albedo_texture != null)
		if src.albedo_texture:
			m.set_shader_parameter("albedo_texture", src.albedo_texture)
		m.set_shader_parameter("roughness", src.roughness)
		m.set_shader_parameter("metallic", src.metallic)
		if src.emission_enabled:
			var e := src.emission * src.emission_energy_multiplier
			m.set_shader_parameter("emission", Color(e.r, e.g, e.b))
	m.set_shader_parameter("lightmap", lightmap)
	return m
