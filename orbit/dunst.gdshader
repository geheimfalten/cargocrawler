shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;
// Dunst vom sublimierenden Eis: weiche Schwaden, zur Kamera gedreht. INSTANCE_CUSTOM: x Alter 0..1, y Zufall, z Dichte
uniform sampler2D grunge : repeat_enable, filter_linear_mipmap;
varying flat vec3 zustand;

void vertex() {
	zustand = INSTANCE_CUSTOM.xyz;
	float g = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * g, INV_VIEW_MATRIX[1] * g, INV_VIEW_MATRIX[2] * g, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float rund = smoothstep(1.0, 0.1, length(p));
	float fetzen = textureLod(grunge, UV * 0.35 + zustand.y * 5.0, 2.0).r;
	ALBEDO = vec3(0.78, 0.9, 1.0);
	ALPHA = rund * smoothstep(0.15 + 0.35 * zustand.x, 0.75, fetzen + 0.25 * rund) * zustand.z * (1.0 - zustand.x) * smoothstep(0.0, 0.12, zustand.x);
}
