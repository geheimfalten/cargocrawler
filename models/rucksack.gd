extends RefCounted
## Arbeitsrucksaecke. Schnittmasse in Millimetern.
## Alle Einzelteile behalten ihren lokalen Drehpunkt.
## -Z Kopf, +Z Schwanz, +Y vom Ruecken weg.

const MM := Vector3(0.001, 0.001, 0.001)
const MARDER := 0
const PIP := 1
const MOKKA := 2

const FUTTER := Color("242b30")
const TIEFE := Color("171e23")
const EISEN := Color("555d60")
const STAHL := Color("a6ada9")
const MESSING := Color("bc9558")
const LEDER := Color("805338")
const LEDER_DUNKEL := Color("503728")
const REFLEX := Color("c2c9c5")
const EMAILLE := Color("d9dfcf")
const EMAILLE_RAND := Color("294c60")
const KORK := Color("c69659")
const ROT := Color("c74734")


static func ids() -> PackedStringArray:
	return [
		"marder_sack", "marder_klappe", "marder_riemen",
		"marder_anhaenger", "marder_gurt",
		"pip_sack", "pip_klappe", "pip_riemen",
		"pip_anhaenger", "pip_gurt",
		"mokka_sack", "mokka_klappe", "mokka_riemen",
		"mokka_anhaenger", "mokka_gurt"
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, MM)
	match id:
		"marder_sack": _marder_sack(k)
		"marder_klappe": _marder_klappe(k)
		"marder_riemen": _marder_riemen(k)
		"marder_anhaenger": _marder_anhaenger(k)
		"marder_gurt": _marder_gurt(k)
		"pip_sack": _pip_sack(k)
		"pip_klappe": _pip_klappe(k)
		"pip_riemen": _pip_riemen(k)
		"pip_anhaenger": _pip_anhaenger(k)
		"pip_gurt": _pip_gurt(k)
		"mokka_sack": _mokka_sack(k)
		"mokka_klappe": _mokka_klappe(k)
		"mokka_riemen": _mokka_riemen(k)
		"mokka_anhaenger": _mokka_anhaenger(k)
		"mokka_gurt": _mokka_gurt(k)
	k.pop()
	return k


# ---------------------------------------------------------------------------
# Stoffe und Beschlaege
# ---------------------------------------------------------------------------

static func _stoff(f: int) -> Color:
	match f:
		MARDER: return Color("69879b")
		PIP: return Color("df5938")
		_: return Color("286451")


static func _hell(f: int) -> Color:
	match f:
		MARDER: return Color("87a1af")
		PIP: return Color("f17b43")
		_: return Color("407c65")


static func _dunkel(f: int) -> Color:
	match f:
		MARDER: return Color("405b70")
		PIP: return Color("a73d2b")
		_: return Color("173f36")


static func _rand(f: int) -> Color:
	match f:
		MARDER: return Color("394e5c")
		PIP: return Color("343f45")
		_: return Color("e58370")


static func _faden(f: int) -> Color:
	match f:
		MARDER: return Color("eee0bb")
		PIP: return Color("ffe2aa")
		_: return Color("f2aa8e")


static func _bandfarbe(f: int) -> Color:
	match f:
		MARDER: return Color("4a5355")
		PIP: return Color("334951")
		_: return Color("214b40")


static func _metall(f: int) -> Color:
	return MESSING if f == MOKKA else STAHL


static func _tuch(k: MeshKit, c: Color) -> void:
	k.mat(c, 0.0, 0.85)


static func _schnalle(k: MeshKit, f: int, w: float, h: float, d: float) -> void:
	var r := minf(w, h) * 0.19
	var b := minf(w, h) * 0.148
	k.mat(_metall(f), 0.8, 0.38)
	k.frame(
		MeshKit.round_rect(w, h, r, 2),
		MeshKit.round_rect(w - 2.0 * b, h - 2.0 * b, r * 0.55, 2),
		d
	)
	k.mat(EISEN, 0.8, 0.43)
	k.box(Vector3(w - b, b * 1.15, d + 0.8), 0.75)


static func _knopf(k: MeshKit, p: Vector3, r: float, c: Color) -> void:
	# Aufgesetzter Zweilochknopf in der XY-Ebene.
	k.push(p, Vector3(90, 0, 0))
	k.mat(c, 0.0, 0.49)
	k.cyl(r, 4.0, 12, 1.0)
	k.mat(Color("5b4938"), 0.0, 0.85)
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * r * 0.29, 2.4, 0))
		k.cyl(r * 0.135, 1.0, 6, 0.0)
		k.pop()
	_tuch(k, Color("f5e1b5"))
	k.box(Vector3(r * 0.62, 1.3, 1.5), 0.0, Vector3(0, 3.1, 0))
	k.pop()


static func _stiche(k: MeshKit, a: Vector3, b: Vector3, n: int, dicke: float) -> void:
	var v := b - a
	var schritt := v.length() / float(n)
	k.push_dir((a + b) * 0.5, v)
	for i: int in n:
		var y := (float(i) + 0.5 - float(n) * 0.5) * schritt
		k.box(Vector3(dicke, schritt * 0.58, dicke), 0.0, Vector3(0, y, 0))
	k.pop()


# Ein gewebtes Band mit leicht gerundeten Webkanten.
# quer ist die Breitenrichtung, aussen liegt auf quer x Laufrichtung.
static func _band(
	k: MeshKit, pfad: PackedVector3Array, quer: Vector3,
	breite: float, dicke: float, farbe: Color
) -> void:
	_tuch(k, farbe)
	var q := quer.normalized()
	var m := pfad.size()
	var w := breite * 0.5
	var d := dicke * 0.5
	var e := minf(d * 0.75, w * 0.18)
	var profil := PackedVector2Array([
		Vector2(-w + e, d), Vector2(w - e, d),
		Vector2(w, d - e), Vector2(w, -d + e),
		Vector2(w - e, -d), Vector2(-w + e, -d),
		Vector2(-w, -d + e), Vector2(-w, d - e)
	])
	var punkte := PackedVector3Array()
	var ids_band := PackedInt32Array()
	for i: int in m:
		var t := (pfad[mini(i + 1, m - 1)] - pfad[maxi(0, i - 1)]).normalized()
		var n := q.cross(t).normalized()
		var u := t.cross(n).normalized()
		for j: int in 8:
			var a := profil[j]
			var p := pfad[i] + u * a.x + n * a.y
			var nx := signf(a.x) * (0.32 if j in [0, 1, 4, 5] else 0.94)
			var ny := signf(a.y) * (0.94 if j in [0, 1, 4, 5] else 0.32)
			punkte.push_back(p)
			ids_band.push_back(k.vert(p, (u * nx + n * ny).normalized()))
	for i: int in m - 1:
		for j: int in 8:
			var a := i * 8 + j
			var b := i * 8 + (j + 1) % 8
			k.quad(ids_band[a], ids_band[b], ids_band[b + 8], ids_band[a + 8])
	for ende: int in [0, m - 1]:
		var tn := (pfad[ende] - pfad[1 if ende == 0 else m - 2]).normalized()
		var mitte := k.vert(pfad[ende], tn)
		for j: int in 8:
			var a := ende * 8 + j
			var b := ende * 8 + (j + 1) % 8
			k.tri(mitte, k.vert(punkte[a], tn), k.vert(punkte[b], tn))


# ---------------------------------------------------------------------------
# Sack. Geschlossene Folge von Querschnitten vom Futter zum hinteren Boden.
# ---------------------------------------------------------------------------

static func _marder_sack(k: MeshKit) -> void:
	_sack(k, MARDER, 300.0, 170.0, 380.0)


static func _pip_sack(k: MeshKit) -> void:
	_sack(k, PIP, 210.0, 130.0, 260.0)


static func _mokka_sack(k: MeshKit) -> void:
	_sack(k, MOKKA, 240.0, 130.0, 230.0)


static func _weich(x: float, exponent: float) -> float:
	return signf(x) * pow(absf(x), exponent)


static func _schnitt(
	f: int, w: float, h: float, l: float,
	row: Vector4, a: float, falten: float
) -> Vector3:
	var x := _weich(cos(a), 0.57)
	var y := _weich(sin(a), 0.60)
	var t := (row.x + l * 0.5) / l
	var phase := float(f) * 1.7
	var zug := sin(5.0 * a + 8.0 * t + phase) * 1.25
	zug += sin(9.0 * a - 13.0 * t + phase) * 0.65
	zug += sin(4.0 * a + 24.0 * t) * 0.95
	var rille := exp(-pow((t - 0.265 - 0.034 * sin(3.0 * a)) / 0.035, 2.0))
	rille += exp(-pow((t - 0.768 + 0.036 * cos(2.0 * a)) / 0.042, 2.0))
	var einzug := falten * (zug - 3.6 * rille)
	var xx := x * (w * 0.5 - 17.0) * row.y
	var yy := y * (h * 0.5 - 14.0) * row.z + row.w
	xx += x * einzug
	yy += y * einzug * smoothstep(-0.88, 0.2, y)
	return Vector3(xx, yy, row.x)


static func _sack(k: MeshKit, f: int, w: float, h: float, l: float) -> void:
	var vorne := -l * 0.5
	var hinten := l * 0.5
	var oben := h * 0.5
	var unten := -oben
	var rows: Array[Vector4] = [
		Vector4(vorne + 30.0, 0.25, 0.24, 0),
		Vector4(vorne + 29.5, 0.60, 0.58, 0),
		Vector4(vorne + 26.0, 0.79, 0.76, 0),
		Vector4(vorne + 18.0, 0.85, 0.82, 0),
		Vector4(vorne + 7.0, 0.86, 0.84, 0),
		Vector4(vorne + 1.5, 0.89, 0.88, 0),
		Vector4(vorne, 0.935, 0.95, 0),
		Vector4(vorne + 2.0, 0.975, 1.015, 0),
		Vector4(vorne + 7.0, 1.0, 1.045, 0),
		Vector4(vorne + 15.0, 0.987, 1.015, 0),
		Vector4(vorne + l * 0.10, 0.968, 0.982, 0),
		Vector4(vorne + l * 0.17, 0.985, 0.995, 0),
		Vector4(vorne + l * 0.23, 1.0, 1.0, 0),
		Vector4(vorne + l * 0.27, 0.997, 0.987, 0),
		Vector4(vorne + l * 0.31, 1.0, 1.0, 0),
		Vector4(vorne + l * 0.42, 0.995, 1.008, 0),
		Vector4(vorne + l * 0.54, 1.0, 1.0, 0),
		Vector4(vorne + l * 0.66, 0.993, 0.999, 0),
		Vector4(vorne + l * 0.73, 1.0, 0.995, 0),
		Vector4(vorne + l * 0.77, 0.985, 0.98, 0),
		Vector4(vorne + l * 0.82, 0.99, 0.995, 0),
		Vector4(hinten - 25.0, 0.967, 0.975, -1),
		Vector4(hinten - 12.0, 0.915, 0.914, -1),
		Vector4(hinten - 4.0, 0.82, 0.82, -1),
		Vector4(hinten, 0.66, 0.65, -1),
		Vector4(hinten, 0.32, 0.31, -1)
	]
	var n := 32
	var punkte := PackedVector3Array()
	for i: int in rows.size():
		var gewicht := smoothstep(8.0, 12.0, float(i))
		gewicht *= 1.0 - smoothstep(20.0, 24.0, float(i))
		for j: int in n:
			var a := TAU * float(j) / float(n)
			punkte.push_back(_schnitt(f, w, h, l, rows[i], a, gewicht))

	var normalen := PackedVector3Array()
	for i: int in rows.size():
		for j: int in n:
			var u := punkte[i * n + (j + 1) % n] - punkte[i * n + (j + n - 1) % n]
			var v := punkte[mini(i + 1, rows.size() - 1) * n + j]
			v -= punkte[maxi(0, i - 1) * n + j]
			normalen.push_back(u.cross(v).normalized())

	for i: int in rows.size() - 1:
		for j: int in n:
			var a := i * n + j
			var b := i * n + (j + 1) % n
			var c := b + n
			var d := a + n
			var sy := sin(TAU * (float(j) + 0.5) / float(n))
			if i < 2:
				_tuch(k, TIEFE)
			elif i < 5:
				_tuch(k, FUTTER)
			elif i < 9:
				_tuch(k, _rand(f))
			elif f == MARDER and (sy < -0.69 or i >= 22):
				k.mat(LEDER, 0.0, 0.62)
			elif sy < -0.69 or i >= 22:
				_tuch(k, _dunkel(f))
			elif sy > 0.70:
				_tuch(k, _hell(f))
			else:
				_tuch(k, _stoff(f))
			k.quad(
				k.vert(punkte[a], normalen[a]), k.vert(punkte[b], normalen[b]),
				k.vert(punkte[c], normalen[c]), k.vert(punkte[d], normalen[d])
			)

	_tuch(k, TIEFE)
	var front := k.vert(Vector3(0, 0, vorne + 30.0), Vector3.FORWARD)
	var basis := (rows.size() - 1) * n
	for j: int in n:
		k.tri(front, k.vert(punkte[j], Vector3.FORWARD),
			k.vert(punkte[(j + 1) % n], Vector3.FORWARD))
	if f == MARDER:
		k.mat(LEDER, 0.0, 0.62)
	else:
		_tuch(k, _dunkel(f))
	var ende := k.vert(Vector3(0, -1, hinten), Vector3.BACK)
	for j: int in n:
		k.tri(ende, k.vert(punkte[basis + j], Vector3.BACK),
			k.vert(punkte[basis + (j + 1) % n], Vector3.BACK))

	# Der Zug liegt in einem eigenen Tunnel auf dem verstaerkten Rand.
	var kordel := PackedVector3Array()
	for j: int in n + 1:
		var a := TAU * float(j) / float(n)
		var p := _schnitt(f, w, h, l, Vector4(vorne + 2.7, 0.944, 0.963, 0), a, 0.0)
		kordel.push_back(p)
	_tuch(k, _faden(f))
	k.tube(kordel, 1.85, 6, false)

	var zug_x := (w * 0.5 - 17.0) * 0.70
	var zug_y := (h * 0.5 - 14.0) * 0.773
	_tuch(k, _faden(f))
	for s: float in [-1.0, 1.0]:
		var schnur := PackedVector3Array([
			Vector3(zug_x + 3.0 * s, zug_y, vorne + 3.2),
			Vector3(zug_x + 5.0 * s, zug_y - 6, vorne + 4.3),
			Vector3(zug_x + 2.0 * s, zug_y - 15, vorne + 6.0),
			Vector3(zug_x + 6.0 * s, zug_y - 23, vorne + 7.0)
		])
		k.tube(schnur, 1.65, 6)
	k.mat(EISEN, 0.8, 0.46)
	k.box(Vector3(15, 8, 7), 2.0, Vector3(zug_x, zug_y - 12, vorne + 5.7))

	# Flaches Rueckenpolster und zwei quer laufende, abgesteppte Wuelste.
	var pw := w - 45.0
	var pl := l - 45.0
	if f == MARDER:
		k.mat(LEDER_DUNKEL, 0.0, 0.62)
	else:
		_tuch(k, _dunkel(f))
	k.push(Vector3(0, unten + 10, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(pw, pl, 23.0, 3), 15.0, 3.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		var z := s * l * 0.265
		_tuch(k, _bandfarbe(f))
		k.push(Vector3(0, unten + 6.0, z))
		k.ellipsoid(Vector3(pw * 0.465, 6.0, 15.0), 16, 6)
		k.pop()

	# Doppelte Laengsnaht, auf dem jeweiligen Schnittmuster gefuehrt.
	for s: float in [-1.0, 1.0]:
		var saum := PackedVector3Array()
		var a := 0.78 if s > 0.0 else PI - 0.78
		for i: int in range(9, 24):
			var g := smoothstep(8.0, 12.0, float(i))
			g *= 1.0 - smoothstep(20.0, 24.0, float(i))
			var p := _schnitt(f, w, h, l, rows[i], a, g)
			saum.push_back(p + Vector3(s * 0.8, 1.0, 0))
		_tuch(k, _rand(f))
		k.tube(saum, 1.8, 5)
		_tuch(k, _faden(f))
		for i: int in range(1, saum.size() - 1, 2):
			var p := saum[i] + Vector3(-s * 2.0, 1.25, 0)
			var q := saum[i + 1] + Vector3(-s * 2.0, 1.25, 0)
			_stiche(k, p, q, 2, 1.15)

	# Aufgesetzte Faecher. Die Aussenflaechen bestimmen die Sollmasse.
	_obertasche(k, f, w, h, l)
	for s: float in [-1.0, 1.0]:
		_seitentasche(k, f, w, h, l, s)

	# Flach angenaehte Trageschlaufe am hinteren Drittel.
	var hz := l * 0.335
	var hw := w * 0.205
	var griff := PackedVector3Array([
		Vector3(-hw, oben - 16, hz),
		Vector3(-hw + 5, oben - 10, hz + 3),
		Vector3(-hw * 0.62, oben - 5, hz + 9),
		Vector3(0, oben - 3.5, hz + 12),
		Vector3(hw * 0.62, oben - 5, hz + 9),
		Vector3(hw - 5, oben - 10, hz + 3),
		Vector3(hw, oben - 16, hz)
	])
	_band(k, griff, Vector3.BACK, 13.0, 5.0, _bandfarbe(f))
	for s: float in [-1.0, 1.0]:
		_tuch(k, _rand(f))
		k.box(Vector3(18, 5, 23), 2.0, Vector3(s * hw, oben - 13, hz))

	# Unregelmaessig zugeschnittener Reparaturflicken auf der hinteren Stirn.
	k.push(Vector3(-w * 0.105, 0, hinten - 0.9), Vector3(0, 0, -8))
	_tuch(k, _hell(f))
	k.extrude(PackedVector2Array([
		Vector2(-18, -11), Vector2(10, -13), Vector2(18, -5),
		Vector2(16, 12), Vector2(-13, 14), Vector2(-19, 5)
	]), 1.8, 0.45)
	k.pop()


static func _obertasche(k: MeshKit, f: int, w: float, h: float, l: float) -> void:
	var bw := w * 0.56
	var bh := l * 0.445
	var y := h * 0.5
	var z := -l * 0.055
	k.push(Vector3(0, y - 10.0, z), Vector3(-90, 0, 0))
	_tuch(k, _dunkel(f))
	k.extrude(MeshKit.round_rect(bw + 5, bh + 5, 15, 3), 15.0, 3.0)
	_tuch(k, _stoff(f))
	k.push(Vector3(0, 0, 4.0))
	k.extrude(MeshKit.round_rect(bw, bh, 14, 3), 10.0, 3.5)
	k.pop()

	var fy := bh * 0.27
	_tuch(k, _hell(f))
	k.push(Vector3(0, fy, 7.0))
	k.extrude(MeshKit.round_rect(bw - 4, bh * 0.445, 10, 3), 6.0, 2.0)
	k.pop()
	_tuch(k, _rand(f))
	k.box(Vector3(bw - 19, 4.0, 2.5), 0.8, Vector3(0, bh * 0.075, 8.65))
	_tuch(k, _faden(f))
	_stiche(k, Vector3(-bw * 0.38, bh * 0.114, 9.35),
		Vector3(bw * 0.38, bh * 0.114, 9.35), 10, 1.15)

	if f == PIP:
		k.mat(REFLEX, 0.0, 0.43)
		k.box(Vector3(bw - 13, 16, 2.0), 0.7, Vector3(0, -bh * 0.225, 9.0))
		for s: float in [-1.0, 1.0]:
			# Les boutons sont encastres dans la patte de fermeture.
			k.push(Vector3(s * bw * 0.29, fy, 6.0), Vector3.ZERO, Vector3(1, 1, 0.87))
			_knopf(k, Vector3.ZERO, 9.0, Color("edcc87"))
			k.pop()
	else:
		_tuch(k, _bandfarbe(f))
		k.box(Vector3(20, bh * 0.35, 3.0), 1.0, Vector3(0, bh * 0.14, 8.5))
		k.mat(_metall(f), 0.8, 0.38)
		k.push(Vector3(0, bh * 0.035, 8.8), Vector3(90, 0, 0))
		k.cyl(5.0, 2.4, 10, 0.6)
		k.pop()
	k.pop()


static func _seitentasche(
	k: MeshKit, f: int, w: float, h: float, l: float, s: float
) -> void:
	var bw := l * 0.45
	var bh := h * 0.53
	var z := l * (0.046 if s > 0.0 else -0.025)
	k.push(Vector3(s * (w * 0.5 - 11.0), -2, z), Vector3(0, s * 90.0, 0))
	_tuch(k, _dunkel(f))
	k.extrude(MeshKit.round_rect(bw + 5, bh + 3, 15, 3), 22.0, 4.0)
	_tuch(k, _stoff(f))
	k.push(Vector3(0, 0, 5.0))
	k.extrude(MeshKit.round_rect(bw, bh, 14, 3), 11.0, 3.0)
	k.pop()
	_tuch(k, _hell(f))
	k.push(Vector3(0, bh * 0.285, 7.0))
	k.extrude(MeshKit.round_rect(bw - 5, bh * 0.375, 8, 2), 8.0, 2.0)
	k.pop()
	_tuch(k, _rand(f))
	k.box(Vector3(bw - 20, 4.0, 2.0), 0.6, Vector3(0, bh * 0.12, 9.9))
	_tuch(k, _faden(f))
	_stiche(k, Vector3(-bw * 0.37, bh * 0.19, 10.35),
		Vector3(bw * 0.37, bh * 0.19, 10.35), 7, 1.2)
	if f == PIP:
		k.mat(REFLEX, 0.0, 0.43)
		k.box(Vector3(bw - 14, 12, 2.0), 0.6, Vector3(0, -bh * 0.23, 10))
	elif s > 0.0:
		_tuch(k, _hell(f) if f == MARDER else _dunkel(f))
		k.push(Vector3(bw * 0.18, -bh * 0.19, 10.0), Vector3(0, 0, -11))
		k.extrude(MeshKit.round_rect(29, 18, 3, 1), 2.0, 0.55)
		k.pop()
	k.pop()


# ---------------------------------------------------------------------------
# Deckel. Die erste Reihe sitzt auf der Scharnierlinie.
# ---------------------------------------------------------------------------

static func _marder_klappe(k: MeshKit) -> void:
	_klappe(k, MARDER, 280.0, 170.0)


static func _pip_klappe(k: MeshKit) -> void:
	_klappe(k, PIP, 190.0, 130.0)


static func _mokka_klappe(k: MeshKit) -> void:
	_klappe(k, MOKKA, 220.0, 130.0)


static func _deckelpunkt(w: float, h: float, u: float, t: float) -> Vector3:
	var bogen := minf(t / 0.18, 1.0) * PI * 0.5
	var senkrecht := maxf(0.0, (t - 0.18) / 0.82)
	var rundung := smoothstep(0.73, 1.0, senkrecht)
	var x := u * (w * 0.5 - 12.0 * rundung * pow(absf(u), 3.0))
	var y := -12.0 * (1.0 - cos(bogen)) - (h - 23.0) * senkrecht
	y += 10.0 * rundung * pow(absf(u), 4.0)
	var z := -12.0 * sin(bogen)
	z -= (1.0 - u * u) * sin(PI * senkrecht) * 3.8
	z += 0.8 * sin(u * 7.0 + senkrecht * 3.0) * sin(PI * senkrecht)
	return Vector3(x, y, z)


static func _deckelnorm(w: float, h: float, u: float, t: float) -> Vector3:
	var du := _deckelpunkt(w, h, u + 0.002, t) - _deckelpunkt(w, h, u - 0.002, t)
	var dt := _deckelpunkt(w, h, u, minf(t + 0.002, 1.0))
	dt -= _deckelpunkt(w, h, u, maxf(t - 0.002, 0.0))
	return du.cross(dt).normalized()


static func _klappe(k: MeshKit, f: int, w: float, h: float) -> void:
	var nx := 16
	var ny := 10
	var aussen := PackedInt32Array()
	var innen := PackedInt32Array()
	var punkte := PackedVector3Array()
	var rueckseite := PackedVector3Array()
	for j: int in ny + 1:
		var t := float(j) / float(ny)
		for i: int in nx + 1:
			var u := 2.0 * float(i) / float(nx) - 1.0
			var p := _deckelpunkt(w, h, u, t)
			var n := _deckelnorm(w, h, u, t)
			var dicke := 4.0 + 1.6 * (1.0 - u * u) * sin(PI * t)
			punkte.push_back(p)
			rueckseite.push_back(p - n * dicke)
			if f == PIP and j in [5, 6]:
				k.mat(REFLEX, 0.0, 0.43)
			elif i == 0 or i == nx or j == ny:
				_tuch(k, _rand(f))
			else:
				_tuch(k, _stoff(f))
			aussen.push_back(k.vert(p, n))
			_tuch(k, _dunkel(f))
			innen.push_back(k.vert(p - n * dicke, -n))
	for j: int in ny:
		for i: int in nx:
			var a := j * (nx + 1) + i
			var b := a + 1
			var c := b + nx + 1
			var d := a + nx + 1
			k.quad(aussen[a], aussen[b], aussen[c], aussen[d])
			k.quad(innen[a], innen[d], innen[c], innen[b])

	var umfang := PackedInt32Array()
	for i: int in nx + 1:
		umfang.push_back(i)
	for j: int in range(1, ny + 1):
		umfang.push_back(j * (nx + 1) + nx)
	for i: int in range(nx - 1, -1, -1):
		umfang.push_back(ny * (nx + 1) + i)
	for j: int in range(ny - 1, 0, -1):
		umfang.push_back(j * (nx + 1))

	_tuch(k, _rand(f))
	var randpfad := PackedVector3Array()
	for i: int in umfang.size():
		var a := umfang[i]
		var b := umfang[(i + 1) % umfang.size()]
		var t := (punkte[b] - punkte[a]).normalized()
		var n := t.cross(punkte[a] - rueckseite[a]).normalized()
		k.quad(k.vert(punkte[a], n), k.vert(punkte[b], n),
			k.vert(rueckseite[b], n), k.vert(rueckseite[a], n))
		if i >= nx:
			var p := punkte[a].lerp(rueckseite[a], 0.36)
			if a % (nx + 1) == 0:
				p.x += 2.0
			elif a % (nx + 1) == nx:
				p.x -= 2.0
			randpfad.push_back(p)
	k.tube(randpfad, 2.0, 6)

	_tuch(k, _faden(f))
	for s: float in [-1.0, 1.0]:
		for j: int in range(2, 10):
			var t0 := float(j) * 0.1
			var t1 := t0 + 0.058
			var u := s * (1.0 - 13.0 / w)
			var a := _deckelpunkt(w, h, u, t0) + _deckelnorm(w, h, u, t0) * 0.75
			var b := _deckelpunkt(w, h, u, t1) + _deckelnorm(w, h, u, t1) * 0.75
			_stiche(k, a, b, 1, 1.25)

	var by := -h + 31.0
	var bw := 38.0 if f == MARDER else 31.0
	_tuch(k, _bandfarbe(f))
	k.box(Vector3(bw * 0.64, 42, 4.0), 1.6, Vector3(0, by + 7, -15.8))
	k.push(Vector3(0, by, -19.0))
	_schnalle(k, f, bw, 24.0, 5.5)
	k.pop()
	_tuch(k, _faden(f))
	_stiche(k, Vector3(-bw * 0.24, by + 21, -18.4),
		Vector3(bw * 0.24, by + 21, -18.4), 4, 1.2)

	if f == PIP:
		for s: float in [-1.0, 1.0]:
			k.push(Vector3(s * w * 0.32, -h * 0.63, -15.3), Vector3(0, 180, 0))
			_knopf(k, Vector3.ZERO, 11.0, Color("efd39a"))
			k.pop()
	elif f == MARDER:
		k.mat(LEDER, 0.0, 0.62)
		k.push(Vector3(-w * 0.295, -h * 0.43, -15.25), Vector3(0, 0, 9))
		k.extrude(PackedVector2Array([
			Vector2(-20, -8), Vector2(-13, -15), Vector2(16, -13),
			Vector2(21, 8), Vector2(9, 15), Vector2(-18, 11)
		]), 3.4, 0.8)
		k.pop()


# ---------------------------------------------------------------------------
# Lose Enden. Flaches Band entlang +Z mit rueckgeschlagenem Saum.
# ---------------------------------------------------------------------------

static func _marder_riemen(k: MeshKit) -> void:
	_riemen(k, MARDER, 170.0, 24.0)


static func _pip_riemen(k: MeshKit) -> void:
	_riemen(k, PIP, 120.0, 19.0)


static func _mokka_riemen(k: MeshKit) -> void:
	_riemen(k, MOKKA, 120.0, 22.0)


static func _riemen(k: MeshKit, f: int, l: float, w: float) -> void:
	var pfad := PackedVector3Array()
	for i: int in 13:
		var t := float(i) / 12.0
		var y := 3.0 * sin(TAU * t) + 1.45 * sin(2.0 * TAU * t)
		if i >= 10:
			y = 0.0
		pfad.push_back(Vector3(0, y, l * t))
	_band(k, pfad, Vector3.RIGHT, w, 3.6, _bandfarbe(f))
	_tuch(k, _rand(f))
	k.box(Vector3(w + 0.8, 4.0, 15.0), 1.4, Vector3(0, 2.0, l - 7.5))
	_tuch(k, _faden(f))
	for z: float in [l - 12.0, l - 5.0]:
		_stiche(k, Vector3(-w * 0.4, 4.5, z), Vector3(w * 0.4, 4.5, z), 3, 1.1)

	k.push(Vector3(0, 3.1, l * 0.25), Vector3(-90, 0, 0))
	_schnalle(k, f, w + 9.0, 18.0, 4.2)
	k.pop()


# ---------------------------------------------------------------------------
# Anhaenger
# ---------------------------------------------------------------------------

static func _marder_anhaenger(k: MeshKit) -> void:
	# Der Henkel traegt den Becher. Die Oeffnung zeigt leicht seitwaerts.
	_tuch(k, Color("bba887"))
	k.tube(PackedVector3Array([
		Vector3(0, 0, 0), Vector3(-3, 1, 12),
		Vector3(-5, 0, 24), Vector3(0, 1, 32),
		Vector3(5, 0, 25), Vector3(3, -1, 13),
		Vector3(0, 0, 2)
	]), 2.1, 7)
	k.mat(EISEN, 0.8, 0.4)
	k.push(Vector3(0, 0, 30), Vector3(90, 0, 0))
	k.torus(7.5, 1.9, 12, 6)
	k.pop()

	var griff := PackedVector3Array([
		Vector3(-22, 0, 65), Vector3(-26, 0, 50),
		Vector3(-22, 0, 38), Vector3(-11, 0, 33),
		Vector3(1, 0, 34), Vector3(10, 0, 40),
		Vector3(13, 0, 51), Vector3(14, 0, 64)
	])
	k.mat(EMAILLE_RAND, 0.05, 0.48)
	k.tube(MeshKit.smooth_points(griff, 2), 3.6, 7)

	# Lokale Y-Achse des Bechers liegt quer zur Haengerichtung.
	k.push(Vector3(0, 0, 94), Vector3(0, 0, -90))
	var profil := PackedVector2Array([
		Vector2(0, -35), Vector2(27, -35), Vector2(31, -33),
		Vector2(32, -29), Vector2(33, -14), Vector2(34, 3),
		Vector2(35, 20), Vector2(35, 31), Vector2(33, 32),
		Vector2(32, 20), Vector2(31, 3), Vector2(30, -14),
		Vector2(29, -29), Vector2(26, -32), Vector2(0, -32)
	])
	var n := 20
	var punkte := PackedVector3Array()
	for i: int in profil.size():
		var q := profil[i]
		for j: int in n:
			var a := TAU * float(j) / float(n)
			var d := wrapf(a - 0.38, -PI, PI)
			var beule := 7.8 * exp(-pow(d / 0.42, 2.0) - pow((q.y + 10.0) / 15.0, 2.0))
			var r := maxf(0.0, q.x - beule)
			punkte.push_back(Vector3(cos(a) * r, q.y, sin(a) * r))

	for i: int in profil.size() - 1:
		if i >= 8:
			k.mat(Color("b7c3bb"), 0.04, 0.47)
		elif i <= 1:
			k.mat(EMAILLE_RAND, 0.08, 0.44)
		else:
			k.mat(EMAILLE, 0.04, 0.36)
		for j: int in n:
			var a := i * n + j
			var b := i * n + (j + 1) % n
			var c := b + n
			var d := a + n
			var nn := (punkte[d] - punkte[a]).cross(punkte[b] - punkte[a]).normalized()
			if nn.length_squared() < 0.1:
				nn = (punkte[c] - punkte[b]).cross(punkte[c] - punkte[d]).normalized()
			if i == 0:
				nn = Vector3.DOWN
			elif i == profil.size() - 2:
				nn = Vector3.UP
			k.quad(k.vert(punkte[a], nn), k.vert(punkte[b], nn),
				k.vert(punkte[c], nn), k.vert(punkte[d], nn))
	k.mat(EMAILLE_RAND, 0.08, 0.35)
	k.push(Vector3(0, 31.0, 0))
	k.torus(34.0, 2.0, 20, 6)
	k.pop()
	k.pop()


static func _pip_anhaenger(k: MeshKit) -> void:
	_tuch(k, Color("f0cf93"))
	k.tube(PackedVector3Array([
		Vector3(0, 0, 0), Vector3(-2, 0, 8),
		Vector3(-4, 1, 17), Vector3(0, 0, 26),
		Vector3(4, -1, 17), Vector3(2, 0, 8),
		Vector3(0, 0, 2)
	]), 1.6, 6)
	_tuch(k, _dunkel(PIP))
	k.push(Vector3(0, 0, 24))
	k.ellipsoid(Vector3(5.5, 4.5, 4.5), 8, 5)
	k.pop()

	# Zweilappige, ausgestopfte Schwanzflosse.
	k.push(Vector3(0, 0, 0), Vector3(90, 0, 0))
	_tuch(k, Color("d65d3c"))
	k.extrude(PackedVector2Array([
		Vector2(0, 27), Vector2(-14, 22), Vector2(-15, 30),
		Vector2(-10, 38), Vector2(-5, 43), Vector2(5, 43),
		Vector2(12, 37), Vector2(16, 24), Vector2(9, 24)
	]), 8.0, 2.0)
	k.pop()

	_tuch(k, Color("e8a34c"))
	k.push(Vector3(0, 0, 67))
	k.ellipsoid(Vector3(19, 12, 33), 16, 10)
	k.pop()
	_tuch(k, Color("f3cf86"))
	k.push(Vector3(0, -4.5, 68))
	k.ellipsoid(Vector3(16, 8.0, 28), 12, 7)
	k.pop()

	for s: float in [-1.0, 1.0]:
		_tuch(k, Color("bd513a"))
		k.push(Vector3(s * 16, 0, 59), Vector3(0, s * 24, 0))
		k.ellipsoid(Vector3(7, 3.5, 14), 9, 5)
		k.pop()
		k.push(Vector3(s * 14.3, 2, 80), Vector3(0, s * 90, 0))
		_knopf(k, Vector3.ZERO, 5.2, Color("36434a"))
		k.pop()

	_tuch(k, Color("ffdd9b"))
	var naht := PackedVector3Array()
	for i: int in 13:
		var a := PI * float(i) / 12.0
		naht.push_back(Vector3(19.2 * sin(a), 0.4, 67.0 + 32.0 * cos(a)))
	k.tube(naht, 1.05, 5)
	_tuch(k, Color("87412f"))
	k.tube(PackedVector3Array([
		Vector3(-5, 2, 98), Vector3(0, 1, 99),
		Vector3(5, 2, 98)
	]), 0.8, 5)


static func _mokka_anhaenger(k: MeshKit) -> void:
	_tuch(k, Color("d4bd87"))
	k.tube(PackedVector3Array([
		Vector3(0, 0, 0), Vector3(3, 0, 9),
		Vector3(3, 1, 19), Vector3(0, 0, 27),
		Vector3(-3, -1, 19), Vector3(-3, 0, 9),
		Vector3(0, 0, 2)
	]), 1.65, 7)
	k.mat(MESSING, 0.8, 0.4)
	k.push(Vector3(0, 0, 26))
	k.torus(5.5, 1.6, 12, 6)
	k.pop()

	k.push(Vector3(0, 0, 65), Vector3(90, 0, 0))
	k.mat(KORK, 0.0, 0.88)
	k.lathe(PackedVector2Array([
		Vector2(0, -35), Vector2(8, -35), Vector2(14, -32),
		Vector2(18, -25), Vector2(20, -14), Vector2(20, 12),
		Vector2(18, 23), Vector2(14, 30), Vector2(8, 34),
		Vector2(0, 35)
	]), 18, 66.0)
	k.mat(ROT, 0.0, 0.55)
	k.lathe(PackedVector2Array([
		Vector2(19.4, -8), Vector2(20.8, -8),
		Vector2(21.3, -6.5), Vector2(21.3, 6.5),
		Vector2(20.8, 8), Vector2(19.4, 8)
	]), 18, 45.0)
	k.mat(Color("f0d7a2"), 0.0, 0.80)
	for y: float in [-10.0, 10.0]:
		k.push(Vector3(0, y, 0))
		k.torus(20.0, 1.0, 16, 5)
		k.pop()
	k.mat(Color("936735"), 0.0, 0.87)
	k.push(Vector3(0, -29, 0))
	k.torus(15.7, 1.0, 14, 5)
	k.pop()
	k.pop()


# ---------------------------------------------------------------------------
# Tragegeschirre. Brust- bzw. beckenlokale Schnittmasse.
# Die beiden Haelften treffen sich am Bauch.
# ---------------------------------------------------------------------------

static func _marder_gurt(k: MeshKit) -> void:
	# Brustprofil bei Z = 27. Die obere Fuehrung folgt der Aussenseite
	# der Druckflaschen bei X = +/-92, Y = 178.
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array([
			Vector3(s * 132, 185, 27),
			Vector3(s * 135, 173, 27),
			Vector3(s * 134, 160, 27),
			Vector3(s * 130, 147, 27),
			Vector3(s * 123, 135, 27),
			Vector3(s * 117, 124, 27),
			Vector3(s * 123, 115, 27),
			Vector3(s * 135, 102, 27),
			Vector3(s * 148, 87, 27),
			Vector3(s * 159, 67, 27),
			Vector3(s * 166, 45, 27),
			Vector3(s * 170, 23, 27),
			Vector3(s * 171, -1, 27),
			Vector3(s * 169, -24, 27),
			Vector3(s * 164, -46, 27),
			Vector3(s * 155, -67, 27),
			Vector3(s * 143, -87, 27),
			Vector3(s * 128, -105, 27),
			Vector3(s * 110, -121, 27),
			Vector3(s * 91, -135, 27),
			Vector3(s * 70, -146, 27),
			Vector3(s * 48, -154, 27),
			Vector3(s * 25, -160, 27),
			Vector3(0, -162, 27)
		])
		_geschirrseite(k, MARDER, p, s, 30.0, 5.0, 6, 13, 15)

		var brust := PackedVector3Array([
			Vector3(s * 66, -148, 29),
			Vector3(s * 65, -151, 11),
			Vector3(s * 63, -155, -8),
			Vector3(s * 61, -159, -27),
			Vector3(s * 59, -162, -47),
			Vector3(s * 56, -162, -66),
			Vector3(s * 53, -160, -85),
			Vector3(s * 48, -157, -103),
			Vector3(s * 42, -151, -120),
			Vector3(s * 34, -144, -137),
			Vector3(s * 24, -133, -151),
			Vector3(s * 13, -124, -163),
			Vector3(0, -119, -169)
		])
		_brustriemen(k, MARDER, brust, 19.0)
	_bauchsteg(k, MARDER, -162.0, 27.0, 32.0)


static func _pip_gurt(k: MeshKit) -> void:
	# Rueckenbruecke und Flaschen bleiben zwischen beiden Bandhaelften.
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array([
			Vector3(s * 102, 157, 26),
			Vector3(s * 113, 154, 26),
			Vector3(s * 116, 144, 26),
			Vector3(s * 114, 132, 26),
			Vector3(s * 109, 119, 26),
			Vector3(s * 101, 109, 26),
			Vector3(s * 98, 99, 26),
			Vector3(s * 110, 87, 26),
			Vector3(s * 121, 72, 26),
			Vector3(s * 130, 54, 26),
			Vector3(s * 137, 35, 26),
			Vector3(s * 141, 15, 26),
			Vector3(s * 142, -4, 26),
			Vector3(s * 140, -23, 26),
			Vector3(s * 135, -42, 26),
			Vector3(s * 128, -60, 26),
			Vector3(s * 118, -77, 26),
			Vector3(s * 104, -93, 26),
			Vector3(s * 89, -107, 26),
			Vector3(s * 72, -119, 26),
			Vector3(s * 54, -129, 26),
			Vector3(s * 35, -137, 26),
			Vector3(s * 17, -142, 26),
			Vector3(0, -144, 26)
		])
		_geschirrseite(k, PIP, p, s, 23.0, 4.5, 6, 13, 15)

		var brust := PackedVector3Array([
			Vector3(s * 57, -128, 27),
			Vector3(s * 55, -132, 10),
			Vector3(s * 54, -134, -5),
			Vector3(s * 53, -135, -21),
			Vector3(s * 52, -135, -38),
			Vector3(s * 50, -134, -55),
			Vector3(s * 47, -132, -71),
			Vector3(s * 43, -127, -87),
			Vector3(s * 36, -121, -102),
			Vector3(s * 28, -113, -115),
			Vector3(s * 17, -103, -128),
			Vector3(0, -96, -136)
		])
		_brustriemen(k, PIP, brust, 15.0)
	_bauchsteg(k, PIP, -144.0, 26.0, 25.0)


static func _mokka_gurt(k: MeshKit) -> void:
	# Der vorhandene Beckengurt reicht von Z = -94 bis -56.
	# Seine Halbachsen sind 139.5 und 126.945 mm.
	# Die neuen Baender liegen darauf, vor den Hueftgelenken.
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array()
		p.push_back(Vector3(s * 38, 135, -75))
		p.push_back(Vector3(s * 45, 129, -75))
		for i: int in 29:
			var a := lerpf(1.205, -PI * 0.5, float(i) / 28.0)
			var x := 145.0 * cos(a)
			var y := 132.3 * sin(a)
			p.push_back(Vector3(s * x, y, -75))
		_geschirrseite(k, MOKKA, p, s, 34.0, 5.0, 3, 13, 17)
	_bauchsteg(k, MOKKA, -132.3, -75.0, 36.0)


static func _aussennormal(p: PackedVector3Array, i: int, s: float) -> Vector3:
	var t := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
	return (Vector3.BACK.cross(t) * s).normalized()


static func _geschirrseite(
	k: MeshKit, f: int, p: PackedVector3Array, s: float,
	w: float, d: float, polster_start: int, polster_ende: int, schliesse: int
) -> void:
	_band(k, p, Vector3.BACK * s, w, d, _bandfarbe(f))

	# Aufgedoppeltes Schulter- oder Hueftpolster.
	var polster := PackedVector3Array()
	for i: int in range(polster_start, polster_ende + 1):
		var n := _aussennormal(p, i, s)
		var t := float(i - polster_start) / float(polster_ende - polster_start)
		var lift := 2.4 + 0.7 * sin(PI * t)
		polster.push_back(p[i] + n * lift)
	_band(k, polster, Vector3.BACK * s, w + 5.0, 5.0, _stoff(f))

	# Abgesetzte Einfassung beider Webkanten.
	for seite: float in [-1.0, 1.0]:
		var naht := PackedVector3Array()
		for i: int in range(1, p.size()):
			var n := _aussennormal(p, i, s)
			var lift := d * 0.5 + 0.45
			var seitlich := w * 0.5 - 2.7
			if i >= polster_start and i <= polster_ende:
				lift = 5.75
				seitlich = w * 0.5
			naht.push_back(p[i] + Vector3(0, 0, seite * seitlich) + n * lift)
		_tuch(k, _faden(f) if seite > 0.0 else _rand(f))
		k.tube(naht, 1.0 if seite > 0.0 else 1.35, 5)

	var nz := _aussennormal(p, schliesse, s)
	var bx := Vector3.BACK * s
	var by := nz.cross(bx).normalized()
	var ort := p[schliesse] + nz * 3.25
	k.push_x(Transform3D(Basis(bx, by, nz), ort))
	_schnalle(k, f, w + 8.0, 22.0, 4.5)
	_tuch(k, _rand(f))
	k.box(Vector3(w - 3.0, 12.0, 2.7), 0.8, Vector3(0, -12, 0))
	k.pop()

	# Flache Ankerlasche am Sackboden.
	var anker := p[0]
	_tuch(k, _rand(f))
	k.box(Vector3(16, 4, w + 5), 1.5,
		anker + Vector3(-s * 5.5, -2.0, 0))
	_tuch(k, _faden(f))
	_stiche(k, anker + Vector3(-s * 9.0, -3.8, -w * 0.35),
		anker + Vector3(-s * 9.0, -3.8, w * 0.35), 4, 1.1)

	if f == PIP:
		var idx := polster_start + 3
		var n := _aussennormal(p, idx, s)
		var x := Vector3.BACK * s
		var y := n.cross(x).normalized()
		k.push_x(Transform3D(Basis(x, y, n), p[idx] + n * 6.2))
		k.mat(REFLEX, 0.0, 0.43)
		k.box(Vector3(w + 1.0, 12.0, 1.7), 0.5)
		k.pop()


static func _brustriemen(
	k: MeshKit, f: int, p: PackedVector3Array, w: float
) -> void:
	_band(k, p, Vector3.RIGHT, w, 4.0, _bandfarbe(f))
	var naht := PackedVector3Array()
	for i: int in p.size():
		var t := (p[mini(p.size() - 1, i + 1)] - p[maxi(0, i - 1)]).normalized()
		var n := t.cross(Vector3.RIGHT).normalized()
		naht.push_back(p[i] + n * 2.35)
	_tuch(k, _rand(f))
	k.tube(naht, 1.15, 5)


static func _bauchsteg(k: MeshKit, f: int, y: float, z: float, w: float) -> void:
	_tuch(k, _dunkel(f))
	k.box(Vector3(34, 5, w + 4), 2.0, Vector3(0, y - 1.0, z))
	k.push(Vector3(0, y - 4.0, z), Vector3(90, 0, 0))
	_schnalle(k, f, 34.0, w - 1.0, 4.0)
	k.pop()
