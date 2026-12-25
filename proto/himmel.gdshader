shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, ambient_light_disabled;
// Himmelskoerper: Farbe aus dem Modell, Licht nur von der Sonne, duenner Dunst am Rand, Ringschatten auf dem Planeten.
uniform vec3 sonne = vec3(0.0, 1.0, 0.0);      // Richtung zur Sonne, Welt
uniform vec3 farbe : source_color = vec3(1.0);
uniform vec4 luft : source_color = vec4(0.0);  // a: Staerke
uniform float glut = 0.0;                      // orange Stellen leuchten nachts
uniform float hell = 1.0;
uniform vec3 ring_n = vec3(0.0);               // Achse des Rings, null: keiner
uniform vec3 mitte = vec3(0.0);
uniform float radius = 1.0;
uniform sampler2D korn : repeat_enable, filter_linear_mipmap, hint_default_white;
varying vec3 wn;
varying vec3 wp;
varying vec3 op;

void vertex() {
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	op = VERTEX;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec3 rund = normalize(wp - mitte);
	vec3 base = pow(COLOR.rgb, vec3(2.2));
	vec3 g = texture(korn, op.xy * 1.7 + op.z).rgb * 0.5 + texture(korn, op.zy * 4.3 + op.x).rgb * 0.5;
	base *= 0.78 + 0.44 * g.b;
	float lam = dot(n, sonne);
	float tag = smoothstep(-0.05, 0.35, lam) * max(lam * 0.85 + 0.15, 0.0);
	if (dot(ring_n, ring_n) > 0.5) { // Schatten des Rings
		float s = dot(sonne, ring_n);
		float t = -dot(wp - mitte, ring_n) / (abs(s) < 0.02 ? 0.02 * sign(s + 1e-4) : s);
		if (t > 0.0) {
			float r = length(wp + sonne * t - mitte) / radius;
			tag *= 1.0 - 0.6 * smoothstep(1.35, 1.45, r) * (1.0 - smoothstep(2.2, 2.3, r)) * (0.6 + 0.4 * sin(r * 40.0));
		}
	}
	vec3 c = base * farbe * tag * 1.5 * hell + base * 0.006;
	float feuer = smoothstep(0.45, 0.9, COLOR.r) * (1.0 - smoothstep(0.25, 0.5, COLOR.b)) * smoothstep(0.25, 0.5, COLOR.r - COLOR.g) * glut;
	c += vec3(1.0, 0.32, 0.06) * feuer * 0.6;
	float rand = pow(1.0 - clamp(dot(rund, v), 0.0, 1.0), 3.5);
	float dunst = smoothstep(-0.25, 0.4, dot(rund, sonne));
	float gegen = pow(clamp(dot(-v, sonne), 0.0, 1.0), 12.0); // Sonne dahinter: der Rand glueht
	c += luft.rgb * luft.a * (rand * dunst * 0.9 + rand * gegen * 3.5) * farbe * hell;
	ALBEDO = c;
}
