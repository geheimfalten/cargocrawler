shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, ambient_light_disabled, depth_draw_never;
// Staub in einem Wuerfel um die Kamera. Er zieht mit der Stroemung, bei Tempo werden aus Punkten Striche.
uniform vec3 trieb = vec3(0.0);      // zurueckgelegter Weg des Staubs
uniform vec3 rel = vec3(0.0);        // Tempo gegenueber der Kamera, m/s
uniform vec3 sonne = vec3(0.0, 1.0, 0.0);
uniform vec3 farbe : source_color = vec3(1.0);
uniform float licht = 1.0;           // 0 im Schatten des Planeten
uniform float weite = 34.0;
uniform mat4 kiste;                  // Welt -> Rumpf, in dem kein Staub schwebt
uniform vec3 kiste_halb = vec3(0.0);
varying float a;
varying float gegen;

void vertex() {
	vec3 q = INSTANCE_CUSTOM.xyz * weite + trieb - CAMERA_POSITION_WORLD;
	vec3 p = mod(q, weite) - weite * 0.5;
	float d = length(p);
	vec3 w = p / max(d, 0.001);
	float v = length(rel);
	vec3 zug = v > 0.02 ? rel / v : vec3(0.0, 1.0, 0.0);
	vec3 quer = normalize(cross(zug, w) + vec3(1e-4));
	float dick = 0.0022 + INSTANCE_CUSTOM.w * 0.006 + d * 0.0004;
	float lang = dick + min(v * 0.05, 5.0);
	vec3 welt = CAMERA_POSITION_WORLD + p + quer * VERTEX.x * dick * 2.0 + zug * VERTEX.y * lang * 2.0;
	VERTEX = (VIEW_MATRIX * vec4(welt, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	a = smoothstep(0.7, 2.2, d) * (1.0 - smoothstep(weite * 0.34, weite * 0.5, d)) * (0.35 + 0.65 * INSTANCE_CUSTOM.w) * (1.0 + min(v * 0.02, 1.5));
	vec3 im = (kiste * vec4(CAMERA_POSITION_WORLD + p, 1.0)).xyz;
	if (kiste_halb.x > 0.0 && all(lessThan(abs(im), kiste_halb))) {
		a = 0.0;
	}
	gegen = pow(clamp(dot(w, sonne), 0.0, 1.0), 6.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = clamp(1.0 - dot(p, p), 0.0, 1.0);
	ALBEDO = farbe * (licht * (0.22 + gegen * 3.0) + 0.02);
	ALPHA = a * r;
}
