shader_type spatial;
// Kurzes Fell aus Schichten: dasselbe Netz mehrfach uebereinander (INSTANCE_ID), jede Schicht zeigt nur noch die Haare,
// die so weit hinaufreichen. COLOR.a ist die Haarlaenge (0..1). zug, ladung und boe kommen aus fell.gd.
uniform float lagen = 10.0;
uniform float laenge = 0.013;          // m
uniform float zelle = 0.0021;          // m je Haar aus der Naehe
uniform float ladung = 0.0;            // 0..1 elektrisch aufgeladen: straeubt sich
uniform float boe = 0.0;               // Stroemung: flattert
instance uniform vec3 zug = vec3(0.0); // Auslenkung der Spitzen im Koerperteil, in Haarlaengen
instance uniform float haar = 0.0;     // Strich: 0 entlang Z, 1 entlang -Y
varying vec3 wurzel;
varying vec3 wuchs;
varying float hoehe;

void vertex() {
	hoehe = (float(INSTANCE_ID) + 1.0) / lagen;
	wurzel = VERTEX;
	wuchs = NORMAL;
	vec3 strich = haar > 0.5 ? vec3(0.0, -1.0, 0.0) : vec3(0.0, 0.0, 1.0);
	strich -= NORMAL * dot(strich, NORMAL);
	float hinein = min(dot(zug, NORMAL), 0.0);
	vec3 z = zug - NORMAL * hinein;    // nie in die Haut
	float p = dot(VERTEX, vec3(71.0, 53.0, 67.0));
	z += (strich * sin(TIME * 19.0 + p) + cross(strich, NORMAL) * sin(TIME * 23.0 + p * 1.3)) * boe * 0.5;
	z += cross(strich, NORMAL) * sin(TIME * 61.0 + p * 9.0) * ladung * ladung * 0.12;
	float steh = mix(0.55, 1.0, ladung) * (1.0 + 0.45 * max(hinein, -1.3));
	VERTEX += (NORMAL * hoehe * steh + (strich * 0.8 * (1.0 - ladung) + z) * hoehe * hoehe) * COLOR.a * laenge * (1.0 + 1.3 * ladung);
}

float zufall(vec3 c) {
	c = fract(c * vec3(0.1031, 0.1030, 0.0973));
	c += dot(c, c.yxz + 33.33);
	return fract((c.x + c.y) * c.z);
}

void fragment() {
	// Haare werden mit dem Abstand dicker, sonst waeren sie duenner als ein Bildpunkt und wuerden flimmern
	float weit = length(VERTEX);
	float g = exp2(floor(max(0.0, log2(weit / 0.75)) + 0.5));
	vec3 q = wurzel / (zelle * g);
	vec3 c = floor(q);
	vec3 n = normalize(wuchs);
	vec3 f = fract(q) - 0.5;
	f -= n * dot(f, n);
	float r = zufall(c + 17.0);
	float hoch = 0.4 + 0.6 * r;
	if (COLOR.a < 0.03 || hoehe > hoch || length(f) > mix(0.66, 0.2, hoehe / hoch)) discard;
	float r2 = zufall(c.zxy + 5.0);
	ALBEDO = pow(COLOR.rgb, vec3(2.2)) * mix(0.5, 1.08, hoehe) * (0.78 + 0.44 * r2);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
	RIM = 0.3;
	RIM_TINT = 0.6;
	// Knistern an den Spitzen
	float blitz = step(0.9965, zufall(c + floor(TIME * 17.0))) * smoothstep(0.55, 0.9, ladung) * step(0.5, hoehe);
	EMISSION = vec3(0.12, 0.5, 1.0) * blitz * 2.2;
}
