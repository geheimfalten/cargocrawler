shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Fuellung im Quader: Schnitt an einer Ebene mit Wellen, Rueckseite zeigt die Oberflaeche
uniform vec4 ebene = vec4(0.0, -1.0, 0.0, 0.0);
uniform float welle = 0.0;
uniform float schmutz = 0.0;
uniform vec3 tief : source_color = vec3(0.055, 0.33, 0.43);
uniform vec3 saum : source_color = vec3(0.58, 0.92, 0.97);
uniform vec3 dreck : source_color = vec3(0.24, 0.19, 0.09);
varying vec3 o;

void vertex() {
	o = VERTEX;
}

float hoehe(vec3 q) {
	return welle * (sin(q.x * 9.0 + TIME * 6.0) + sin(q.z * 11.0 - TIME * 5.1) + sin(q.y * 10.0 + TIME * 4.3)) * 0.33;
}

void fragment() {
	float d = dot(o, ebene.xyz) - ebene.w + hoehe(o);
	if (d < 0.0) {
		discard;
	}
	vec3 stoff = mix(tief, dreck, schmutz);
	vec3 n = NORMAL;
	float a = 0.5;
	if (!FRONT_FACING) {
		n = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(-ebene.xyz, 0.0)).xyz);
		a = 0.62;
	}
	float k = 1.0 - abs(dot(n, VIEW));
	vec3 r = reflect(-VIEW, n);
	vec3 f = stoff * 1.25 + saum * (0.12 + 0.5 * k * k) * smoothstep(-0.2, 1.0, r.y);
	f += saum * 0.9 * (1.0 - smoothstep(0.0, 0.012, d));
	ALBEDO = f;
	ALPHA = clamp(a + 0.3 * k + schmutz * 0.25, 0.0, 0.93);
}
