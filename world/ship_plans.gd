class_name ShipPlans
extends RefCounted
## Bauplaene der begehbaren Schiffe. Aussen bleiben die Modelle nach den Skizzen des Autors, innen werden Raeume ausgehoehlt.
## Alles in Metern, bezogen auf den Schiffsmittelpunkt, Bug nach -Z.
## teile: [Name, Funktionen des Modells]; raeume: [Name, von, bis, Stil]; frei: nur ausgehoehlt (Scheiben, Luken)

const ALL := ["frachter", "kreuz", "schlepper"]


static func of(id: String) -> Dictionary:
	match id:
		"frachter":
			return {"titel": "Freier Frachter K-47", "modell": "schiff_frachter", "mass": 2.2,
				"teile": [["trommel", ["_frachttrommel"]], ["kanzel", ["_kanzel"]], ["scheinwerfer", ["_scheinwerfer"]], ["dach", ["_dach"]], ["fahrwerk", ["_fahrwerk"]], ["maschine", ["_maschinenraum"]]],
				"raeume": [["bug", Vector3(-1.5, -1.0, -7.3), Vector3(1.5, 0.55, -6.3), "schiff"], ["kabine", Vector3(-1.6, -1.2, -6.3), Vector3(1.6, 1.45, -4.5), "schiff"], ["t1", Vector3(-0.7, -1.0, -4.5), Vector3(0.7, 0.8, -4.0), "tuer"],
					["lade", Vector3(-1.85, -1.45, -4.0), Vector3(1.85, 1.45, 4.1), "laderaum"], ["luke", Vector3(-1.1, 1.45, -3.7), Vector3(1.1, 2.9, -1.7), "tuer", Vector3.UP], ["seite", Vector3(1.85, -1.1, 1.75), Vector3(3.2, 1.1, 3.75), "tuer", Vector3.RIGHT],
					["t2", Vector3(-0.6, -0.9, 4.1), Vector3(0.6, 0.9, 4.6), "tuer"], ["maschine", Vector3(-1.45, -1.3, 4.6), Vector3(1.45, 1.3, 6.9), "schacht"]],
				"frei": [AABB(Vector3(-1.75, 0.45, -8.4), Vector3(3.5, 1.75, 2.35))]}
		"kreuz":
			return {"titel": "Bergungskreuz KX-4", "modell": "schiff_kreuz", "mass": 2.8,
				"teile": [["rumpf", ["_rumpf"]], ["deck", ["_deck"]], ["bug", ["_bug"]], ["heck", ["_heck"]], ["unterseite", ["_unterseite"]], ["arm_0", []], ["arm_1", []], ["arm_2", []], ["arm_3", []], ["seilzug", ["_seilzug"]]],
				"raeume": [["kabine", Vector3(-1.05, -0.82, -2.7), Vector3(1.05, 0.61, 2.55), "schiff"], ["luke", Vector3(-0.7, 0.61, -0.2), Vector3(0.62, 1.2, 1.1), "tuer", Vector3.UP]],
				"frei": []}
		"schlepper":
			return {"titel": "Schlepper MU-87", "modell": "schiff_schlepper", "mass": 1.6,
				"teile": [["rumpf", ["_rumpf"]], ["kabine", ["_kabine"]], ["scheinwerfer", ["_scheinwerfer"]], ["dach", ["_dach"]], ["unterseite", ["_unterseite"]], ["heck", ["_heck"]], ["flanke_l", []], ["flanke_r", []]],
				"raeume": [["kabine", Vector3(-1.9, -1.2, -4.1), Vector3(1.9, 1.35, -1.5), "schiff"], ["t1", Vector3(-0.7, -1.0, -1.5), Vector3(0.7, 0.8, -1.1), "tuer"], ["lade", Vector3(-2.0, -1.5, -1.1), Vector3(2.0, 1.7, 3.9), "laderaum"],
					["tor", Vector3(-1.45, -0.95, 3.9), Vector3(1.45, 1.05, 5.9), "tuer", Vector3.BACK]],
				"frei": [AABB(Vector3(-2.02, -0.95, -5.8), Vector3(1.66, 2.2, 1.9)), AABB(Vector3(0.25, 0.1, -5.8), Vector3(1.86, 1.2, 1.9))]}
	return {}


## Ein Aussenteil in Schiffsmassen, noch massiv.
static func kit(id: String, teil: String) -> MeshKit:
	var p := of(id)
	var s: GDScript = load("res://models/%s.gd" % p.modell)
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * float(p.mass))
	for q: Array in p.teile:
		if q[0] == teil:
			for f: String in q[1]:
				s.call(f, k)
	if teil.begins_with("arm_"):
		var n := int(teil.right(1))
		s.call("_armposition", k, Vector3(-0.585 if n % 2 == 0 else 0.585, 0.015, -0.61 if n < 2 else 0.61), [138.0, 42.0, -138.0, -42.0][n], n)
	elif teil.begins_with("flanke_"):
		var x := -1.0 if teil == "flanke_l" else 1.0
		s.call("_flanke", k, x)
		s.call("_aufhaengung", k, x, false)
		s.call("_aufhaengung", k, x, true)
	return k.pop()


## Alles, was ausgehoehlt wird: Raeume samt Wandstaerke, Luken, Scheiben.
static func hollow(id: String) -> Array[AABB]:
	var out: Array[AABB] = []
	for q: Array in of(id).raeume:
		var b := AABB(q[1], q[2] - q[1])
		var g := 0.18
		if q[3] == "tuer":
			g = 0.1
		out.push_back(b.grow(g))
	for b: AABB in of(id).frei:
		out.push_back(b)
	return out
