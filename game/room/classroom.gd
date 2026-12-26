@tool
class_name Classroom
extends Node3D
## The room around the desk. Its light and shadows are baked (blender/build_classroom.py,
## shader room_baked.gdshader). The floor has one lightmap per desk size, because the
## play desk's shadow on the floor is baked in too.

const FLOOR_LIGHTMAPS := {
	false: "res://room/lightmaps/light_floor.png",
	true: "res://room/lightmaps/light_floor_wide.png",
}

## Set to match the play desk, so the baked desk shadow on the floor fits it.
@export var wide_desk := false:
	set(v):
		wide_desk = v
		_apply_floor()


## The values last sent to the room shader (kept for tests; the server cannot be read back headless).
var light_values := {}


func _ready() -> void:
	_apply_floor()
	apply_lights()


## The room shader lights itself (see room_baked.gdshader); give it the Sun's and the
## Environment's values, so those nodes stay the one place to tune the light.
func apply_lights() -> void:
	var sun := get_node_or_null("Sun") as DirectionalLight3D
	var env_node := get_node_or_null("Environment") as WorldEnvironment
	if sun:
		var c := sun.light_color.srgb_to_linear() * sun.light_energy
		light_values[&"room_sun_dir"] = sun.global_transform.basis.z.normalized()
		light_values[&"room_sun_color"] = Vector3(c.r, c.g, c.b)
	if env_node and env_node.environment:
		var e := env_node.environment
		var a := e.ambient_light_color.srgb_to_linear() * e.ambient_light_energy
		light_values[&"room_ambient"] = Vector3(a.r, a.g, a.b)
	for k in light_values:
		RenderingServer.global_shader_parameter_set(k, light_values[k])


func _apply_floor() -> void:
	if not is_inside_tree():
		return
	var floor_mesh := find_child("floor", true, false) as MeshInstance3D
	if floor_mesh == null:
		return
	var m := floor_mesh.mesh.surface_get_material(0).duplicate() as ShaderMaterial
	m.set_shader_parameter("lightmap", load(FLOOR_LIGHTMAPS[wide_desk]))
	floor_mesh.set_surface_override_material(0, m)
