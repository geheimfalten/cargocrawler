shader_type spatial;
// Teilekatalog: schreibt statt Farbe die Lage der Flaeche und ihre Tiefe. Daraus zieht katalog_strich die Linien.
render_mode unshaded, cull_disabled, shadows_disabled;

uniform float vorn = 1.0;       // Abstand der Kamera bis zur vordersten Stelle
uniform float tiefe = 1.0;      // Durchmesser des Teils

void fragment() {
	float hell = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	vec3 n = normalize(NORMAL);
	ALBEDO = vec3(n.xy * 0.25 + 0.5 + vec2(floor(hell * 12.0 + 0.5), 0.0), clamp((-VERTEX.z - vorn) / tiefe, 0.0, 1.0));
}
