shader_type spatial;
// Room surfaces with baked light. The sun's shadow and the ambient occlusion were
// baked in Blender (blender/build_classroom.py) into a lightmap on UV2:
//   red   = ambient occlusion, used for the fill light
//   green = sun: 1 where the sun reaches, 0 in shadow
// The room is unshaded and lights itself: sun x angle x baked shadow, plus ambient x
// occlusion. Skipping the engine's light loop saves about 1 ms a frame on the test
// phone (8.2 ms GPU against 9.3 ms with light()). Classroom (classroom.gd) copies
// the Sun's direction and colour and the Environment's ambient into the globals below.
render_mode unshaded;

global uniform vec3 room_sun_dir;      // world space, pointing toward the sun
global uniform vec3 room_sun_color;    // linear colour x energy
global uniform vec3 room_ambient;      // linear colour x energy

uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool use_albedo_texture = false;
uniform float roughness : hint_range(0.0, 1.0) = 0.8;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D lightmap : hint_default_white, filter_linear_mipmap;
// Light the surface gives off by itself (the window panes).
uniform vec4 emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	vec3 albedo = albedo_color.rgb;
	if (use_albedo_texture) {
		albedo *= texture(albedo_texture, UV).rgb;
	}
	vec3 baked = texture(lightmap, UV2).rgb;
	float sun_lit = baked.g;
	vec3 to_sun = normalize((VIEW_MATRIX * vec4(room_sun_dir, 0.0)).xyz);
	float ndl = clamp(dot(NORMAL, to_sun), 0.0, 1.0);
	// Metal reflects little diffuse light; keep a bit so the dark frames are not black.
	vec3 diffuse = albedo * (1.0 - 0.7 * metallic);
	vec3 lit = room_ambient * baked.r + room_sun_color * ndl * sun_lit;
	// A soft highlight, so the floor and the board still catch the sun a little.
	vec3 h = normalize(to_sun + VIEW);
	float shine = exp2(10.0 * (1.0 - roughness) + 1.0);
	float spec = pow(clamp(dot(NORMAL, h), 0.0, 1.0), shine) * (shine + 2.0) / 8.0;
	ALBEDO = diffuse * lit + room_sun_color * spec * ndl * sun_lit * 0.04 + emission.rgb;
}
