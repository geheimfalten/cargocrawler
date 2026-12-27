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
uniform float eis = 0.0;        // 1: kaltes Blau im Netz ist mattes Eis, 2: auch Weiss (Look.EIS)
#include "res://kit/eis.gdshaderinc"
global uniform float cut_clock;
global uniform vec4 jenseits;                         // Belag, Risse, Leuchten der Risse. Nur auf Schiffen von jenseits (world/jenseits.gd)
global uniform vec4 jenseits_farbe : source_color;
global uniform vec4 jenseits_schmutz : source_color;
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

// Abstand zur Grenze zwischen den naechsten Zellen: ergibt ein verzweigtes Rissnetz ohne Textur
float riss_netz(vec2 p) {
	vec2 z = floor(p);
	float a = 9.0;
	float b = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = z + vec2(float(x), float(y));
			vec2 h = fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453);
			float d = length(c + h - p);
			if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
		}
	}
	return b - a;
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
	float ader = 0.0;
	if (jenseits.x + jenseits.y > 0.0 && stoff > 0.0 && wear > 0.01 && UV2.y > 0.2) { // Fels, Figur und Glas nicht
		vec3 po = opos / tex_scale;
		vec3 g1 = tril(grunge, po * 0.09 + 2.3, w, 2.0);
		vec3 g2 = tril(grunge, po * 0.31 + 6.1, w, 1.0);
		// Belag sammelt sich in grossen Flecken und kriecht an den Kanten entlang
		float fleck = smoothstep(0.62 - 0.35 * jenseits.x, 0.9 - 0.25 * jenseits.x, g1.r * 0.65 + g2.b * 0.35 + (g.r - 0.5) * 0.35);
		base = mix(base * (1.0 - 0.35 * jenseits.x), pow(jenseits_schmutz.rgb, vec3(1.0)) * (0.55 + 0.6 * g.b), fleck * 0.85 * step(0.0, 1.0 - UV.x));
		rough = mix(rough, 0.92, fleck);
		metal *= 1.0 - fleck;
		// Risse: grobes Netz mit feinen Aesten, leicht verbogen, nur dort, wo das Blech gelitten hat
		vec2 e = abs(onor.x) > 0.6 ? po.zy : (abs(onor.y) > 0.6 ? po.xz : po.xy);
		float weit = fwidth(e.x) + fwidth(e.y);
		e += (tril(grunge, po * 0.12 + 4.4, w, 4.0).rg - 0.5) * 0.5; // sanft verbogen
		float wo = sin(po.x * 0.9 + sin(po.y * 1.3) * 1.4) + sin(po.y * 1.1 + sin(po.z * 0.8) * 1.7) + sin(po.z + sin(po.x * 1.2) * 1.5); // grosse weiche Flecken
		wo = smoothstep(1.7 - 2.1 * jenseits.y, 2.6 - 2.1 * jenseits.y, wo) * (metal < 0.12 && UV2.y > 0.77 ? 0.0 : 1.0); // Stoff reisst nicht so
		float grob = riss_netz(e * 0.9 + 3.0);
		float fein = riss_netz(e * 3.1 + 11.0);
		float breit = 0.01 * wo;
		float riss = (1.0 - smoothstep(breit, breit + weit * 0.9, grob)) * step(0.05, wo);
		riss = max(riss, (1.0 - smoothstep(breit * 1.4, breit * 1.4 + weit * 2.8, fein)) * smoothstep(0.22, 0.03, grob) * step(0.05, wo) * 0.7);
		riss *= smoothstep(0.09, 0.02, weit); // aus der Ferne nur noch Schmutz
		float rand = (1.0 - smoothstep(0.0, 0.07, grob)) * wo;
		base *= 1.0 - 0.5 * rand;
		base = mix(base, vec3(0.006), riss);
		ader = riss * jenseits.z * smoothstep(0.3, 0.9, wo) * (0.5 + 0.5 * sin(TIME * 0.8 + dot(po, vec3(1.7, 2.3, 1.1))));
	}
	float frost = 0.0;
	if (eis > 0.0) {
		float hell = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
		frost = smoothstep(0.03, 0.07, COLOR.b - COLOR.r + (eis > 1.5 ? 0.09 : 0.0)) * smoothstep(0.4, 0.5, hell) * step(metal, 0.2) * step(UV.x, 0.2);
		vec3 kipp;
		vec3 on = normalize(onor);
		vec3 c;
		if (eis > 1.5) {
			c = grosses_eis(opos / tex_scale, w, on, clamp(dot(NORMAL, VIEW), 0.0, 1.0), length(VERTEX), kipp);
		} else {
			c = mattes_eis(opos / tex_scale * 1.1, w, on, clamp(dot(NORMAL, VIEW), 0.0, 1.0), kipp);
		}
		base = mix(base, c * mix(vec3(1.0), base / max(max(base.r, base.g), max(base.b, 0.05)), 0.35), frost); // ein Hauch der alten Farbe bleibt
		rough = mix(rough, 0.88, frost);
		metal *= 1.0 - frost;
		bare *= 1.0 - frost;
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(kipp, 0.0)).xyz * 0.9 * frost);
	}
	ALBEDO = base;
	METALLIC = mix(metal, 0.85, bare * 0.8);
	ROUGHNESS = mix(rough, 0.38, bare);
	SPECULAR = mix(0.45, 0.25, frost);
	EMISSION = pow(COLOR.rgb, vec3(2.2)) * UV.x * glow_boost * (1.0 - frost) + base * vec3(0.03, 0.05, 0.065) * frost + jenseits_farbe.rgb * ader * 0.6;
	if (UV.x > 3.5) { // frische Schnittflaeche: glueht und kuehlt ab, darunter geschmolzenes Metall
		float heat = exp(-max(cut_clock - UV2.x, 0.0) * 0.55);
		float grain = 0.55 + 0.45 * sin(opos.x * 160.0 + g.r * 9.0) * sin(opos.y * 170.0 + opos.z * 150.0 + g.b * 7.0);
		ALBEDO = mix(vec3(0.05, 0.052, 0.058), vec3(0.2, 0.19, 0.18), grain * g.b);
		METALLIC = 0.7;
		ROUGHNESS = 0.45;
		EMISSION = mix(vec3(0.9, 0.12, 0.01), vec3(1.0, 0.75, 0.35), heat) * heat * (1.6 + 1.8 * grain);
	}
}
