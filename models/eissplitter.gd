extends RefCounted
## Eissplitter fuer orbit/eisregen.gd: drei Formen, etwa 1 m lang entlang Z, Spitze nach -Z. Kantig, damit jede Flaeche einzeln steht.
## frei() macht aus jedem Startwert einen eigenen Splitter, bruch() zerlegt eine Form in Stuecke, die genau wieder zusammenpassen.

const FARBE := Color("cfeaf5")
## Seiten, Radius, Flachheit, Ringe [z, Anteil am Radius], Startwert
const FORMEN := {
	"eis_nadel": [5, 0.12, 0.5, [[-0.5, 0.0], [-0.12, 0.8], [0.22, 1.0], [0.5, 0.12]], 11],
	"eis_keil": [6, 0.24, 0.42, [[-0.5, 0.05], [-0.2, 0.75], [0.1, 1.0], [0.36, 0.7], [0.5, 0.25]], 23],
	"eis_brocken": [7, 0.36, 0.75, [[-0.5, 0.15], [-0.3, 0.7], [0.0, 1.0], [0.28, 0.85], [0.48, 0.3]], 37]}


static func ids() -> PackedStringArray:
	return PackedStringArray(FORMEN.keys())


static func build(id: String) -> MeshKit:
	return frei(id, FORMEN[id][4])


## Dieselbe Art mit anderem Startwert: jedes Mal ein anderer Splitter
static func frei(id: String, samen: int) -> MeshKit:
	var q: Array = FORMEN[id]
	var k := MeshKit.new()
	var n := _netz(samen, q[0], q[1], q[2], q[3])
	k.mat(FARBE, 0.0, 0.88).raw(n[0], n[1], 8.0)
	return k


## Bruchstuecke: [Netz um den eigenen Schwerpunkt, Schwerpunkt im Splitter, groesster Halbmesser]. Zur Spitze hin feiner, dort trifft er auf.
static func bruch(id: String, stuecke: int) -> Array:
	var q: Array = FORMEN[id]
	var n := _netz(q[4], q[0], q[1], q[2], q[3])
	var ganz: Array[PackedVector3Array] = []
	for i in range(0, n[1].size(), 3):
		ganz.push_back(PackedVector3Array([n[0][n[1][i]], n[0][n[1][i + 1]], n[0][n[1][i + 2]]]))
	var w := RandomNumberGenerator.new()
	w.seed = int(q[4]) * 7 + stuecke
	var keime := PackedVector3Array()
	for i in stuecke:
		var z := -0.5 + pow((i + w.randf_range(0.2, 0.8)) / stuecke, 1.35)
		keime.push_back(Vector3(w.randf_range(-0.6, 0.6) * q[1], w.randf_range(-0.6, 0.6) * q[1] * q[2], z))
	var out := []
	for s: Array[PackedVector3Array] in Bruch.zerlegen(ganz, keime):
		var m := Bruch.masse(s)
		if m[1] < 1e-6:
			continue
		var k := MeshKit.new()
		k.mat(FARBE, 0.0, 0.88)
		Bruch.ablegen(k, s, m[0])
		var r := 0.0
		for f in s:
			for p in f:
				r = maxf(r, p.distance_to(m[0]))
		out.push_back([k, m[0], r])
	return out


static func _netz(samen: int, seiten: int, r: float, flach: float, ringe: Array) -> Array:
	var w := RandomNumberGenerator.new()
	w.seed = samen
	var pts := PackedVector3Array()
	var idx := PackedInt32Array()
	for q: Array in ringe:
		var dreh := w.randf_range(-0.25, 0.25)
		for s in seiten:
			var a := TAU * s / seiten + dreh
			var rr: float = r * float(q[1]) * w.randf_range(0.72, 1.2)
			pts.push_back(Vector3(cos(a) * rr, sin(a) * rr * flach, float(q[0]) + w.randf_range(-0.05, 0.05)))
	for j in ringe.size() - 1:
		for s in seiten:
			var a := j * seiten + s
			var b := j * seiten + (s + 1) % seiten
			idx.append_array([a, a + seiten, b, b, a + seiten, b + seiten])
	for e in 2:
		var j := 0 if e == 0 else (ringe.size() - 1) * seiten
		pts.push_back(Vector3(0, 0, -0.56 if e == 0 else 0.53))
		for s in seiten:
			idx.append_array([pts.size() - 1, j + s, j + (s + 1) % seiten] if e == 0 else [pts.size() - 1, j + (s + 1) % seiten, j + s])
	return [pts, idx]
