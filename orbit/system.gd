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
## schiffe: [Art, Ring, Winkel]. mitte: was in der Feldmitte steht
const ORTE := [
	{"name": "Gürtel am Ringplaneten", "bei": "ringplanet", "text": "Hier hat alles angefangen. Dichtes Feld aus altem Frachtverkehr.",
		"himmel": [["ringplanet", 19.0, Vector3(-0.72, -0.18, -0.62)], ["eis", 1.6, Vector3(0.5, 0.35, -0.75)], ["vulkan", 1.2, Vector3(-0.2, 0.12, -0.95)]],
		"sonne": 0.9, "licht": 2.6, "farbe": Color(1.0, 0.94, 0.86), "schein": Color(0.85, 0.68, 0.5), "staub": Color(0.8, 0.75, 0.68), "dichte": 1.0,
		"mitte": "huette", "schiffe": [["kahn", 0, -0.55], ["platte", 0, 1.6], ["wrack:tanks", 0, 3.6], ["schlepper", 1, -0.2], ["wrack:heck", 1, 1.7], ["tender", 1, 4.0], ["wrack:rumpf", 2, 0.5], ["wrack:wohnring", 2, 3.3], ["platte", 1, 5.3], ["platte", 2, 1.9], ["platte", 2, 5.0], ["haendler:kontor", 1, 2.9]]},
	{"name": "Orbit um den Eismond", "bei": "eis", "text": "Eisernte. Der Ringplanet geht hinter dem Mond auf und unter.",
		"himmel": [["eis", 27.0, Vector3(0.1, -0.86, -0.5)], ["ringplanet", 7.0, Vector3(-0.85, 0.25, -0.45)]],
		"sonne": 0.9, "licht": 2.5, "farbe": Color(0.95, 0.96, 1.0), "schein": Color(0.6, 0.78, 1.0), "staub": Color(0.85, 0.94, 1.0), "dichte": 1.6,
		"mitte": "ding:od_eisfaenger", "schiffe": [["kahn", 0, 0.4], ["platte", 0, 2.4], ["platte", 0, 4.6], ["wrack:tanks", 1, 0.2], ["tender", 1, 2.9], ["wrack:wohnring", 2, 1.2], ["schlepper", 2, 4.4], ["platte", 1, 4.4], ["platte", 2, 2.8], ["haendler:kraemer", 1, 1.6]]},
	{"name": "Orbit um den Vulkanmond", "bei": "vulkan", "text": "Schwefelpumpen über der Glut. Gelber Staub, schlechte Sicht.",
		"himmel": [["vulkan", 25.0, Vector3(0.45, -0.72, -0.55)], ["ringplanet", 11.0, Vector3(-0.8, 0.3, -0.5)]],
		"sonne": 0.9, "licht": 2.4, "farbe": Color(1.0, 0.92, 0.78), "schein": Color(0.95, 0.8, 0.35), "staub": Color(0.95, 0.82, 0.35), "dichte": 2.2,
		"mitte": "ding:od_schwefelturm", "schiffe": [["tender", 0, 0.0], ["platte", 0, 2.2], ["wrack:heck", 0, 4.3], ["kahn", 1, 1.0], ["platte", 1, 3.4], ["wrack:tanks", 1, 5.2], ["schlepper", 2, 2.5], ["platte", 2, 0.6], ["platte", 2, 4.6]]},
	{"name": "Sonnenspiegel", "bei": "glut", "text": "So nah an der Sonne ist der Schatten des Planeten eine Erholung.",
		"himmel": [["glut", 21.0, Vector3(-0.35, -0.6, -0.72)]],
		"sonne": 4.2, "licht": 4.6, "farbe": Color(1.0, 0.97, 0.92), "schein": Color(1.0, 0.45, 0.2), "staub": Color(1.0, 0.85, 0.7), "dichte": 0.6,
		"mitte": "ding:od_spiegel", "schiffe": [["kahn", 0, 0.8], ["platte", 0, 3.0], ["platte", 0, 5.0], ["wrack:rumpf", 1, 0.0], ["tender", 1, 2.6], ["schlepper", 2, 4.0], ["platte", 1, 4.6], ["platte", 2, 1.0], ["platte", 2, 2.5]]},
	{"name": "Asteroidengürtel", "bei": "zwerg", "text": "Fels statt Schrott. Viel Verkehr, wenig Platz.",
		"himmel": [["zwerg", 9.0, Vector3(0.6, 0.1, -0.8)]],
		"sonne": 1.3, "licht": 2.8, "farbe": Color(1.0, 0.95, 0.88), "schein": Color(0.5, 0.48, 0.45), "staub": Color(0.62, 0.56, 0.5), "dichte": 1.8,
		"mitte": "ding:od_ringschuerfer", "schiffe": [["fels:asteroid_1", 0, 0.3], ["kahn", 0, 2.0], ["fels:asteroid_3", 0, 4.2], ["fels:asteroid_2", 1, 1.0], ["schlepper", 1, 2.7], ["fels:asteroid_5", 1, 4.6], ["wrack:heck", 2, 0.0], ["fels:asteroid_4", 2, 2.9], ["platte", 1, 0.0], ["platte", 2, 1.4], ["platte", 2, 4.4], ["haendler:tauschhof", 1, 3.7]]},
	{"name": "Relais am Rand", "bei": "eisriese", "text": "Die Sonne ist nur noch ein heller Stern. Ohne Lampe siehst du wenig.",
		"himmel": [["eisriese", 23.0, Vector3(0.55, 0.3, -0.78)]],
		"sonne": 0.35, "licht": 1.1, "farbe": Color(0.82, 0.9, 1.0), "schein": Color(0.35, 0.75, 0.85), "staub": Color(0.6, 0.8, 0.9), "dichte": 0.8,
		"mitte": "ding:od_relais", "schiffe": [["tender", 0, 0.2], ["platte", 0, 2.6], ["wrack:wohnring", 1, 1.2], ["kahn", 1, 3.7], ["wrack:tanks", 2, 5.0], ["platte", 0, 4.6], ["platte", 1, 5.4], ["platte", 2, 1.5], ["platte", 2, 3.2]]},
	{"name": "Grubenmond", "bei": "grube", "weite": 22.0, "text": "Ein Brocken von 50 Metern mit Tagebau, Bohrturm und Wohnkuppel. Du kannst darauf landen.",
		"himmel": [["wueste", 18.0, Vector3(-0.75, 0.12, -0.65)]],
		"sonne": 1.0, "licht": 2.7, "farbe": Color(1.0, 0.94, 0.85), "schein": Color(1.0, 0.55, 0.35), "staub": Color(0.85, 0.7, 0.55), "dichte": 1.0,
		"mitte": "mond:grube", "schiffe": [["kahn", 0, 0.3], ["platte", 0, 1.8], ["platte", 0, 4.4], ["schlepper", 1, 1.0], ["wrack:heck", 1, 3.6], ["platte", 1, 5.4], ["platte", 2, 2.2], ["wrack:tanks", 2, 4.6]]},
	{"name": "Frostmond", "bei": "frost", "weite": 22.0, "text": "Eisbohrung und Gewächshaus, dazwischen eine tiefe Spalte mit einem Steg.",
		"himmel": [["eisriese", 21.0, Vector3(0.7, 0.2, -0.68)]],
		"sonne": 0.4, "licht": 1.5, "farbe": Color(0.86, 0.93, 1.0), "schein": Color(0.4, 0.8, 0.9), "staub": Color(0.8, 0.93, 1.0), "dichte": 1.3,
		"mitte": "mond:frost", "schiffe": [["tender", 0, 0.6], ["platte", 0, 2.7], ["platte", 0, 5.0], ["wrack:rumpf", 1, 2.0], ["kahn", 1, 4.6], ["platte", 2, 0.4], ["platte", 2, 3.0], ["wrack:wohnring", 2, 5.0]]},
	{"name": "Hohlmond", "bei": "hohl", "weite": 24.0, "text": "Aufgebrochen und ausgehöhlt. Drinnen hängen Häuser um eine künstliche Sonne. Außen zieht er dich an, innen schwebst du.",
		"himmel": [["ozean", 19.0, Vector3(-0.5, 0.3, -0.8)], ["fels", 3.0, Vector3(0.75, 0.25, -0.6)]],
		"sonne": 1.4, "licht": 2.9, "farbe": Color(1.0, 0.95, 0.88), "schein": Color(0.45, 0.68, 1.0), "staub": Color(0.85, 0.85, 0.8), "dichte": 1.0,
		"mitte": "mond:hohl", "schiffe": [["kahn", 0, 0.0], ["platte", 0, 2.0], ["platte", 0, 3.9], ["schlepper", 1, 0.9], ["platte", 1, 2.9], ["wrack:tanks", 1, 4.9], ["platte", 2, 1.6], ["tender", 2, 3.6]]}]

const HAENDLER := {"kontor": "Kontor", "kraemer": "Krämer", "tauschhof": "Tauschhof"}
const EIGEN := Vector3(2.0, 1.8, 4.5)   ## Innenmass des eigenen Schiffs, halbe Kanten
const SCHIFFE := {"kahn": ["Kahn", Vector3(1.8, 1.6, 3.5), 40.0], "schlepper": ["Schlepper", Vector3(2.0, 1.8, 4.5), 60.0], "tender": ["Tender", Vector3(1.8, 1.6, 3.5), 40.0]}
