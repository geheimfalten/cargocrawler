extends RefCounted
## Das Sonnensystem zum Ausprobieren. Alle Namen sind Arbeitstitel, die Geschichte gehoert dem Autor.
##
## KOERPER fuer die Karte: Modell, Radius und Bahn in Karteneinheiten, Umlauf in Sekunden, um wen er kreist.
## ORTE zum Hinfliegen: was am Himmel steht, wie Sonne und Staub aussehen, was auf den Ringen faehrt.

const KOERPER := {
	"glut": {"netz": "hk_glutplanet", "r": 0.55, "bahn": 6.0, "takt": 70.0, "um": "", "luft": Color(1.0, 0.45, 0.15, 0.35), "glut": 1.0},
	"ozean": {"netz": "hk_ozeanplanet", "r": 0.9, "bahn": 10.5, "takt": 130.0, "um": "", "luft": Color(0.35, 0.65, 1.0, 1.0)},
	"fels": {"netz": "hk_felsmond", "r": 0.26, "bahn": 1.7, "takt": 24.0, "um": "ozean", "luft": Color(0, 0, 0, 0)},
	"wueste": {"netz": "hk_wuestenplanet", "r": 0.75, "bahn": 15.0, "takt": 200.0, "um": "", "luft": Color(1.0, 0.6, 0.4, 0.5)},
	"zwerg": {"netz": "hk_zwerg", "r": 0.42, "bahn": 20.0, "takt": 300.0, "um": "", "luft": Color(0, 0, 0, 0)},
	"ringplanet": {"netz": "hk_ringplanet", "r": 2.1, "bahn": 28.0, "takt": 460.0, "um": "", "luft": Color(0.95, 0.8, 0.6, 0.55), "ring": true},
	"vulkan": {"netz": "hk_vulkanmond", "r": 0.36, "bahn": 6.0, "takt": 40.0, "um": "ringplanet", "luft": Color(0.9, 0.85, 0.3, 0.35), "glut": 0.6},
	"eis": {"netz": "hk_eismond", "r": 0.42, "bahn": 7.4, "takt": 62.0, "um": "ringplanet", "luft": Color(0.6, 0.85, 1.0, 0.3)},
	"eisriese": {"netz": "hk_eisriese", "r": 1.5, "bahn": 38.0, "takt": 800.0, "um": "", "luft": Color(0.55, 0.9, 1.0, 0.9)},
	"grube": {"netz": "mo_grube", "masse": 26.0, "r": 0.2, "bahn": 1.6, "takt": 21.0, "um": "wueste", "luft": Color(0, 0, 0, 0)},
	"hohl": {"netz": "mo_hohl", "masse": 28.0, "r": 0.22, "bahn": 2.5, "takt": 36.0, "um": "ozean", "luft": Color(0, 0, 0, 0)},
	"frost": {"netz": "mo_frost", "masse": 26.0, "r": 0.28, "bahn": 2.9, "takt": 33.0, "um": "eisriese", "luft": Color(0, 0, 0, 0)}}

## himmel: [Koerper, Winkelradius in Grad, Richtung]. Der erste wirft den Schatten.
## schiffe: [Art, Ring, Winkel]. mitte: was in der Feldmitte steht. Die Anselm Frey steht nicht dort, sie kreist auf Ring 3
const ORTE := [
	{"name": "Gürtel am Ringplaneten", "bei": "ringplanet", "text": "Hier hat alles angefangen. Dichtes Feld aus altem Frachtverkehr.",
		"himmel": [["ringplanet", 19.0, Vector3(-0.72, -0.18, -0.62)], ["eis", 1.6, Vector3(0.5, 0.35, -0.75)], ["vulkan", 1.2, Vector3(-0.2, 0.12, -0.95)]],
		"sonne": 0.9, "licht": 2.6, "farbe": Color(1.0, 0.94, 0.86), "schein": Color(0.85, 0.68, 0.5), "staub": Color(0.8, 0.75, 0.68), "dichte": 1.0,
		"mitte": "anselm", "schiffe": [["kahn", 4, 0.13], ["platte", 4, -0.12], ["wrack:tanks", 4, 1.2], ["schlepper", 2, 1.6], ["wrack:heck", 2, 4.1], ["tender", 4, 2.5], ["wrack:rumpf", 2, 0.5], ["wrack:wohnring", 2, 3.3], ["platte", 4, 3.8], ["platte", 2, 0.16], ["platte", 2, 5.0], ["bord:kontor", 4, 5.45], ["bord:eigner", 2, -0.1], ["platte", 1, 0.4], ["platte", 0, 3.0], ["wrack:bruecke", 4, 4.6], ["wrack:zug", 2, 2.45], ["bord:werftschiff", 4, 1.85]]},
	{"name": "Orbit um den Eismond", "bei": "eis", "text": "Eisernte. Der Ringplanet geht hinter dem Mond auf und unter. Der Mond wirft immer wieder Splitter herauf.",
		"eisregen": {"pause": [45.0, 85.0], "dauer": 12.0, "rate": 11.0, "tempo": 17.0}, # siehe eisregen.gd: s, s, Splitter je s, m/s
		"himmel": [["eis", 27.0, Vector3(0.1, -0.86, -0.5)], ["ringplanet", 7.0, Vector3(-0.85, 0.25, -0.45)]],
		"sonne": 0.9, "licht": 2.5, "farbe": Color(0.95, 0.96, 1.0), "schein": Color(0.6, 0.78, 1.0), "staub": Color(0.85, 0.94, 1.0), "dichte": 1.6,
		"mitte": "ding:od_eisfaenger", "schiffe": [["kahn", 0, 0.4], ["platte", 0, 2.4], ["platte", 0, 4.6], ["wrack:tanks", 1, 0.2], ["tender", 1, 2.9], ["wrack:wohnring", 2, 1.2], ["schlepper", 2, 4.4], ["platte", 1, 4.4], ["platte", 2, 2.8], ["bord:kraemer", 1, 1.6], ["bord:tanker", 2, 5.9], ["wrack:treibhaus", 2, 3.6], ["wrack:kapsel", 1, 5.3], ["fels:asteroid_eis", 2, 0.4]]},
	{"name": "Orbit um den Vulkanmond", "bei": "vulkan", "text": "Schwefelpumpen über der Glut. Gelber Staub, schlechte Sicht.",
		"himmel": [["vulkan", 25.0, Vector3(0.45, -0.72, -0.55)], ["ringplanet", 11.0, Vector3(-0.8, 0.3, -0.5)]],
		"sonne": 0.9, "licht": 2.4, "farbe": Color(1.0, 0.92, 0.78), "schein": Color(0.95, 0.8, 0.35), "staub": Color(0.95, 0.82, 0.35), "dichte": 2.2,
		"mitte": "ding:od_schwefelturm", "schiffe": [["tender", 0, 0.0], ["platte", 0, 2.2], ["wrack:heck", 0, 4.3], ["kahn", 1, 1.0], ["platte", 1, 3.4], ["wrack:tanks", 1, 5.2], ["schlepper", 2, 2.5], ["platte", 2, 0.6], ["platte", 2, 4.6], ["bord:bauart_a", 2, 5.7], ["wrack:reaktor", 2, 1.5], ["wrack:bruecke", 1, 2.2]]},
	{"name": "Sonnenspiegel", "bei": "glut", "text": "So nah an der Sonne ist der Schatten des Planeten eine Erholung.",
		"himmel": [["glut", 21.0, Vector3(-0.35, -0.6, -0.72)]],
		"sonne": 4.2, "licht": 4.6, "farbe": Color(1.0, 0.97, 0.92), "schein": Color(1.0, 0.45, 0.2), "staub": Color(1.0, 0.85, 0.7), "dichte": 0.6,
		"mitte": "ding:od_spiegel", "schiffe": [["kahn", 0, 0.8], ["platte", 0, 3.0], ["platte", 0, 5.0], ["wrack:rumpf", 1, 0.0], ["tender", 1, 2.6], ["schlepper", 2, 4.0], ["platte", 1, 4.6], ["platte", 2, 1.0], ["platte", 2, 2.5], ["bord:labor", 1, 1.3], ["wrack:kapsel", 2, 5.2], ["wrack:treibhaus", 1, 3.6]]},
	{"name": "Asteroidengürtel", "bei": "zwerg", "text": "Fels statt Schrott. Viel Verkehr, wenig Platz.",
		"himmel": [["zwerg", 9.0, Vector3(0.6, 0.1, -0.8)]],
		"sonne": 1.3, "licht": 2.8, "farbe": Color(1.0, 0.95, 0.88), "schein": Color(0.5, 0.48, 0.45), "staub": Color(0.62, 0.56, 0.5), "dichte": 1.8,
		"mitte": "ding:od_ringschuerfer", "schiffe": [["fels:asteroid_1", 0, 0.3], ["kahn", 0, 2.0], ["fels:asteroid_3", 0, 4.2], ["fels:asteroid_2", 1, 1.0], ["schlepper", 1, 2.7], ["fels:asteroid_5", 1, 4.6], ["wrack:heck", 2, 0.0], ["fels:asteroid_4", 2, 2.9], ["platte", 1, 0.0], ["platte", 2, 1.4], ["platte", 2, 4.4], ["bord:tauschhof", 1, 3.7], ["bord:bergung", 2, 5.35], ["wrack:zug", 2, 2.2], ["wrack:hangar", 2, 3.65]]},
	{"name": "Relais am Rand", "bei": "eisriese", "text": "Die Sonne ist nur noch ein heller Stern. Ohne Lampe siehst du wenig. Was von weiter draußen zurückkommt, treibt zuerst hier an.",
		"himmel": [["eisriese", 23.0, Vector3(0.55, 0.3, -0.78)]],
		"sonne": 0.35, "licht": 1.1, "farbe": Color(0.82, 0.9, 1.0), "schein": Color(0.35, 0.75, 0.85), "staub": Color(0.6, 0.8, 0.9), "dichte": 0.8,
		"mitte": "ding:od_relais", "schiffe": [["tender", 0, 0.2], ["platte", 0, 2.6], ["bord:bergung_jenseits", 1, 1.2], ["kahn", 1, 3.7], ["bord:tanker_jenseits", 2, 5.0], ["platte", 0, 4.6], ["bord:vermesser_jenseits", 1, 5.4], ["platte", 2, 1.5], ["platte", 2, 3.2], ["bord:vermesser", 1, 2.45], ["bord:traeger_jenseits", 2, 4.1], ["bord:geologe_jenseits", 2, 0.4], ["bord:raetsel", 2, 2.35]]},
	{"name": "Grubenmond", "bei": "grube", "weite": 22.0, "text": "Ein Brocken von 50 Metern mit Tagebau, Bohrturm und Wohnkuppel. Du kannst darauf landen.",
		"himmel": [["wueste", 18.0, Vector3(-0.75, 0.12, -0.65)]],
		"sonne": 1.0, "licht": 2.7, "farbe": Color(1.0, 0.94, 0.85), "schein": Color(1.0, 0.55, 0.35), "staub": Color(0.85, 0.7, 0.55), "dichte": 1.0,
		"mitte": "mond:grube", "schiffe": [["kahn", 0, 0.3], ["platte", 0, 1.8], ["platte", 0, 4.4], ["schlepper", 1, 1.0], ["wrack:heck", 1, 3.6], ["platte", 1, 5.4], ["platte", 2, 2.2], ["wrack:zug", 2, 4.6], ["bord:geologe", 2, 0.25], ["wrack:hangar", 2, 3.4], ["wrack:reaktor", 1, 2.3], ["bord:abbau", 2, 5.55]]},
	{"name": "Frostmond", "bei": "frost", "weite": 22.0, "text": "Eisbohrung und Gewächshaus, dazwischen eine tiefe Spalte mit einem Steg.",
		"himmel": [["eisriese", 21.0, Vector3(0.7, 0.2, -0.68)]],
		"sonne": 0.4, "licht": 1.5, "farbe": Color(0.86, 0.93, 1.0), "schein": Color(0.4, 0.8, 0.9), "staub": Color(0.8, 0.93, 1.0), "dichte": 1.3,
		"mitte": "mond:frost", "schiffe": [["tender", 0, 0.6], ["platte", 0, 2.7], ["platte", 0, 5.0], ["wrack:rumpf", 1, 2.0], ["kahn", 1, 4.6], ["platte", 2, 0.4], ["platte", 2, 3.0], ["wrack:treibhaus", 2, 5.0], ["bord:traeger", 1, 0.15], ["wrack:kapsel", 1, 3.3], ["wrack:hangar", 2, 1.7]]},
	{"name": "Hohlmond", "bei": "hohl", "weite": 24.0, "text": "Aufgebrochen und ausgehöhlt. Drinnen hängen Häuser um eine künstliche Sonne. Außen zieht er dich an, innen schwebst du.",
		"himmel": [["ozean", 19.0, Vector3(-0.5, 0.3, -0.8)], ["fels", 3.0, Vector3(0.75, 0.25, -0.6)]],
		"sonne": 1.4, "licht": 2.9, "farbe": Color(1.0, 0.95, 0.88), "schein": Color(0.45, 0.68, 1.0), "staub": Color(0.85, 0.85, 0.8), "dichte": 1.0,
		"mitte": "mond:hohl", "schiffe": [["kahn", 0, 0.0], ["platte", 0, 2.0], ["platte", 0, 3.9], ["schlepper", 1, 0.9], ["platte", 1, 2.9], ["wrack:tanks", 1, 4.9], ["platte", 2, 1.6], ["tender", 2, 3.6], ["bord:pruefschiff", 2, 5.7], ["wrack:bruecke", 2, 4.7], ["wrack:zug", 2, 2.6]]}]

## Orte, die man hier betritt: jeder hat eine eigene Szene (main.gd ORTE), im Orbit steht dafuer ein kleines Schiff mit Luke.
## auf: Modelle [Name, Seite, quer, laengs], damit man sie von weitem unterscheidet. o: auf dem Dach, h: am Heck, v: am Bug
const BORD := {
	"wrack": {"name": "Wrack der Anselm Frey", "schild": "ANSELM FREY"},
	"eigner": {"name": "Dein Schiff", "schild": "DOCK", "auf": [["dock_ring", "v", 0.0, 0.0]]},
	"kontor": {"name": "Kontor", "schild": "KONTOR", "haendler": true},
	"kraemer": {"name": "Krämer", "schild": "KRAEMER", "haendler": true},
	"tauschhof": {"name": "Tauschhof", "schild": "TAUSCHHOF", "haendler": true},
	"tanker": {"name": "Tanker", "schild": "TANKER", "auf": [["f_tank_gross", "o", -1.17, 0.0], ["f_tank_gross", "o", 1.17, 0.0]]},
	"bauart_a": {"name": "Frachter nach Bauart Anselm", "schild": "FRACHTER", "auf": [["ct_container_rot", "o", 0.0, 0.0], ["bs_triebwerk", "h", 0.0, 0.0]]},
	"traeger": {"name": "Containerträger", "schild": "CONTAINER", "auf": [["ct_container_blau", "o", -1.32, 0.0], ["ct_container_gelb", "o", 1.32, 0.0]]},
	"bergung": {"name": "Bergungsschiff", "schild": "BERGUNG", "auf": [["bs_kranarm", "o", 0.0, 0.0]]},
	"vermesser": {"name": "Vermessungsboot", "schild": "VERMESSUNG", "auf": [["vm_parabol", "v", 0.0, 0.0], ["vm_solarfluegel", "o", 0.0, 1.5]]},
	"geologe": {"name": "Geologieschiff", "schild": "GEOLOGIE", "auf": [["ge_bohrturm", "o", 0.0, -1.0]]},
	"labor": {"name": "Laborschiff", "schild": "LABOR", "auf": [["lb_gewaechskuppel", "o", 0.0, 0.0]]},
	"pruefschiff": {"name": "Prüfschiff", "schild": "PRUEFSCHIFF", "auf": [["c_antennenreihe", "o", 0.0, -2.0], ["c_antennenreihe", "o", 0.0, 2.0]]},
	"raetsel": {"name": "Rätselschiff", "schild": "RAETSELSCHIFF", "auf": [["ct_container_rot", "o", 0.0, 0.0]]},
	"abbau": {"name": "Abbaustation", "schild": "ABBAU", "auf": [["ge_bohrturm", "o", 0.0, 1.0]]},
	"werftschiff": {"name": "Werftschiff", "schild": "WERFTSCHIFF", "auf": [["ut_container_halb", "o", 0.0, 1.6], ["ut_greifarm_klein", "o", 0.0, -2.0]]},
	# von jenseits zurueck (world/jenseits.gd)
	"tanker_jenseits": {"name": "Die Ebbe", "schild": "EBBE", "auf": [["jb_salzriff", "o", 0.0, 0.0]]},
	"traeger_jenseits": {"name": "Das Zwischenlager", "schild": "ZW-LAGER", "auf": [["jb_schachtel", "o", 0.0, 0.0]]},
	"bergung_jenseits": {"name": "Die Zugabe", "schild": "ZUGABE", "auf": [["jb_gabelkranz", "o", 0.0, 0.0]]},
	"geologe_jenseits": {"name": "Der junge Stein", "schild": "STEIN", "auf": [["jb_schichtkeil", "o", 0.0, 0.0]]},
	"vermesser_jenseits": {"name": "Das kleine Wetter", "schild": "WETTER", "auf": [["jb_wetterring", "o", 0.0, 0.0]]}}
const BORD_INNEN := Vector3(2.2, 1.8, 4.2)
const EIGEN := Vector3(2.0, 1.8, 4.5)   ## Innenmass des eigenen Schiffs, halbe Kanten
const SCHIFFE := {"kahn": ["Kahn", Vector3(1.8, 1.6, 3.5), 40.0], "schlepper": ["Schlepper", Vector3(2.0, 1.8, 4.5), 60.0], "tender": ["Tender", Vector3(1.8, 1.6, 3.5), 40.0]}


## Was auf den Ringen faehrt. Fliegt das eigene Schiff schon, liegt es nicht mehr im Dock.
static func schiffe(nr: int, flug: bool) -> Array:
	return (ORTE[nr].schiffe as Array).filter(func(q: Array) -> bool: return not (flug and q[0] == "bord:eigner"))


## Welche Orte man bei diesem Ziel betreten kann
static func an_bord(nr: int, flug: bool) -> Array:
	var out := ["wrack"] if ORTE[nr].mitte == "anselm" else []
	for q: Array in schiffe(nr, flug):
		if String(q[0]).begins_with("bord:"):
			out.push_back(String(q[0]).get_slice(":", 1))
	return out


## Bei welchem Ziel ein Ort liegt, -1: bei keinem
static func wo(ort: String, flug: bool) -> int:
	for nr in ORTE.size():
		if an_bord(nr, flug).has(ort):
			return nr
	return -1


## Aufbauten eines Schiffs zum Betreten. -> [[Modell, Platz, halbe Masse, Mitte des Modells]], gerechnet ab der Aussenwand h
static func aufbauten(ort: String, h: Vector3) -> Array:
	var out := []
	for q: Array in BORD[ort].get("auf", []):
		var b: AABB = (load("res://assets/meshes/%s.res" % q[0]) as Mesh).get_aabb()
		var at := Vector3(q[2], h.y - b.position.y, q[3])
		if q[1] == "h":
			at = Vector3(q[2], 0, h.z - b.position.z)
		elif q[1] == "v":
			at = Vector3(q[2], 0, -h.z - b.end.z)
		out.push_back([q[0], at, b.size * 0.5, b.get_center()])
	return out
