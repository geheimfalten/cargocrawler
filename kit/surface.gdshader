shader_type spatial;
// Ein Material fuer alles: Farbe, Metall, Rauheit, Leuchten und Kantenabrieb stecken im Mesh.
uniform sampler2D grunge : repeat_enable, filter_linear_mipmap, hint_default_white; // R Schmutz, G Kratzer, B Korn
uniform sampler2D stoff_a : repeat_enable, filter_linear_mipmap_anisotropic, hint_default_white; // R Blech, G Walzstahl, B Lack (tools/texturen.py)
uniform sampler2D stoff_b : repeat_enable, filter_linear_mipmap_anisotropic, hint_default_white; // R Gummi, G Gewebe, B Fels
uniform float stoff = 0.0;      // Staerke der Stofftexturen, 0: nur Schmutz (Figur)
uniform float tex_scale = 0.6;
uniform float grime = 0.55;
uniform float wear = 0.8;
uniform float glow_boost = 3.0;
uniform vec3 tint : source_color = vec3(1.0);
uniform float lack = 0.0;       // 1: warme Lackflaechen blaettern ab und wirken verbeult (Bauteile ut_..., Look.lack)
global uniform float cut_clock;
varying vec3 opos;
varying vec3 onor;

void vertex() {
	opos = VERTEX * tex_scale;
	onor = NORMAL;
}

vec3 tri(sampler2D t, vec3 p, vec3 w) {
	return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z;
}

vec3 tril(sampler2D t, vec3 p, vec3 w, float lod) { // weichgezeichnet: ergibt Flecken statt Koernung
	return textureLod(t, p.zy, lod).rgb * w.x + textureLod(t, p.xz, lod).rgb * w.y + textureLod(t, p.xy, lod).rgb * w.z;
}

// Hoehe des Stoffs auf einer Ebene: k waehlt den Kanal, Ableitungen von aussen, weil im Zweig gelesen wird
float hoehe(bool zweite, vec3 k, vec2 p, vec2 dx, vec2 dy) {
	return dot(zweite ? textureGrad(stoff_b, p, dx, dy).rgb : textureGrad(stoff_a, p, dx, dy).rgb, k);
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
	if (stoff > 0.0 && UV.x < 0.05) {
		// Welcher Stoff: rau und unmetallisch ist Fels (ohne Abrieb), Gummi (dunkel) oder Gewebe, sonst entscheidet das Metall
		bool rau = metal < 0.12 && UV2.y > 0.77;
		vec3 k = vec3(0.0, 0.0, 1.0);
		vec3 q = opos / tex_scale * 0.8; // 1,25 m je Kachel
		float kraft = 1.2;
		if (rau) {
			if (wear < 0.01) {
				q = opos * 0.8;
				kraft = 1.3;
			} else if (dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722)) < 0.25) {
				k = vec3(1.0, 0.0, 0.0);
				kraft = 2.0;
			} else {
				k = vec3(0.0, 1.0, 0.0);
				q *= 2.5;
				kraft = tex_scale > 3.0 ? 0.4 : 1.0; // Kleinkram ist oft Papier
			}
		} else if (metal > 0.7) {
			k = vec3(1.0, 0.0, 0.0);
			kraft = 1.7;
		} else if (metal > 0.5) {
			k = vec3(0.0, 1.0, 0.0);
			kraft = 1.5;
		}
		vec3 qx = dFdx(q);
		vec3 qy = dFdy(q);
		float h = hoehe(rau, k, q.zy, qx.zy, qy.zy) * w.x + hoehe(rau, k, q.xz, qx.xz, qy.xz) * w.y + hoehe(rau, k, q.xy, qx.xy, qy.xy) * w.z - 0.5;
		h *= kraft * stoff;
		base *= max(1.0 + h * 1.5, 0.2);
		rough = clamp(rough - h * 0.45, 0.08, 1.0);
	}
	float bare = clamp(edge * smoothstep(0.3, 0.62, g.g + g.b * 0.25) + smoothstep(0.86, 0.96, g.g) * 0.55, 0.0, 1.0) * wear;
	bare *= step(UV.x, 0.01);
	base = mix(base, mix(base * 1.9 + 0.02, vec3(0.52, 0.53, 0.55), 0.55), bare);
	float peel = 0.0;
	if (lack > 0.0) {
		// Lack ist, was warm gefaerbt, nicht metallisch und nicht leuchtend ist
		float paint = smoothstep(0.1, 0.26, COLOR.r - COLOR.b) * (1.0 - smoothstep(0.35, 0.55, metal)) * (1.0 - step(0.05, UV.x)) * lack;
		vec3 gl = tril(grunge, opos * 0.3 + 3.7, w, 3.0);
		vec3 gm = tril(grunge, opos * 0.8 + 1.3, w, 2.0);
		float n = 0.5 + (gl.r - 0.5) * 2.4 + (gm.g - 0.5) * 1.2 + (g.b - 0.5) * 0.04; // grosse Flecken, etwas Kleinkram
		float flake = smoothstep(0.76, 0.8, n) * paint;            // hier fehlt der Lack
		float rim = (smoothstep(0.7, 0.76, n) - smoothstep(0.76, 0.82, n)) * paint; // aufgeworfener Rand
		float streak = smoothstep(0.55, 0.8, tril(grunge, vec3(opos.x * 2.0, opos.y * 0.2, opos.z * 2.0) + 5.1, w, 2.0).g) * paint * 0.4; // Rostfahnen
		vec3 rust = mix(vec3(0.15, 0.05, 0.022), vec3(0.27, 0.11, 0.045), gm.b);
		rust = mix(rust, vec3(0.4, 0.4, 0.4), smoothstep(0.9, 0.97, n) * 0.5); // ganz unten blankes Blech
		base = mix(base, base * 0.74, streak * (1.0 - flake));
		base = mix(base * mix(1.0, 1.35, rim), rust, flake);
		rough = mix(rough, 0.82, flake);
		metal = mix(metal, 0.3, flake);
		peel = max(flake, rim * 0.6);
		// Dellen: weiches Hoehenfeld, Steigung aus drei Nachbarproben im Objektraum (Bildschirm-Ableitungen wuerden blockig)
		vec3 po = opos * 0.23 + 9.1;
		float h0 = tril(grunge, po, w, 2.0).r;
		vec3 grad = vec3(tril(grunge, po + vec3(0.03, 0.0, 0.0), w, 2.0).r - h0, tril(grunge, po + vec3(0.0, 0.03, 0.0), w, 2.0).r - h0, tril(grunge, po + vec3(0.0, 0.0, 0.03), w, 2.0).r - h0) / 0.03;
		grad -= onor * dot(grad, onor);
		NORMAL = normalize(NORMAL - (VIEW_MATRIX * MODEL_MATRIX * vec4(grad, 0.0)).xyz * (0.012 / max(tex_scale, 0.05)) * (1.0 + paint));
	}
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
