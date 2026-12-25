shader_type spatial;
// Triebwerksstrahl: eine Huelle um die Strahlachse (-Z), Form und Helligkeit aus Druck und Schub.
// druck 0 = Vakuum: weitet sich stark auf, blass, heller Kern an der Muendung, kein Rauch.
// druck 1 = dichte Luft: schmal, dicht, Stossknoten (Mach-Scheiben), unruhiger Rand.
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float schub = 1.0;
uniform float druck = 0.0;
uniform float zuend = 1.0;
uniform float blitz = 0.0;
uniform float laenge = 1.0;
uniform float radius = 0.05;
uniform float rauheit = 1.0;
uniform float helligkeit = 1.0;
uniform float samen = 0.0;
uniform vec3 kern_farbe : source_color = vec3(0.85, 0.95, 1.0);
uniform vec3 rand_farbe : source_color = vec3(0.35, 0.65, 1.0);

varying float vu;
varying float vf;

float reichweite() {
	return laenge * mix(1.7, 1.0, druck) * (0.3 + 0.7 * clamp(schub, 0.0, 1.3));
}

// Radius am Ort u (0 Duese, 1 Strahlende), in Metern
float prof(float u, float len) {
	float vac = 1.0 + 5.5 * pow(u, 0.72) * (0.55 + 0.45 * min(schub, 1.0));
	float knoten = 0.5 + 0.5 * cos(u * 5.0 * 6.2831853 - 0.6);
	float atm = 1.0 - 0.5 * u + 0.16 * knoten * (1.0 - u);
	return radius * mix(vac, atm, druck);
}

float rausch(vec3 p) {
	return 0.5 + 0.28 * sin(p.x * 3.1 + sin(p.z * 1.7 + p.y * 2.3) * 2.0) + 0.22 * sin(p.y * 4.3 - p.z * 2.9 + p.x * 1.3);
}

void vertex() {
	float len = reichweite();
	float u = UV.x;
	float a = UV.y * 6.2831853;
	float r = prof(u, len);
	float wirbel = sin(a * 3.0 + TIME * 9.0 + samen) * sin(a * 5.0 - u * 21.0 + TIME * 13.0);
	r *= 1.0 + 0.14 * druck * rauheit * u * wirbel;
	float s = (prof(min(u + 0.03, 1.0), len) - prof(u, len)) / max(0.03 * len, 1e-4);
	VERTEX = vec3(r * cos(a), r * sin(a), -u * len);
	NORMAL = normalize(vec3(cos(a), sin(a), s));
	vu = u;
	vf = a;
}

void fragment() {
	float u = vu;
	float len = reichweite();
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float strahl = pow(f, 1.3);
	vec3 pn = vec3(cos(vf) * 2.0, sin(vf) * 2.0, u * 7.0 - TIME * (10.0 + 12.0 * druck) * schub + samen);
	float n = rausch(pn);

	// Vakuum: duenn, weit, Kern an der Muendung
	float dv = exp(-2.6 * u) * 0.42 / (1.0 + 3.0 * u);
	float kv = exp(-u * 22.0) * 2.2;
	float iv = (dv * (0.75 + 0.5 * n) + kv * strahl) * strahl;
	vec3 cv = mix(rand_farbe, kern_farbe, clamp(kv * 0.5 + (1.0 - u) * 0.2, 0.0, 1.0));

	// Atmosphaere: dicht, Stossknoten auf der Achse, zerfranster Rand
	float da = pow(max(1.0 - u, 0.0), 0.7);
	float kn = pow(0.5 + 0.5 * cos(u * 5.0 * 6.2831853 - 0.6 + 0.8 * (n - 0.5)), 5.0) * (1.0 - u * 0.8);
	float rand = smoothstep(0.08, 0.7, f + (n - 0.5) * 0.7 * u * rauheit);
	float ia = (da * 0.62 * rand + kn * 1.25 * smoothstep(0.55, 1.0, f)) * (0.7 + 0.6 * n);
	vec3 ca = mix(rand_farbe * vec3(1.35, 0.95, 0.7), kern_farbe, clamp(strahl * strahl + kn, 0.0, 1.0));

	float i = mix(iv, ia, druck);
	vec3 c = mix(cv, ca, druck);
	// Abkuehlen beim Abschalten: Strahl wird rot und matt
	c = mix(vec3(1.0, 0.32, 0.08), c, smoothstep(0.08, 0.55, schub));
	i *= smoothstep(0.0, 0.5, schub) * 0.8 + 0.2 * min(schub, 1.0);
	// Zuendfront und Zuendblitz
	float front = smoothstep(zuend, zuend - 0.18, u);
	i *= front;
	i += blitz * exp(-u * 7.0) * strahl * 2.0;
	float kante = smoothstep(0.0, 0.05, u) * smoothstep(1.0, 0.7, u);
	ALBEDO = c * i * helligkeit * kante;
	ALPHA = 1.0;
}
