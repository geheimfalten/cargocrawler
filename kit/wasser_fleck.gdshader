shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// weicher Fleck je Teilchen, addiert: Dichte, Tiefe, Frost
uniform float nah = 0.0;
uniform float spanne = 1.0;
varying float mitte;
varying float radius;
varying float kalt;

void vertex() {
	radius = length(MODEL_MATRIX[0].xyz);
	vec3 o = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	mitte = -o.z;
	kalt = INSTANCE_CUSTOM.r;
	// Streckung laengs der Bewegung: Faeden statt Kugeln
	vec2 v = (VIEW_MATRIX * vec4(INSTANCE_CUSTOM.gba, 0.0)).xy;
	float tempo = length(v);
	vec2 d = tempo > 0.02 ? v / tempo : vec2(1.0, 0.0);
	float lang = 1.0 + min(tempo * 0.55, 1.6);
	vec2 q = VERTEX.xy * vec2(lang, 1.0 / sqrt(lang)) * radius;
	POSITION = PROJECTION_MATRIX * vec4(o + vec3(d * q.x + vec2(-d.y, d.x) * q.y, 0.0), 1.0);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = dot(q, q);
	if (d >= 1.0) {
		discard;
	}
	float w = (1.0 - d) * (1.0 - d);
	float t = clamp((mitte - sqrt(1.0 - d) * radius * 0.62 - nah) / spanne, 0.0, 1.0);
	// vordere Teilchen bestimmen die Tiefe
	float vorn = exp(-t * spanne * 5.0);
	w *= mix(0.2, 1.0, vorn);
	ALBEDO = vec3(w, w * t, w * kalt);
}
