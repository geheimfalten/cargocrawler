extends RefCounted
## Eissplitter fuer orbit/eisregen.gd: drei Formen, etwa 1 m lang entlang Z, Spitze nach -Z. Kantig, damit jede Flaeche einzeln blitzt.

static func ids() -> PackedStringArray:
	return ["eis_nadel", "eis_keil", "eis_brocken"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"eis_nadel": _kristall(k, 11, 5, 0.12, 0.5, [[-0.5, 0.0], [-0.12, 0.8], [0.22, 1.0], [0.5, 0.12]])
		"eis_keil": _kristall(k, 23, 6, 0.24, 0.42, [[-0.5, 0.05], [-0.2, 0.75], [0.1, 1.0], [0.36, 0.7], [0.5, 0.25]])
		"eis_brocken": _kristall(k, 37, 7, 0.36, 0.75, [[-0.5, 0.15], [-0.3, 0.7], [0.0, 1.0], [0.28, 0.85], [0.48, 0.3]])
	return k


static func _kristall(k: MeshKit, samen: int, seiten: int, r: float, flach: float, ringe: Array) -> void:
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
	k.mat(Color("cfeaf5"), 0.0, 0.1).raw(pts, idx, 8.0)
