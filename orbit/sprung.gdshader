shader_type canvas_item;
// Sprung: das ganze Bild wie durch geschliffenes Glas. Jede Wellenlaenge wird verschieden stark gebrochen, daher die Regenboegen.
uniform sampler2D bild : hint_screen_texture, repeat_disable, filter_linear;
uniform float kraft = 0.0;
uniform float front = 2.0;      // bis hierher ist die Welle vom Bildrand zur Mitte gelaufen
uniform float blitz = 0.0;
const int N = 9;

vec2 wuerfel(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

// Farbe einer Wellenlaenge, 0 rot bis 1 violett. Die Summe ueber alle ergibt etwa Weiss
vec3 spektrum(float x) {
	return clamp(vec3(1.5 - abs(4.0 * x - 0.4), 1.5 - abs(4.0 * x - 1.8), 1.5 - abs(4.0 * x - 3.2)), 0.0, 1.0);
}

void fragment() {
	vec2 seite = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	vec2 p = (SCREEN_UV - 0.5) * seite;
	float r = length(p);
	vec2 aus = p / max(r, 0.001);
	// Facetten: jede Zelle ist eine ebene Flaeche mit eigener Neigung
	float w = atan(p.y, p.x) / TAU + TIME * 0.012;
	vec2 z = vec2(w * 14.0, log(r + 0.05) * 3.2 - TIME * 0.55);
	vec2 zelle = floor(z), rest = fract(z);
	float nah = 9.0, zweit = 9.0;
	vec2 neigung = vec2(0.0);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y));
		vec2 k = zelle + g;
		k.x = mod(k.x, 14.0);
		vec2 h = wuerfel(k);
		float d = length(g + h - rest);
		if (d < nah) { zweit = nah; nah = d; neigung = h - 0.5; }
		else if (d < zweit) zweit = d;
	}
	float kante = 1.0 - smoothstep(0.0, 0.07, zweit - nah);
	float ort = 1.0 - clamp(r / 1.02, 0.0, 1.0);
	float an = kraft * smoothstep(0.0, 0.25, front - ort);
	float saum = exp(-pow((front - ort) * 9.0, 2.0)) * kraft; // der Lichtring selbst
	vec2 weg = (neigung * 0.16 + aus * (0.05 + 0.05 * r)) * an + aus * saum * 0.12;
	vec3 summe = vec3(0.0), gewicht = vec3(0.0);
	float streu = wuerfel(FRAGCOORD.xy).x - 0.5;
	for (int i = 0; i < N; i++) {
		float x = (float(i) + 0.5 + streu * 0.8) / float(N);
		vec3 f = spektrum(x);
		float brechung = mix(0.45, 1.75, x);  // violett wird staerker gebrochen als rot
		summe += textureLod(bild, SCREEN_UV - weg * brechung / seite, 0.0).rgb * f;
		gewicht += f;
	}
	vec3 c = summe / gewicht;
	// Kanten und Lichtring werfen selbst Farben
	float phase = r * 2.4 - TIME * 0.7 + neigung.x * 0.8;
	vec3 bogen = 0.5 + 0.5 * cos(TAU * (phase + vec3(0.0, 0.33, 0.67)));
	c += bogen * (kante * 0.28 * an * an + saum * 0.75);
	c += bogen * an * an * 0.10 * smoothstep(0.15, 0.7, r);
	vec3 weiss = mix(vec3(1.0), bogen, 0.35 * smoothstep(0.1, 0.8, r));
	COLOR = vec4(mix(c, weiss, blitz * 0.96), 1.0);
}
