shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, ambient_light_disabled, depth_draw_never;
// Sonnenscheibe mit Hof, immer zur Kamera gedreht. kern: Anteil der Scheibe am Bild
uniform vec3 farbe : source_color = vec3(1.0);
uniform float kern = 0.1;
uniform float hell = 1.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float scheibe = 1.0 - smoothstep(kern * 0.92, kern * 1.05, r);
	float hof = pow(clamp(1.0 - r, 0.0, 1.0), 2.0) * kern / max(r, kern) ;
	ALBEDO = farbe * hell * (scheibe * 14.0 + hof * 1.3);
	ALPHA = clamp(scheibe + hof, 0.0, 1.0) * (1.0 - smoothstep(0.85, 1.0, r));
}
