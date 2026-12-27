shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled;
// Wo eine Stichflamme auf eine Flaeche trifft, laeuft das Feuer flach nach allen Seiten und rollt sich dabei ein.
// Mehrere Blaetter uebereinander: hoehe 0 liegt an der Wand und ist dicht, 1 ist das oberste und besteht nur aus Kringeln.
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;
uniform float rand[16];                 // so weit reicht es je Richtung, m
uniform float hoehe = 0.0;
uniform float kraft = 1.0;
uniform float samen = 0.0;
uniform vec2 zug = vec2(0.0);           // schraeger Aufprall: es laeuft in Strahlrichtung weiter
varying vec2 p;

float reicht(vec2 v) {
	float w = (atan(v.y, v.x) / TAU + 1.0) * 16.0;
	int i = int(floor(w));
	return mix(rand[i % 16], rand[(i + 1) % 16], smoothstep(0.0, 1.0, fract(w)));
}

void vertex() {
	p = VERTEX.xz;
	float r = length(p);
	float n = textureLod(rauschen, p * 0.2 + vec2(TIME * 0.09, -TIME * 0.06) + samen, 1.0).r;
	float am_rand = smoothstep(0.1, 0.9, r / max(reicht(p), 0.05));
	VERTEX.y += (0.05 + hoehe * 0.5 * am_rand) * (0.1 + n * 1.7);
}

// scharfe, eingerollte Faeden: der Kamm eines verbogenen Rauschens
float kringel(vec2 u, float t) {
	vec2 w = vec2(texture(rauschen, u * 0.8 + vec2(t * 0.05, 0.3)).r, texture(rauschen, u * 0.8 + vec2(0.7, -t * 0.04)).r) - 0.5;
	float n = texture(rauschen, u + w * 0.42).r;
	float kamm = 1.0 - abs(n * 2.0 - 1.0);
	return kamm;
}

void fragment() {
	float r = length(p);
	vec2 hin = p / max(r, 0.01);
	float weit = reicht(p);
	if (r > weit * 1.5) {
		discard;
	}
	float t = TIME + samen * 11.0;
	// nach aussen fliessen: zwei versetzte Phasen, damit es nie springt
	float f1 = fract(t * 1.1);
	float f2 = fract(t * 1.1 + 0.5);
	vec2 lauf = (hin * smoothstep(0.0, 0.5, r) * 0.75 + zug * 0.4) * 0.17;
	vec2 u = p * mix(0.17, 0.27, hoehe) + samen + hoehe * 0.37;
	float k1 = kringel(u - lauf * (f1 - 0.5), t);
	float k2 = kringel(u + 0.41 - lauf * (f2 - 0.5), t);
	float g = mix(k1, k2, abs(f1 * 2.0 - 1.0));
	float aus = r / max(weit, 0.05);
	float grob = texture(rauschen, u * 0.5 + vec2(t * 0.05, -t * 0.07)).r;
	float da = 1.0 - smoothstep(0.7, 1.1, aus + (grob - 0.5) * 0.9);
	float mitte = 1.0 - smoothstep(0.0, 0.55, aus);
	float faden = smoothstep(mix(0.5, 0.74, hoehe), 0.98, g);
	float voll = smoothstep(0.1, 0.9, g) * (1.0 - hoehe * 0.8);
	float k = (faden * 1.05 + voll * 0.5 + mitte * mitte * 0.9) * da * kraft;
	float heiss = clamp(k * 0.7 + mitte * 0.65 - aus * 0.4, 0.0, 1.0);
	vec3 farbe = mix(vec3(0.95, 0.09, 0.01), vec3(1.0, 0.36, 0.06), smoothstep(0.05, 0.5, heiss));
	farbe = mix(farbe, vec3(1.0, 0.74, 0.36), smoothstep(0.45, 1.0, heiss));
	float flach = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = farbe * k * mix(0.9, 5.0, heiss * heiss) * smoothstep(0.02, 0.3, flach);
	ALPHA = clamp(voll * 0.5 + (1.0 - hoehe) * 0.45 + faden * 0.3, 0.0, 0.8) * (1.0 - 0.85 * mitte) * da * kraft * smoothstep(0.02, 0.3, flach); // Rauch und Glut decken, sonst waescht eine helle Wand das Feuer aus
}
