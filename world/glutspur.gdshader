shader_type spatial;
// Abkuehlende Schnittspur. COLOR.r: Hitze 1 bis 0, UV.x: quer -1..1
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

void vertex() {
	// zur Kamera gezogen: die sichtbare Wand liegt oft etwas vor der Kollisionsflaeche
	POSITION = PROJECTION_MATRIX * vec4((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * 0.98, 1.0);
}

void fragment() {
	float h = COLOR.r;
	float x = UV.x * mix(3.4, 1.8, h);
	float q = exp(-x * x);
	vec3 c = mix(vec3(0.55, 0.03, 0.004), vec3(1.0, 0.24, 0.03), smoothstep(0.08, 0.45, h));
	c = mix(c, vec3(1.0, 0.82, 0.55), smoothstep(0.5, 1.0, h));
	ALBEDO = c * q * h * mix(1.2, 15.0, pow(h, 4.0));
}
