shader_type spatial;
// Technische Zeichnung: ein Durchgang fuer Farbe, einer fuer Normale und Felder, einer fuer Tiefe und Kennung.
// Aufgebrochen wird im Bildpunkt. Wo man danach in einen Koerper hineinsieht, liegt die Schnittflaeche.
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform int durchgang = 0;      // 0 Farbe, 1 Normale und Feld, 2 Tiefe und Kennung
uniform int bruch = 0;          // 0 bleibt ganz, 1 Raum, 2 Huelle, 3 Gerippe
uniform bool quer = false;      // Querschnitt statt Laengsbruch
uniform float quer_z = 0.0;
uniform float ebene = 2.4;      // Schnittebene x
uniform float mitte = 32.0;     // s = mitte - z
uniform vec4 loch = vec4(4.9, 59.0, 13.0, 55.0);   // Huelle offen von, bis; Spanten geschnitten von, bis
uniform vec2 halb = vec2(8.0, 6.0);                // halbe Breite und Hoehe des Rumpfs
uniform float kennung = 1.0;
uniform vec3 farbe : source_color = vec3(1.0);
uniform float eigen = 0.0;      // Anteil der Netzfarben
uniform float feld = 0.0;       // Plattenmass, 0 = keine Fugen
uniform bool haut = false;      // Plattenfugen aus UV
varying vec3 wp;
varying vec3 wn;

float h1(float n) { return fract(sin(n * 127.1) * 43758.547); }
float zack(float t) { float i = floor(t); return mix(h1(i), h1(i + 1.0), fract(t)) * 2.0 - 1.0; }
float bruchlinie(float t) { return zack(t * 0.55) * 0.75 + zack(t * 1.7 + 40.0) * 0.34 + zack(t * 4.3 + 90.0) * 0.12; }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	float s = mitte - wp.z;
	if (quer) {
		if (wp.z < quer_z) discard;
	} else if (bruch == 1) {
		if (wp.x > ebene) discard;
	} else if (bruch == 3) {
		if (wp.x > ebene && s > loch.z && s < loch.w) discard;
	} else if (bruch == 2) {
		float m = halb.y / 6.0;
		float rand_x = mix(0.46, -0.09, smoothstep(-0.93, -0.70, wp.y / halb.y)) * halb.x + bruchlinie(s / m) * m;
		float um = (wp.y - wp.x * 0.8) / m;
		if (wp.x > rand_x && s > loch.x + bruchlinie(um + 200.0) * m && s < loch.y + bruchlinie(um + 300.0) * m) discard;
	}
	bool schnitt = !FRONT_FACING && bruch > 0;
	vec3 n = FRONT_FACING ? wn : -wn;
	vec3 c = mix(farbe, pow(COLOR.rgb, vec3(2.2)), eigen);
	if (haut) {
		float t = h1(floor(UV.x) * 3.1 + floor(UV.y) * 17.0);
		c *= t > 0.86 ? vec3(0.70, 0.76, 0.70) : vec3(0.90 + 0.14 * t);
	}
	if (durchgang == 0) {
		ALBEDO = schnitt ? vec3(0.0) : c;
		EMISSION = schnitt ? vec3(0.022, 0.034, 0.042) : c * UV.x * eigen * step(UV.x, 1.01) * 0.6;
	} else if (durchgang == 1) {
		ALBEDO = vec3(0.0);
		vec3 q = floor(wp / max(feld, 0.001) + 0.013);
		float p = haut ? h1(floor(UV.x) * 3.1 + floor(UV.y) * 17.0) : (feld > 0.0 ? h1(q.x * 3.7 + q.y * 11.3 + q.z * 29.1) : 0.0);
		vec3 o = n / (abs(n.x) + abs(n.y) + abs(n.z));
		vec2 e = o.z >= 0.0 ? o.xy : (1.0 - abs(o.yx)) * vec2(o.x >= 0.0 ? 1.0 : -1.0, o.y >= 0.0 ? 1.0 : -1.0);
		EMISSION = schnitt ? vec3(0.0) : vec3(e * 0.5 + 0.5, p);
	} else {
		ALBEDO = vec3(0.0);
		float d = clamp(-VERTEX.z / 400.0, 0.0, 0.999) * 1024.0;
		EMISSION = vec3(floor(d) / 1024.0, fract(d), (schnitt ? 2047.0 : kennung) / 2048.0);
	}
}
