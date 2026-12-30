extends RefCounted
## Grosse Wrackstuecke aus Teilen von Codex (models/gross_a.gd bis gross_e.gd). Jedes Teil: Modell, Lage, Anker und ob es bei einem
## harten Stoss abreisst. Anker sind Punkte in Teilkoordinaten, an denen es am Nachbarn haengt: Was beim Schneiden keinen Anker
## mehr hat, treibt davon.

const NAMEN := {"heck": "Triebwerkssektion", "tanks": "Tankgestell", "rumpf": "Rumpfsegment", "wohnring": "Wohnring", "bruecke": "Kommandobrücke", "kapsel": "Landekapsel",
	"treibhaus": "Treibhausröhre", "reaktor": "Reaktorturm", "hangar": "Hangar mit Beiboot", "zug": "Containerzug"}


## -> {teile: [{id, lage, anker, lose}], kloetze: [[Mitte, halbe Masse]]}
static func plan(n: String) -> Dictionary:
	var t: Array = []
	var k: Array = []
	match n:
		"heck":
			var o := Vector3(0, 0, -1.3)
			_teil(t, "gh_rahmen_v", o + Vector3(0, 0, -5.5), 0, _ecken(Vector3(4.6, 3.1, 0.3)))
			_teil(t, "gh_laengs", o + Vector3(0, 0, -1.3), 0, _ecken(Vector3(4.5, 3.0, 3.6)))
			_teil(t, "gh_rahmen_h", o + Vector3(0, 0, 3.0), 0, _ecken(Vector3(4.6, 3.1, -0.4)))
			for x: float in [-2.6, 2.6]:
				_teil(t, "gh_duese", o + Vector3(x, 0, 6.1), 0, [Vector3(0.7, 0, -2.4), Vector3(-0.7, 0, -2.4), Vector3(0, 0.7, -2.4), Vector3(0, -0.7, -2.4)])
			_teil(t, "gh_huelle_a", o + Vector3(0, 3.72, -1.3), 0, _ecken(Vector3(4.7, -0.1, 3.2)), true)
			_teil(t, "gh_huelle_b", o + Vector3(-5.18, 0, -1.3), 0, _ecken(Vector3(0.1, 3.0, 3.2)), true)
			_teil(t, "gh_kammer", o + Vector3(0, -1.0, 0.2), 0, [Vector3(1.0, -1.2, 2.0), Vector3(-1.0, -1.2, 2.0), Vector3(0, 0, 2.0)])
			k = [[o + Vector3(0, 0, -1.2), Vector3(5.4, 4.0, 4.9)], [o + Vector3(0, 0, 6.1), Vector3(4.7, 2.1, 2.5)]]
		"tanks":
			var o := Vector3(0, 0, 1.0)
			for z: float in [-6.4, 0.0, 6.4]:
				_teil(t, "gt_gitter", o + Vector3(0, 0, z), 0, _ecken(Vector3(3.3, 3.3, 3.1)))
			var halter := _ecken(Vector3(1.75, 1.75, 1.6))
			_teil(t, "gt_kugel", o + Vector3(0, 0, -6.4), 0, halter)
			_teil(t, "gt_kugel_offen", o, 0, halter)
			_teil(t, "gt_kugel_halb", o + Vector3(0, 0, 6.4), 0, halter)
			_teil(t, "gt_kopf", o + Vector3(0, 0, -10.6), 0, _ecken(Vector3(2.2, 2.2, 0.9)), true)
			k = [[Vector3(0, 0, 1.0), Vector3(3.6, 3.6, 9.6)], [Vector3(0, 0, -9.6), Vector3(2.5, 2.5, 1.0)]]
		"rumpf":
			var rund := [Vector3(5.2, 0, 0), Vector3(-5.2, 0, 0), Vector3(0, 3.7, 0), Vector3(0, -3.7, 0), Vector3(4.4, 3.3, 0), Vector3(-4.4, 3.3, 0), Vector3(4.4, -3.3, 0), Vector3(-4.4, -3.3, 0)]
			for z: float in [-8.3, -4.2, 0.0, 4.2]:
				_teil(t, "gr_spant", Vector3(0, 0, z), 0, rund)
			_teil(t, "gr_spant_bruch", Vector3(0, 0, 8.2), 0, rund)
			_teil(t, "gr_schale_oben", Vector3(0, 4.2, -4.2), 0, _ecken(Vector3(3.0, -0.3, 4.0)), true)
			_teil(t, "gr_schale_seite", Vector3(-5.6, 0, -4.2), 180, _ecken(Vector3(-0.2, 2.2, 4.0)), true)
			_teil(t, "gr_schale_seite", Vector3(-5.6, 0, 4.2), 180, _ecken(Vector3(-0.2, 2.2, 4.0)), true)
			_teil(t, "gr_schale_seite", Vector3(5.6, 0, -4.2), 0, _ecken(Vector3(-0.2, 2.2, 4.0)), true)
			for z: float in [-4.2, 4.2]:
				_teil(t, "gr_deck", Vector3(0, -1.6, z), 0, _ecken(Vector3(4.6, 0, 4.0)) + [Vector3(4.6, 0, 0), Vector3(-4.6, 0, 0)])
			_teil(t, "gr_zelle", Vector3(-2.4, 0.0, -4.6), 0, _ecken(Vector3(1.8, -1.35, 2.3)))
			_teil(t, "gr_kiel", Vector3(0, -3.0, 0), 0, [Vector3(0, -0.5, -8.0), Vector3(0, -0.5, -4.2), Vector3(0, -0.5, 0), Vector3(0, -0.5, 4.2), Vector3(0, -0.5, 8.0)])
			k = [[Vector3.ZERO, Vector3(6.0, 4.6, 8.6)]]
		"wohnring":
			var c := Transform3D(Basis.IDENTITY, Vector3.ZERO) # wandert am Bogen entlang
			var bogen := deg_to_rad(11.5)
			var rand := func(z: float) -> Array: return [Vector3(2.2, 0, z), Vector3(-2.2, 0, z), Vector3(0, 1.5, z), Vector3(0, -1.5, z)]
			var mitten: Array = []
			for i in 4:
				var bruch := i == 0
				var l := 5.0 if bruch else 6.0
				var x := c * Transform3D(Basis.IDENTITY, Vector3(0, 0, l * 0.5))
				t.push_back({"id": "gw_segment_bruch" if bruch else "gw_segment", "lage": x, "anker": rand.call(l * 0.5 - 0.1) + ([] if bruch else rand.call(-l * 0.5 + 0.1)), "lose": false})
				mitten.push_back([x, l])
				c = c * Transform3D(Basis.IDENTITY, Vector3(0, 0, l))
				if i < 3:
					var g := c * Transform3D(Basis(Vector3.UP, -bogen * 0.5), Vector3(0, 0, 0.5))
					t.push_back({"id": "gw_gelenk", "lage": g, "anker": rand.call(0.0), "lose": false})
					c = c * Transform3D(Basis(Vector3.UP, -bogen * 0.5), Vector3(0, 0, 0.5)) * Transform3D(Basis(Vector3.UP, -bogen * 0.5), Vector3(0, 0, 0.5))
			var m: Transform3D = mitten[2][0]
			t.push_back({"id": "gw_speiche", "lage": m * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-7.05, 0, 0)), "anker": [Vector3(0, 0, 4.3), Vector3(0, 0, -4.3), Vector3(0.8, 0.8, 4.3), Vector3(-0.8, -0.8, -4.3)], "lose": false})
			t.push_back({"id": "gw_nabe", "lage": m * Transform3D(Basis(Vector3.UP, PI), Vector3(-13.8, 0, 0)), "anker": [Vector3(-2.1, 0.9, 0), Vector3(-2.1, -0.9, 0), Vector3(-2.1, 0, 0.9), Vector3(-2.1, 0, -0.9)], "lose": false})
			t.push_back({"id": "gw_solar", "lage": m * Transform3D(Basis.IDENTITY, Vector3(-13.8, 2.5, 0)), "anker": [Vector3(0, -0.1, 0), Vector3(0.8, -0.1, 0), Vector3(-0.8, -0.1, 0)], "lose": true})
			# Mitte des Ganzen in den Ursprung, der Bogen zeigt mit der Aussenseite nach +X
			var weg := m * Vector3(-5.0, 0, -2.0)
			var gerade := m.basis.inverse()
			for q: Dictionary in t:
				q.lage = Transform3D(gerade, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -weg) * (q.lage as Transform3D)
			for q: Array in mitten:
				var x := Transform3D(gerade, Vector3.ZERO) * Transform3D(Basis.IDENTITY, -weg) * (q[0] as Transform3D)
				var d := (x.basis * Vector3(2.7, 1.9, q[1] * 0.5 + 0.4)).abs()
				k.push_back([x.origin, Vector3(maxf(d.x, 2.7), 1.9, minf(d.z, 3.6))])
			var ab := gerade * (m.origin - weg)
			k.push_back([ab + Vector3(-7.0, 0, 0), Vector3(4.5, 1.0, 1.0)])
			k.push_back([ab + Vector3(-13.8, 0.2, 0), Vector3(4.5, 2.5, 2.5)])
		"bruecke":
			_teil(t, "gb_bug", Vector3(0, 0, -4.5), 0, _ecken(Vector3(3.5, 1.9, 1.3)))
			_teil(t, "gb_rumpf", Vector3(0, 0, -0.5), 0, _ecken(Vector3(3.8, 1.2, 2.4)) + _ecken(Vector3(2.6, 2.2, 2.4)))
			_teil(t, "gb_deck", Vector3(0, -1.0, -0.5), 0, _ecken(Vector3(3.6, 0, 2.3)))
			_teil(t, "gb_pult", Vector3(0, -0.2, -2.2), 0, [Vector3(1.5, -0.65, 0), Vector3(-1.5, -0.65, 0), Vector3(0, -0.65, 0)])
			_teil(t, "gb_schott", Vector3(0, 0, 2.25), 0, _ecken(Vector3(3.6, 1.4, 0.2)))
			_teil(t, "gb_hals", Vector3(0, 0, 4.5), 0, _seite(Vector3(1.5, 1.4, -1.9), 2))
			_teil(t, "gb_mast", Vector3(2.0, 4.1, 0.8), 0, [Vector3(0, -1.75, 0), Vector3(0.3, -1.75, 0.3), Vector3(-0.3, -1.75, -0.3)], true)
			k = [[Vector3(0, 0, -1.75), Vector3(4.0, 2.3, 4.3)], [Vector3(0, 0, 4.5), Vector3(1.7, 1.6, 2.0)], [Vector3(2.0, 4.1, 0.8), Vector3(1.2, 1.8, 1.2)]]
		"kapsel":
			_teil(t, "gk_schild", Vector3(0, 0, -3.6), 0, _kranz(3.25, 0.8))
			_teil(t, "gk_ring", Vector3(0, 0, -2.1), 0, _kranz(3.2, 0.5) + _kranz(3.2, -0.5))
			_teil(t, "gk_kegel", Vector3(0, 0, 0.8), 0, _kranz(3.15, -2.2) + _kranz(1.65, 2.2))
			_teil(t, "gk_boden", Vector3(0, 0, -1.2), 0, _kranz(3.0, 0.0))
			_teil(t, "gk_sitze", Vector3(0, 0, -0.4), 0, _seite(Vector3(1.15, 1.6, -0.65), 2))
			_teil(t, "gk_kragen", Vector3(0, 0, 3.65), 0, _kranz(1.5, -0.5))
			for n_ in 4: # Bremsduesen zwischen Luke und Riss, sie sitzen aussen am Ring
				var dreh := Basis(Vector3.BACK, PI * 0.25 + n_ * PI * 0.5)
				t.push_back({"id": "gk_duese", "lage": Transform3D(dreh, dreh * Vector3(4.1, 0, -1.6)), "anker": [Vector3(-0.65, 0, 0), Vector3(-0.65, 0.4, 0), Vector3(-0.65, -0.4, 0)], "lose": true})
			k = [[Vector3(0, 0, -3.6), Vector3(4.5, 4.5, 0.9)], [Vector3(0, 0, -1.2), Vector3(3.8, 3.8, 1.5)], [Vector3(0, 0, 1.7), Vector3(2.6, 2.6, 1.4)], [Vector3(0, 0, 3.65), Vector3(1.8, 1.8, 0.6)]]
		"treibhaus":
			var o := Vector3(0, 0, 0.8)
			for z: float in [-5.0, 1.0]:
				_teil(t, "gp_segment", o + Vector3(0, 0, z), 0, _kranz(3.2, 2.9) + _kranz(3.2, -2.9))
				_teil(t, "gp_beet", o + Vector3(0, -2.3, z), 0, _seite(Vector3(1.0, -0.6, 2.5), 1))
			_teil(t, "gp_segment_bruch", o + Vector3(0, 0, 6.0), 0, _kranz(3.2, -1.9))
			_teil(t, "gp_kappe", o + Vector3(0, 0, -8.8), 0, _kranz(3.1, 0.7), true)
			_teil(t, "gp_lampen", o + Vector3(0, 2.6, -5.0), 0, [Vector3(0, 0.3, 2.5), Vector3(0, 0.3, 0), Vector3(0, 0.3, -2.5)])
			_teil(t, "gp_tank", o + Vector3(0, 3.95, -2.0), 0, [Vector3(0.4, -0.75, 1.4), Vector3(-0.4, -0.75, 1.4), Vector3(0.4, -0.75, -1.4), Vector3(-0.4, -0.75, -1.4)], true)
			k = [[Vector3.ZERO, Vector3(3.2, 3.2, 8.8)], [o + Vector3(0, 3.95, -2.0), Vector3(0.8, 0.8, 2.3)]]
		"reaktor":
			_teil(t, "gx_kern", Vector3(0, 0, 2.7), 0, [Vector3(1.35, 1.35, 1.4), Vector3(-1.35, 1.35, 1.4), Vector3(1.35, -1.35, 1.4), Vector3(-1.35, -1.35, 1.4), Vector3(1.35, 1.35, -1.4), Vector3(-1.35, 1.35, -1.4), Vector3(1.35, -1.35, -1.4), Vector3(-1.35, -1.35, -1.4)])
			_teil(t, "gx_kaefig", Vector3(0, 0, 2.7), 0, _seite(Vector3(2.6, 2.6, -2.6), 2))
			_teil(t, "gx_schild", Vector3(0, 0, -0.45), 0, _kranz(2.7, 0.35) + _kranz(1.0, -0.35))
			_teil(t, "gx_mast", Vector3(0, 0, -4.4), 0, _seite(Vector3(0.9, 0.9, 3.4), 2))
			_teil(t, "gx_verteiler", Vector3(0, 0, 6.3), 0, _seite(Vector3(0.4, 0.4, -1.15), 2))
			_teil(t, "gx_fluegel", Vector3(6.3, 0, 2.7), 0, [Vector3(-3.35, 0, 0), Vector3(-3.35, 0, 1.0), Vector3(-3.35, 0, -1.0)], true)
			_teil(t, "gx_fluegel_bruch", Vector3(-5.3, 0, 2.7), 180, [Vector3(-2.35, 0, 0), Vector3(-2.35, 0, 1.0), Vector3(-2.35, 0, -1.0)], true)
			k = [[Vector3(0, 0, 2.7), Vector3(2.8, 2.8, 2.7)], [Vector3(0, 0, -0.45), Vector3(3.2, 3.2, 0.45)], [Vector3(0, 0, -4.4), Vector3(1.1, 1.1, 3.5)], [Vector3(0, 0, 6.3), Vector3(1.5, 1.5, 1.2)], [Vector3(1.0, 0, 2.7), Vector3(8.8, 0.25, 2.5)]]
		"hangar":
			_teil(t, "ga_boden", Vector3(0, -2.7, 0), 0, _ecken(Vector3(4.2, 0.2, 4.2)))
			for x: float in [-1.0, 1.0]:
				_teil(t, "ga_wand", Vector3(4.2 * x, 0.3, 0), 0.0 if x > 0.0 else 180.0, _ecken(Vector3(0.1, 2.6, 4.2)))
			_teil(t, "ut_zeug_gaboot", Vector3(0.6, -1.4, 0.2), 0, _seite(Vector3(0.3, 0.1, 0.1), 1), true)
			_teil(t, "ga_dach", Vector3(0, 3.3, -1.5), 0, _seite(Vector3(4.2, -0.2, 2.7), 1), true)
			_teil(t, "ga_tor", Vector3(0, 0.3, -4.25), 0, _ecken(Vector3(3.8, 2.6, 0)))
			_teil(t, "ga_kran", Vector3(0, 2.45, 0.2), 0, [Vector3(3.8, 0.3, 0), Vector3(-3.8, 0.3, 0), Vector3(3.8, 0, 0), Vector3(-3.8, 0, 0)])
			k = [[Vector3(0, 0.3, 0), Vector3(4.5, 3.3, 4.5)]]
		"zug":
			for z: float in [-3.6, 2.4]:
				_teil(t, "gc_traeger", Vector3(0, 0, z), 0, _ecken(Vector3(1.05, 1.05, 2.9)))
			_teil(t, "gc_traeger_bruch", Vector3(0, 0, 7.9), 0, _seite(Vector3(1.05, 1.05, -2.4), 2))
			_teil(t, "gc_kopf", Vector3(0, 0, -8.1), 0, _seite(Vector3(1.05, 1.05, 1.4), 2))
			# Je Container zwei Konsolen: Wer beide durchschneidet, hat ihn frei
			var an := func(q: Vector3) -> Array: return [q + Vector3(0, 0, 1.8), q + Vector3(0, 0, -1.8)]
			_teil(t, "ct_container_blau", Vector3(2.5, 0, -3.6), 0, an.call(Vector3(-1.25, 0, 0)), true)
			_teil(t, "ct_container_kuehl", Vector3(0, -2.5, -3.6), 0, an.call(Vector3(0, 1.25, 0)), true)
			_teil(t, "gc_container_offen", Vector3(-2.5, 0, -3.6), 0, an.call(Vector3(1.25, 0, 0)), true)
			_teil(t, "gc_container_offen", Vector3(0, 2.5, 2.4), 0, an.call(Vector3(0, -1.25, 0)), true)
			_teil(t, "ct_container_rot", Vector3(-2.5, 0, 2.4), 0, an.call(Vector3(1.25, 0, 0)), true)
			_teil(t, "gc_container_halb", Vector3(2.5, 0, 1.2), 0, [Vector3(-1.25, 0, -0.6), Vector3(-1.25, 0, -0.9)], true)
			k = [[Vector3(0, 0, -8.1), Vector3(2.2, 2.2, 1.5)], [Vector3(0, -1.3, -3.6), Vector3(3.8, 2.5, 3.0)], [Vector3(0, 1.25, 2.4), Vector3(3.8, 2.55, 3.0)], [Vector3(0, 0, 7.9), Vector3(1.2, 1.2, 2.5)]]
	return {"teile": t, "kloetze": k}


static func _teil(t: Array, id: String, at: Vector3, grad: float, anker: Array, lose := false) -> void:
	t.push_back({"id": id, "lage": Transform3D(Basis(Vector3.UP, deg_to_rad(grad)), at), "anker": anker, "lose": lose})


static func _ecken(h: Vector3) -> Array:
	var out: Array = []
	for e in 8:
		out.push_back(h * Vector3(1 if e & 1 else -1, 1 if e & 2 else -1, 1 if e & 4 else -1))
	return out


## Acht Punkte auf einem Kreis um Z
static func _kranz(r: float, z: float) -> Array:
	var out: Array = []
	for e in 8:
		out.push_back(Vector3(cos(e * PI * 0.25) * r, sin(e * PI * 0.25) * r, z))
	return out


## Nur die vier Ecken auf einer Seite: Dort liegt das Teil am Nachbarn an, gegenueber haengt es frei
static func _seite(h: Vector3, achse: int) -> Array:
	return _ecken(h).filter(func(q: Vector3) -> bool: return is_equal_approx(q[achse], h[achse]))
