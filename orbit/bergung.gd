extends RefCounted
## Bergen im Orbit: An jedem grossen Wrack sitzen Teile, fuer die ein Schlepper zahlt. Abschneiden (oder abreissen lassen),
## mit B eine Boje daransetzen, sie zieht das Teil in Blickrichtung davon. Weit genug vom Wrack ist es verkauft.
## Bezahlt wird nach dem Anteil, der noch dran ist: Wer durch die Ware schneidet, verliert Geld.
## Verkauftes steht in feld.fort und fehlt beim naechsten Besuch am Wrack.

const WERT := {"ct_container_blau": ["Frachtcontainer", 240], "ct_container_rot": ["Frachtcontainer", 240], "ct_container_kuehl": ["Kühlcontainer", 300],
	"gc_container_offen": ["Leerer Container", 90], "ut_zeug_gaboot": ["Spielzeugboot", 35], "gp_tank": ["Wassertank", 180], "gx_fluegel": ["Kühlflügel", 210],
	"gx_fluegel_bruch": ["Halber Kühlflügel", 110], "gk_duese": ["Bremsdüse", 45], "gb_mast": ["Antennenmast", 160], "gt_kopf": ["Tankkopf", 130],
	"gh_duese": ["Triebwerksglocke", 220], "gr_schale_seite": ["Hüllenschale", 60], "gr_schale_oben": ["Hüllenschale", 60], "gw_solar": ["Solarflügel", 170]}
const NAH := {"gh_duese": 0.3, "gp_tank": 0.55, "gx_fluegel": 0.3, "gx_fluegel_bruch": 0.3, "gb_mast": 0.6, "gw_solar": 0.35, "gt_kopf": 0.45, "gr_schale_seite": 0.45, "gr_schale_oben": 0.6} ## m, so weit darf das Teil, das es traegt, vom Anker weg sein. Sonst 0.15
const REST := 0.4              ## kleinere Stuecke nimmt der Schlepper nicht
const WEG := 8.0               ## m Luft zum Wrack
const SCHUB := 0.45            ## m/s²
const EILE := 3.0              ## m/s gegen das Wrack, schneller zieht die Boje nicht
const REICHT := 2.2            ## m vom Marder bis zum Teil

var feld: Node3D
var bojen: Array = []          ## {l, r, dir, t, bezahlt, licht}

signal geborgen(titel: String, cr: int, anteil: float)


## Lose Teile, fuer die es Geld gibt und die noch keine Boje haben. -> [[Loot, Abstand der Kiste zum Punkt p]]
func lose(p: Vector3) -> Array:
	var out := []
	for l: Loot in Loot.all:
		if not l.has_meta("bergung") or l.has_meta("boje") or l.freeze or l.share < REST or l.is_queued_for_deletion() or feld.fort.has(l.get_meta("bergung")):
			continue
		var b := l.mesh_i.mesh.get_aabb()
		var q := l.global_transform.affine_inverse() * p
		out.push_back([l, q.distance_to(q.clamp(b.position, b.end))])
	out.sort_custom(func(x: Array, y: Array) -> bool: return x[1] < y[1])
	return out


## Das Teil, an das der Marder jetzt eine Boje setzen kann
func griffbereit(p: Vector3) -> Loot:
	var q := lose(p)
	return q[0][0] if q.size() and q[0][1] < REICHT else null


static func preis(l: Loot) -> int:
	return roundi(WERT[l.id][1] * clampf(l.share, 0.0, 1.0))


## B: Boje setzen. Haengt schon eine nah genug daran, dreht sie in die neue Richtung.
func boje(p: Vector3, dir: Vector3) -> String:
	var l := griffbereit(p)
	if l == null:
		for q: Dictionary in bojen:
			if is_instance_valid(q.l) and not q.bezahlt:
				var b: AABB = (q.l as Loot).mesh_i.mesh.get_aabb()
				var x: Vector3 = (q.l as Loot).global_transform.affine_inverse() * p
				if x.distance_to(x.clamp(b.position, b.end)) < REICHT:
					q.dir = dir
					return "Boje neu ausgerichtet"
		return ""
	var r: Node3D = null
	for x: Node3D in feld.koerper:
		if x.stamm != "" and String(l.get_meta("bergung")).begins_with(x.stamm + "/"):
			r = x
	if r == null:
		return ""
	l.set_meta("boje", true)
	l.sleeping = false
	l.angular_damp = 0.8
	var b := l.mesh_i.mesh.get_aabb()
	var an := MeshInstance3D.new()
	var k := CapsuleMesh.new()
	k.radius = 0.09
	k.height = 0.36
	an.mesh = k
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.5, 0.1)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.45, 0.1)
	an.material_override = m
	an.position = (l.global_transform.affine_inverse() * p).clamp(b.position, b.end)
	var licht := OmniLight3D.new()
	licht.light_color = Color(1.0, 0.55, 0.2)
	licht.omni_range = 6.0
	an.add_child(licht)
	l.add_child(an)
	bojen.push_back({"l": l, "r": r, "dir": dir, "t": 0.0, "bezahlt": false, "licht": licht, "stoff": m})
	return "Boje zieht. %d m vom Wrack weg zahlt der Schlepper" % WEG


static func mitte(l: Loot) -> Vector3:
	return l.global_transform * l.mesh_i.mesh.get_aabb().get_center()


func schritt(dt: float) -> void:
	for k in range(bojen.size() - 1, -1, -1):
		var q: Dictionary = bojen[k]
		if not is_instance_valid(q.l) or not is_instance_valid(q.r):
			bojen.remove_at(k)
			continue
		var l: Loot = q.l
		q.t += dt
		var an: bool = fmod(q.t, 1.0) < 0.35
		(q.licht as OmniLight3D).light_energy = 2.5 if an else 0.2
		(q.stoff as StandardMaterial3D).emission_energy_multiplier = 4.0 if an else 0.5
		if l.freeze: # das Wrack ist fern und hat das Teil verstaut
			continue
		var wo := mitte(l)
		var v: Vector3 = l.linear_velocity - q.r.tempo(wo)
		l.apply_central_force(((q.dir as Vector3) * EILE - v).limit_length(SCHUB) * l.mass)
		if not q.bezahlt and l.share < REST: # unterwegs zerschnitten
			l.remove_meta("boje")
			(q.licht as Node3D).get_parent().queue_free()
			bojen.remove_at(k)
		elif not q.bezahlt and q.r.luecke(wo) > WEG:
			q.bezahlt = true
			q.t = 0.0
			feld.fort[l.get_meta("bergung")] = true
			l.set_meta("sold", true)
			geborgen.emit(WERT[l.id][0], preis(l), l.share)
		elif q.bezahlt and q.t > 25.0 and l != feld.player.held and l.global_position.distance_to(feld.player.com) > 25.0:
			bojen.remove_at(k)
			l.queue_free()


## Was es an diesem Wrack zu holen gibt. -> [[Zeichen, Text]]
func zeilen(r: Node3D) -> Array:
	var out := []
	for key: String in r.beute:
		var id: String = r.beute[key]
		var name_: String = WERT[id][0]
		if feld.fort.has(key):
			out.push_back(["●", name_ + " verkauft"])
			continue
		var frei: Array = Loot.all.filter(func(l: Loot) -> bool: return not l.freeze and l.share >= REST and l.get_meta("bergung", "") == key)
		if frei.size():
			var l: Loot = frei[0]
			out.push_back(["◐", "%s frei, %d Cr, %s" % [name_, preis(l), "noch %d m" % ceili(maxf(0.0, WEG - r.luecke(mitte(l)))) if l.has_meta("boje") else "Boje fehlt"]])
			continue
		var fest: Array = r.teile.filter(func(s: Variant) -> bool: return is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and s.node.get_meta("bergung", "") == key)
		var an := 0.0
		for s: Variant in fest:
			an += float(s.node.get_meta("anteil", 1.0))
		out.push_back(["○", "%s, %d Cr" % [name_, roundi(WERT[id][1] * minf(an, 1.0))]] if an >= REST else ["×", name_ + " zerstört"])
	return out
