shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_never, shadows_disabled;

// Lichtbänder im Blickraum, kein Bildschirmzugriff und keine Vertexverschiebung.
uniform vec3 tiefe : source_color = vec3(0.055, 0.33, 0.43);
uniform vec3 saum : source_color = vec3(0.58, 0.92, 0.97);
uniform float deckung : hint_range(0.05, 0.8) = 0.27;
uniform float bewegung : hint_range(0.0, 0.08) = 0.024;
varying vec3 lokal;
varying float innen;

void vertex() {
	lokal = VERTEX;
	// Das hellere zweite Netz im Blasenmodell nur schwach mitzeichnen.
	innen = smoothstep(0.53, 0.67, COLOR.r);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float t = TIME * 1.24;
	vec2 welle = sin(vec2(dot(lokal,vec3(12.0,8.0,-6.0)) + t,
		dot(lokal,vec3(-7.0,11.0,8.0)) - t * 0.73));
	vec3 nw = normalize(n + vec3(welle * bewegung, 0.0));
	float k = 1.0 - clamp(dot(nw, VIEW), 0.0, 1.0);
	float fresnel = k * k * (0.34 + 0.66 * k);
	float rand = smoothstep(0.59, 0.91, k);
	vec3 r = reflect(-VIEW, nw);
	float oben = smoothstep(0.24, 0.93, r.y);
	float unten = smoothstep(0.66, 0.94, -r.y);
	vec2 band = vec2(r.x + 0.54, r.y - 0.74 - 0.35 * (r.x + 0.54));
	float glanz = (1.0 - smoothstep(0.045, 0.085, length(band * vec2(0.31,1.0)))) * smoothstep(0.02,0.2,r.z);
	float punkt = smoothstep(0.994, 0.999, dot(r, normalize(vec3(-0.2,0.78,0.59))));
	float licht = max(glanz, punkt);
	vec3 farbe = mix(tiefe, saum, 0.13 * oben + 0.19 * unten + 0.55 * fresnel);
	farbe += saum * (rand * 0.85 + unten * 0.14);
	farbe = mix(farbe, vec3(1.48,1.58,1.55), licht);
	ALBEDO = farbe;
	ALPHA = clamp(deckung + 0.49 * fresnel + 0.21 * rand + 0.62 * licht,0.0,0.98) * mix(1.0,0.09,innen);
}
