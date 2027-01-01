shader_type spatial;
// Staub, Nebel, Rauch: leuchtet nicht selbst, streut das Licht der Lampen in der Naehe
render_mode blend_mix, depth_draw_never, cull_disabled, ambient_light_disabled, specular_disabled;
uniform float eigen = 0.05;     // Rest ohne Lampe
uniform float streu = 1.0;
uniform float deckel = 2.5;     // Obergrenze direkt an der Lampe

void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}

void fragment() {
	float r = length(UV - 0.5) * 2.0;
	ALPHA = COLOR.a * exp(-3.5 * r * r) * smoothstep(1.0, 0.7, r);
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * eigen;
}

void light() {
	// Gegenlicht streut am staerksten
	float gegen = max(0.0, dot(LIGHT, -VIEW));
	vec3 l = LIGHT_COLOR * ATTENUATION / PI * streu * (0.45 + 1.3 * pow(gegen, 4.0));
	float m = max(l.r, max(l.g, l.b));
	DIFFUSE_LIGHT += l * min(1.0, deckel / max(m, 0.0001));
}
