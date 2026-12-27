shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, world_vertex_coords;
// Querschnitt durch eine Stichflamme. Nur zu sehen, wenn man in den Strahl hineinblickt, dort zeigt das Blatt nichts mehr.
uniform sampler2D rauschen : repeat_enable, filter_linear_mipmap;
instance uniform float groesse = 0.4;
instance uniform float kraft = 1.0;
instance uniform float heiss = 0.5;
instance uniform float samen = 0.0;
varying vec2 p;
varying float gerade;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 blick = normalize(CAMERA_POSITION_WORLD - o);
	gerade = smoothstep(0.72, 0.97, abs(dot(blick, normalize(MODEL_MATRIX[1].xyz))));
	vec3 x = normalize(cross(blick, vec3(0.13, 0.98, 0.09)));
	p = vec2(UV.x - 0.5, 0.5 - UV.y) * 2.0;
	VERTEX = o + (x * p.x + cross(x, blick) * p.y) * groesse * 1.5;
	NORMAL = blick;
}

void fragment() {
	float r = length(p);
	float t = TIME * 0.7 + samen * 9.0;
	float a = texture(rauschen, p * 0.3 + vec2(t * 0.45, -t * 0.3) + samen).r;
	float b = texture(rauschen, p * 0.55 - vec2(t * 0.35, -t * 0.55) + a * 0.4).r;
	float k = smoothstep(0.0, 0.6, 0.95 - r - (a * 0.55 + b * 0.5 - 0.3)) * kraft * gerade;
	float h = clamp(k * (0.4 + heiss) - r * 0.35, 0.0, 1.0);
	vec3 farbe = mix(vec3(1.0, 0.14, 0.015), vec3(1.0, 0.5, 0.1), smoothstep(0.0, 0.45, h));
	farbe = mix(farbe, vec3(1.0, 0.88, 0.62), smoothstep(0.45, 1.0, h));
	ALBEDO = farbe * k * mix(0.7, 2.6, h * h);
}
