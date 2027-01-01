shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// glatte Haut aus dem Nebenbild; Tiefe je Bildpunkt, Waende verdecken von selbst
uniform sampler2D dichte : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D bild : hint_screen_texture, filter_linear, repeat_disable;
uniform float nah = 0.0;
uniform float spanne = 1.0;
uniform float schwelle = 0.3;
uniform float schmutz = 0.0;
uniform float strom = 0.0;
uniform float satt = 0.10;
uniform vec3 ton = vec3(0.62, 0.9, 0.96);
uniform vec3 tief : source_color = vec3(0.055, 0.33, 0.43);
uniform vec3 saum : source_color = vec3(0.58, 0.92, 0.97);
uniform vec3 dreck : source_color = vec3(0.24, 0.19, 0.09);

void vertex() {
	POSITION = vec4(VERTEX.xy, 0.5, 1.0);
}

vec3 ort(vec2 uv, float t, mat4 inv) {
	vec4 q = inv * vec4(uv * 2.0 - 1.0, 0.5, 1.0);
	vec3 r = q.xyz / q.w;
	return r * (t / -r.z);
}

void fragment() {
	vec4 m = texture(dichte, SCREEN_UV);
	if (m.r < schwelle) {
		discard;
	}
	// Tastabstand 2 Punkte: ruhige Normalen
	vec2 px = 2.0 / vec2(textureSize(dichte, 0));
	float t = nah + spanne * m.g / m.r;
	vec4 r = texture(dichte, SCREEN_UV + vec2(px.x, 0.0));
	vec4 l = texture(dichte, SCREEN_UV - vec2(px.x, 0.0));
	vec4 o = texture(dichte, SCREEN_UV - vec2(0.0, px.y));
	vec4 u = texture(dichte, SCREEN_UV + vec2(0.0, px.y));
	float gr = nah + spanne * r.g / max(r.r, 0.02);
	float gl = nah + spanne * l.g / max(l.r, 0.02);
	float go = nah + spanne * o.g / max(o.r, 0.02);
	float gu = nah + spanne * u.g / max(u.r, 0.02);
	vec3 p = ort(SCREEN_UV, t, INV_PROJECTION_MATRIX);
	float breit = length(ort(SCREEN_UV + vec2(px.x, 0.0), t, INV_PROJECTION_MATRIX) - p);
	vec2 gef = clamp(vec2(gr - gl, go - gu) / (2.0 * breit), vec2(-2.5), vec2(2.5));
	vec2 rand = vec2(r.r - l.r, o.r - u.r) * 0.016 / breit;
	float saumnah = 1.0 - smoothstep(schwelle, schwelle + 0.75, m.r);
	vec3 n = normalize(vec3(gef * 0.8 - rand * (0.35 + 1.5 * saumnah), 1.0));
	vec3 blick = normalize(-p);
	float k = 1.0 - clamp(dot(n, blick), 0.0, 1.0);
	float fres = 0.03 + 0.97 * k * k * k * k;
	float dick = clamp((m.r - schwelle) * 0.22, 0.0, 1.0);
	float eis = clamp(m.b / m.r, 0.0, 1.0);
	// Brechung
	vec2 weg = -n.xy * 0.05 / max(t, 0.6) * (1.0 - eis * 0.7);
	vec3 hinten = texture(bild, clamp(SCREEN_UV + weg, vec2(0.001), vec2(0.999))).rgb;
	vec3 stoff = mix(tief, dreck, schmutz);
	vec3 farbe = hinten * mix(vec3(1.0), mix(ton, vec3(0.62, 0.52, 0.3), schmutz), 0.35 + 0.65 * dick);
	farbe = mix(farbe, stoff, satt + 0.32 * dick + schmutz * 0.25);
	// Spiegelbaender im Blickraum, wie kit/wasser.gdshader
	vec3 s = reflect(-blick, n);
	float oben = smoothstep(0.1, 0.95, s.y);
	farbe += saum * (fres * (0.35 + 0.75 * oben));
	float glanz = smoothstep(0.965, 0.995, dot(s, normalize(vec3(-0.35, 0.72, 0.6)))) + 0.4 * smoothstep(0.95, 0.99, dot(s, normalize(vec3(0.6, 0.3, 0.74))));
	farbe += vec3(1.25, 1.3, 1.3) * glanz * (1.0 - 0.6 * schmutz);
	farbe = mix(farbe, vec3(0.80, 0.90, 0.95) * (0.45 + 0.55 * oben) + 0.12, eis * 0.8);
	farbe += vec3(0.35, 0.6, 1.0) * strom * (0.25 + k) * (0.5 + 0.5 * sin(TIME * 47.0 + p.x * 40.0 + p.y * 31.0));
	ALBEDO = farbe;
	ALPHA = smoothstep(schwelle, schwelle + 0.07, m.r);
	vec4 q = PROJECTION_MATRIX * vec4(p, 1.0);
	DEPTH = q.z / q.w;
}
