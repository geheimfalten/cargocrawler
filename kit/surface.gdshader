shader_type spatial;
// Ein Material fuer alles: Farbe, Metall, Rauheit, Leuchten und Kantenabrieb stecken im Mesh.
uniform sampler2D grunge : repeat_enable, filter_linear_mipmap, hint_default_white; // R Schmutz, G Kratzer, B Korn
uniform float tex_scale = 0.6;
uniform float grime = 0.55;
uniform float wear = 0.8;
uniform float glow_boost = 3.0;
uniform vec3 tint : source_color = vec3(1.0);
global uniform float cut_clock;
varying vec3 opos;
varying vec3 onor;

void vertex() {
	opos = VERTEX * tex_scale;
	onor = NORMAL;
}

void fragment() {
	vec3 w = pow(abs(onor), vec3(4.0));
	w /= (w.x + w.y + w.z);
	vec3 g = texture(grunge, opos.zy).rgb * w.x + texture(grunge, opos.xz).rgb * w.y + texture(grunge, opos.xy).rgb * w.z;
	vec3 base = pow(COLOR.rgb, vec3(2.2)) * tint;
	float metal = UV2.x;
	float rough = UV2.y;
	float edge = UV.y;
	float dirt = smoothstep(0.35, 0.8, g.r) * grime;
	base *= mix(1.0, 0.42, dirt);
	base *= 0.88 + 0.24 * g.b;
	rough = clamp(rough + dirt * 0.25 + (g.b - 0.5) * 0.16, 0.08, 1.0);
	float bare = clamp(edge * smoothstep(0.3, 0.62, g.g + g.b * 0.25) + smoothstep(0.86, 0.96, g.g) * 0.55, 0.0, 1.0) * wear;
	bare *= step(UV.x, 0.01);
	base = mix(base, mix(base * 1.9 + 0.02, vec3(0.52, 0.53, 0.55), 0.55), bare);
	ALBEDO = base;
	METALLIC = mix(metal, 0.85, bare * 0.8);
	ROUGHNESS = mix(rough, 0.38, bare);
	SPECULAR = 0.45;
	EMISSION = pow(COLOR.rgb, vec3(2.2)) * UV.x * glow_boost;
	if (UV.x > 3.5) { // frische Schnittflaeche: glueht und kuehlt ab, darunter geschmolzenes Metall
		float heat = exp(-max(cut_clock - UV2.x, 0.0) * 0.55);
		float grain = 0.55 + 0.45 * sin(opos.x * 160.0 + g.r * 9.0) * sin(opos.y * 170.0 + opos.z * 150.0 + g.b * 7.0);
		ALBEDO = mix(vec3(0.05, 0.052, 0.058), vec3(0.2, 0.19, 0.18), grain * g.b);
		METALLIC = 0.7;
		ROUGHNESS = 0.45;
		EMISSION = mix(vec3(0.9, 0.12, 0.01), vec3(1.0, 0.75, 0.35), heat) * heat * (1.6 + 1.8 * grain);
	}
}
