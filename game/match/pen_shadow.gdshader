shader_type spatial;
// A pen's shadow on the desk, without live shadows (they halve the frame rate on the test
// phone). The pen's own shape is flattened onto the desk top along the sun's direction,
// so the shadow is exact on the flat desk, then cut off at the desk's edges. The stencil
// darkens each pixel only once, even where the pen's parts or two pens' shadows overlap.
// It is drawn black at (1 - shade) opacity, which leaves exactly `shade` of the light, the
// same as multiplying; multiply blending doubled the frame time on the test phone.
// Back faces stay culled: flattened, the pen's top still faces up and its underside down,
// so each spot is drawn once (drawing both sides cost too much on the phone).
render_mode unshaded, depth_draw_never, world_vertex_coords, shadows_disabled, fog_disabled;
stencil_mode read, write, compare_not_equal, 1;

global uniform vec3 room_sun_dir;   // world space, toward the sun (set by Classroom)
global uniform vec4 desk_rect;      // desk centre x, z and half size x, z (set by Desk)

// Just above the desk top (y = 0), so the desk never hides it.
uniform float plane_y = 0.002;
// How much light is left in the shadow: about the ambient share of the light on the desk top.
uniform float shade : hint_range(0.0, 1.0) = 0.42;

varying vec3 flat_pos;
varying float under_desk;

void vertex() {
	vec3 travel = -normalize(room_sun_dir);
	under_desk = VERTEX.y < plane_y ? 1.0 : 0.0;
	float t = (VERTEX.y - plane_y) / max(-travel.y, 0.05);
	VERTEX += travel * max(t, 0.0);
	VERTEX.y = plane_y;
	flat_pos = VERTEX;
}

void fragment() {
	vec2 d = abs(flat_pos.xz - desk_rect.xy);
	if (under_desk > 0.5 || d.x > desk_rect.z || d.y > desk_rect.w) {
		discard;
	}
	ALBEDO = vec3(0.0);
	ALPHA = 1.0 - shade;
}
