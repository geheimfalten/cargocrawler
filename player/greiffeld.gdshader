shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Hologramm einer Pfote: Ballen und vier Zehen mit hellem Rand, Bildzeilen und einer Druckwelle beim Auftreten.
// INSTANCE_CUSTOM: Staerke, Alter in s, Druck 0..1, Schicht 0 (an der Pfote) .. 1 (auf der Flaeche)
uniform vec3 farbe : source_color = vec3(0.35, 0.95, 0.88);
uniform vec3 kern : source_color = vec3(1.0, 0.86, 0.45);
varying flat vec4 q;

void vertex() {
	q = INSTANCE_CUSTOM;
}

float ei(vec2 p, vec2 m, vec2 r) {
	return (length((p - m) / r) - 1.0) * min(r.x, r.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0; // -y zeigt nach vorn
	float d = ei(p, vec2(0.0, 0.16), vec2(0.27, 0.21));
	d = min(d, ei(p, vec2(-0.33, -0.1), vec2(0.095, 0.135)));
	d = min(d, ei(p, vec2(-0.13, -0.29), vec2(0.1, 0.15)));
	d = min(d, ei(p, vec2(0.13, -0.29), vec2(0.1, 0.15)));
	d = min(d, ei(p, vec2(0.33, -0.1), vec2(0.095, 0.135)));
	float weich = 0.02 + 0.07 * q.w;
	float voll = 1.0 - smoothstep(-weich, weich, d);
	float rand = exp(-abs(d) * mix(38.0, 14.0, q.w));
	float schein = exp(-max(d, 0.0) * 7.0) * 0.16;
	float zeilen = 0.72 + 0.28 * sin(p.y * 70.0 - TIME * 9.0);
	float r = length(p);
	float welle = q.y * 2.6;
	float ring = exp(-abs(r - 0.25 - welle) * 22.0) * smoothstep(0.75, 0.1, welle);
	float a = (voll * (0.22 + 0.4 * q.z) * zeilen + rand * 0.85 + schein) + ring * 0.7;
	a *= q.x * smoothstep(1.0, 0.8, r);
	ALBEDO = mix(farbe, kern, clamp(voll * q.z * (1.0 - q.w), 0.0, 1.0)) * a;
}
