// Mattes, stilisiertes Eis: Schollen mit eigener Neigung, dunkle Risse, koerniger Reif. Kein Glanz, keine Durchsicht.
// Benutzt von kit/surface.gdshader und orbit/eis.gdshader, Textur aus tools/eistextur.py
uniform sampler2D eis_bild : repeat_enable, filter_linear_mipmap_anisotropic, hint_default_white; // RG Neigung, B Ton

// q: Ort im Netz in Kacheln, w: Gewichte der drei Ebenen, n: Normale im Netz. Neigung kommt in kipp zurueck (Netzkoordinaten)
vec3 mattes_eis(vec3 q, vec3 w, vec3 n, float blick, out vec3 kipp) {
	vec3 a = texture(eis_bild, q.zy).rgb;
	vec3 b = texture(eis_bild, q.xz).rgb;
	vec3 c = texture(eis_bild, q.xy).rgb;
	kipp = vec3(0.0, a.g - 0.5, a.r - 0.5) * w.x + vec3(b.r - 0.5, 0.0, b.g - 0.5) * w.y + vec3(c.r - 0.5, c.g - 0.5, 0.0) * w.z;
	kipp -= n * dot(kipp, n);
	float ton = a.b * w.x + b.b * w.y + c.b * w.z;
	vec3 farbe = mix(vec3(0.025, 0.13, 0.22), vec3(0.13, 0.34, 0.47), smoothstep(0.12, 0.5, ton));
	farbe = mix(farbe, vec3(0.60, 0.76, 0.83), smoothstep(0.5, 0.92, ton));
	return mix(farbe, vec3(0.48, 0.66, 0.75), pow(1.0 - blick, 3.0) * 0.45); // zum Rand hin milchig
}

// Grosse Koerper: Schollen von mehreren Metern, aus der Naehe kommt die feine Lage dazu. So sieht man keine Kachel.
vec3 grosses_eis(vec3 p, vec3 w, vec3 n, float blick, float weit, out vec3 kipp) {
	vec3 k2;
	vec3 grob = mattes_eis(p * 0.063 + 0.37, w, n, blick, kipp);
	vec3 fein = mattes_eis(p * 0.41, w, n, blick, k2);
	float nah = 1.0 - smoothstep(6.0, 32.0, weit);
	kipp += k2 * 0.7 * nah;
	return grob * mix(vec3(1.0), 0.45 + fein * 1.15, 0.8 * nah);
}
