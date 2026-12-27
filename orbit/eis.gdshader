shader_type spatial;
render_mode cull_disabled;
// Splitter und Bruchstuecke des Eisregens: mattes Eis wie an den Modellen (kit/eis.gdshaderinc), leuchtet schwach, damit man es
// im Mondschatten sieht. INSTANCE_CUSTOM: x = 0..1 so weit sublimiert, y Zufall, z Halbmesser des Stuecks
#include "res://kit/eis.gdshaderinc"
varying vec3 ort;
varying vec3 norm;
varying flat vec3 zustand;

void vertex() {
	ort = VERTEX;
	norm = NORMAL;
	zustand = INSTANCE_CUSTOM.xyz;
	VERTEX *= 1.0 - 0.6 * zustand.x * zustand.x;
}

void fragment() {
	vec3 n = normalize(norm);
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	float saum = 0.0;
	if (zustand.x > 0.0) { // Ecken und Kanten gehen zuerst, dazwischen frisst es Loecher
		vec3 q = ort * 2.3 + zustand.y * 7.0;
		float korn = textureLod(eis_bild, q.zy, 2.0).b * w.x + textureLod(eis_bild, q.xz, 2.0).b * w.y + textureLod(eis_bild, q.xy, 2.0).b * w.z;
		float rest = 0.38 * smoothstep(0.3, 0.8, korn) + 0.8 * (1.0 - clamp(length(ort) / max(zustand.z, 0.001), 0.0, 1.0));
		float weg = zustand.x * 0.92 - 0.03;
		if (rest < weg) discard;
		saum = 1.0 - smoothstep(0.0, 0.08, rest - weg);
	}
	vec3 kipp;
	vec3 c = mattes_eis(ort * 1.1, w, n, clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), kipp);
	c = mix(c, vec3(0.86, 0.95, 1.0), saum * 0.8); // die Fressraender bereifen
	ALBEDO = c;
	ROUGHNESS = 0.88;
	SPECULAR = 0.25;
	EMISSION = c * vec3(0.07, 0.11, 0.14) * (1.0 + 2.0 * saum);
}
