shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
// Flamme in Mikroschwerkraft: eine ruhige, hohle Kugel. Es brennt nur die duenne Schale, in der Treibstoffdampf auf Luft trifft.
instance uniform float staerke = 0.5;   // 0 glimmt, 1 brennt gut
instance uniform float waerme = 0.0;    // 0 blau und russfrei, 1 gelb im Luftzug
instance uniform vec3 zug = vec3(0.0);  // dorthin zieht der Luftstrom die Flamme, im Koerper der Kugel
instance uniform float samen = 0.0;
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;

varying vec3 lokal;

void vertex() {
	vec3 n = normalize(VERTEX);
	vec3 hin = normalize(zug + vec3(1e-5));
	float mit = dot(n, hin);
	float lang = min(length(zug), 1.0);
	// in Zugrichtung laenger und spitzer, entgegen eng am Tropfen
	float vorn = max(mit, 0.0);
	vec3 quer = n - hin * mit;
	VERTEX = quer * (1.0 - lang * (0.18 + 0.45 * vorn)) + hin * mit * (1.0 - 0.35 * lang * step(mit, 0.0)) + hin * vorn * vorn * lang * 1.5;
	float welle = sin(TIME * mix(1.3, 7.0, waerme) + samen * 9.0 + n.y * 2.6) * sin(TIME * mix(0.9, 5.0, waerme) + samen * 5.0 + n.x * 2.2);
	VERTEX *= 1.0 + welle * mix(0.03, 0.08, waerme);
	// im Luftzug franst sie nach hinten aus
	float f = textureLod(rauschen, vec2(n.x + n.z, mit) * 0.22 + vec2(samen, -TIME * 0.7), 1.0).r - 0.5;
	VERTEX += (n * 0.5 + hin) * f * vorn * lang * waerme * 1.1;
	lokal = vec3(mit, n.x, n.y + n.z);
}

void fragment() {
	float auf = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float schale = pow(1.0 - auf, 2.0) * smoothstep(0.0, 0.25, auf);
	vec3 blau = vec3(0.10, 0.34, 1.0);
	// am Tropfen bleibt sie auch im Luftzug blau, Russ glueht erst weiter hinten
	float spitze = smoothstep(-0.7, 0.35, lokal.x);
	vec2 u = vec2(lokal.y + lokal.z * 0.6, lokal.x * 0.8) * 0.34 + vec2(samen, -TIME * 0.75);
	float n1 = texture(rauschen, u).r;
	float n2 = texture(rauschen, u * 2.1 + n1 * 0.3).r;
	float zungen = smoothstep(0.28 + 0.34 * clamp(lokal.x, 0.0, 1.0), 0.75, n1 * 0.6 + n2 * 0.5) * 1.9;
	vec3 gelb = mix(vec3(1.0, 0.16, 0.02), vec3(1.0, 0.5, 0.09), auf * zungen * 0.6);
	float w = sqrt(waerme) * spitze;
	float ruhig = schale * 2.4 + 0.045;
	float russig = (schale * 0.55 + pow(auf, 1.6) * 0.75 * zungen) * smoothstep(0.0, 0.35, auf);
	ALBEDO = mix(blau * ruhig, gelb * russig * 2.4, w) * mix(0.3, 1.15, staerke);
}
