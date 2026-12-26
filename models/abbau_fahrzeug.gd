extends RefCounted

## Transporttechnik, Vermessung und Kleberover der Abbaustation.
## Alle Maße in Metern. Bewegliche Teile behalten ihre Gelenkachsen.
## +Y oben, -Z vorne.

const GELB := Color("d39b2a")
const OCKER := Color("a96d20")
const GRUEN := Color("65766b")
const HELL := Color("a2afa0")
const STAHL := Color("697579")
const DUNKEL := Color("354147")
const SCHWARZ := Color("191f21")
const GUMMI := Color("202e37")
const CHROM := Color("bcc9cc")
const MESSING := Color("b18b52")
const ROT := Color("b9422b")
const WEISS := Color("e6dfc7")
const LICHT := Color("fff7db")
const STRAHL := Color("66f2d9")
const LASER := Color("ed4337")
const PETROL := Color("465c62")
const NACHT := Color("263d46")
const CREME := Color("f1dfbf")
const WANGE := Color("c7c5ad")
const HAUT := Color("76afa4")
const BAUCH := Color("afd0b8")
const TUPFEN := Color("487f7c")
const HAUS := Color("a84f35")
const KUPFER := Color("cf7547")
const HONIG := Color("edaa62")
const FUGE := Color("633831")
const PERLMUTT := Color("f5d6a0")
const GLAS := Color("80e4d6")
const IRIS := Color("d4d967")
const AUGE := Color("101e25")


static func ids() -> PackedStringArray:
	return [
		"tt_ring",
		"tt_gestell",
		"tt_trichter",
		"tt_korb",
		"tt_schalter",
		"li_sockel",
		"li_kopf",
		"kl_rumpf",
		"kl_kopf",
		"kl_fuehler",
		"kl_sohle",
		"kl_greifer",
		"kl_schleim",
		"nd_einzel",
		"nd_vierer",
		"nd_ablage",
		"ma_fuss",
		"ma_glied",
		"ma_spitze",
		"ma_abspannung",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"tt_ring": _tt_ring(k)
		"tt_gestell": _tt_gestell(k)
		"tt_trichter": _tt_trichter(k)
		"tt_korb": _tt_korb(k)
		"tt_schalter": _tt_schalter(k)
		"li_sockel": _li_sockel(k)
		"li_kopf": _li_kopf(k)
		"kl_rumpf": _kl_rumpf(k)
		"kl_kopf": _kl_kopf(k)
		"kl_fuehler": _kl_fuehler(k)
		"kl_sohle": _kl_sohle(k)
		"kl_greifer": _kl_greifer(k)
		"kl_schleim": _kl_schleim(k)
		"nd_einzel": _nd_einzel(k)
		"nd_vierer": _nd_vierer(k)
		"nd_ablage": _nd_ablage(k)
		"ma_fuss": _ma_fuss(k)
		"ma_glied": _ma_glied(k)
		"ma_spitze": _ma_spitze(k)
		"ma_abspannung": _ma_abspannung(k)
	return k


# ---------------------------------------------------------------------------
# Gemeinsame Bauteile
# ---------------------------------------------------------------------------

static func _stab(k: MeshKit, a: Vector3, b: Vector3,
		r: float, n: int = 10, fase: float = 0.002) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.cyl(r, a.distance_to(b), n, fase)
	k.pop()


## Stahlrohr mit Innenhaut und geschlossenen Stirnringen.
static func _rohr(k: MeshKit, a: Vector3, b: Vector3,
		r: float, wand: float, n: int = 10) -> void:
	var l := a.distance_to(b)
	var innen := r - wand
	k.push_dir(a, b - a)
	k.lathe(PackedVector2Array([
		Vector2(r, 0),
		Vector2(r, l),
		Vector2(innen, l),
		Vector2(innen, 0),
		Vector2(r, 0),
	]), n, 25.0)
	k.pop()


static func _scheibe(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, h: float, n: int = 14, fase: float = 0.003) -> void:
	k.push_dir(p, achse)
	k.cyl(r, h, n, fase)
	k.pop()


static func _holm(k: MeshKit, a: Vector3, b: Vector3,
		w: float, d: float, fase: float = 0.006) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.box(Vector3(w, a.distance_to(b), d), fase)
	k.pop()


static func _oval(k: MeshKit, p: Vector3, r: Vector3,
		n: int = 16, m: int = 10) -> void:
	k.push(p)
	k.ellipsoid(r, n, m)
	k.pop()


static func _ring(k: MeshKit, p: Vector3, achse: Vector3,
		r: float, dicke: float, n: int = 24, m: int = 6) -> void:
	k.push_dir(p, achse)
	k.torus(r, dicke, n, m)
	k.pop()


static func _wange(k: MeshKit, x: float, poly: PackedVector2Array,
		dicke: float, fase: float = 0.006) -> void:
	k.push(Vector3(x, 0, 0), Vector3(0, -90, 0))
	k.extrude(poly, dicke, fase)
	k.pop()


static func _bolzen(k: MeshKit, p: Vector3,
		n: Vector3, r: float = 0.012) -> void:
	k.mat(CHROM, 0.85, 0.34)
	k.bolt(p - n.normalized() * r * 0.24, n, r)


static func _kabel(k: MeshKit, punkte: PackedVector3Array,
		r: float, sub: int = 3) -> void:
	k.mat(GUMMI, 0.06, 0.81)
	k.tube(MeshKit.smooth_points(punkte, sub), r, 7, true)
	var ende := punkte.size() - 1
	for i: int in [0, ende]:
		var j := 1 if i == 0 else ende - 1
		var d := (punkte[j] - punkte[i]).normalized()
		k.mat(MESSING, 0.74, 0.43)
		_stab(k, punkte[i] - d * r * 0.45,
			punkte[i] + d * r * 2.4, r * 1.45, 6, 0.001)


## Geschlossene Druckbuchstaben nach dem Zeichensatz des Baukastens.
## Lokale Sichtseite +Z.
static func _schild(k: MeshKit, text: String, h: float) -> void:
	var schrift := MeshKit.new()
	schrift.label(text, h)
	var w := float(text.length() * 6 - 1) * h / 7.0
	var d := maxf(0.010, h * 0.14)

	k.mat(SCHWARZ, 0.47, 0.54)
	k.box(Vector3(w + h * 0.46, h * 1.44, d), minf(0.004, d * 0.28))

	var p: PackedVector3Array = schrift.felder()[Mesh.ARRAY_VERTEX]
	k.mat(WEISS, 0.17, 0.56)
	for i: int in range(0, p.size(), 4):
		var a := p[i]
		var b := p[i + 2]
		var q := (a + b) * 0.5
		var mass := (b - a).abs()
		q.z = d * 0.5
		k.box(Vector3(mass.x * 0.97, mass.y, 0.005), 0.0, q)


static func _anzeige(k: MeshKit, p: Vector3,
		w: float, h: float) -> void:
	k.push(p)
	k.mat(SCHWARZ, 0.55, 0.51)
	k.box(Vector3(w, h, 0.035), 0.008)
	k.mat(Color("122e2b"), 0.23, 0.26, 0.06)
	k.box(Vector3(w * 0.87, h * 0.78, 0.012),
		0.003, Vector3(0, 0, -0.020))

	k.mat(STRAHL, 0.16, 0.30, 0.60)
	for i: int in 6:
		var b := w * (0.10 + float((i * 3 + 1) % 5) * 0.045)
		k.box(Vector3(b, h * 0.043, 0.004), 0.0,
			Vector3(-w * 0.34 + b * 0.5,
				h * (0.255 - i * 0.103), -0.027))
	for i: int in 4:
		var l := h * (0.17 + i * 0.075)
		k.box(Vector3(w * 0.038, l, 0.004), 0.0,
			Vector3(w * (0.10 + i * 0.078),
				-h * 0.23 + l * 0.5, -0.027))
	k.pop()


static func _lager(k: MeshKit, p: Vector3, n: Vector3,
		r: float) -> void:
	k.push_dir(p, n)
	k.mat(SCHWARZ, 0.76, 0.44)
	_scheibe(k, Vector3(0, r * 0.035, 0), Vector3.UP,
		r, r * 0.22, 16, r * 0.035)
	k.mat(STAHL, 0.82, 0.37)
	_scheibe(k, Vector3(0, r * 0.17, 0), Vector3.UP,
		r * 0.76, r * 0.15, 14, r * 0.025)
	k.mat(CHROM, 0.87, 0.32)
	_scheibe(k, Vector3(0, r * 0.27, 0), Vector3.UP,
		r * 0.38, r * 0.14, 6, 0.002)
	k.pop()


## Abgerundeter Vollkörper mit wechselndem Querschnitt längs Z.
## Zeilen enthalten Z, Halbbreite, Halbhöhe und Höhenversatz.
static func _koerper(k: MeshKit, zeilen: Array[Vector4],
		n: int = 24) -> void:
	var p := PackedVector3Array()
	var ix := PackedInt32Array()

	for q: Vector4 in zeilen:
		for j: int in n:
			var a := TAU * float(j) / n
			p.push_back(Vector3(q.y * cos(a), q.w + q.z * sin(a), q.x))

	for i: int in range(zeilen.size() - 1):
		for j: int in n:
			var a := i * n + j
			var b := i * n + (j + 1) % n
			ix.append_array(PackedInt32Array([
				a, a + n, b, b, a + n, b + n
			]))

	var vorne := p.size()
	var hinten := vorne + 1
	var erste := zeilen[0]
	var letzte := zeilen[zeilen.size() - 1]
	p.push_back(Vector3(0, erste.w, erste.x))
	p.push_back(Vector3(0, letzte.w, letzte.x))

	var basis := (zeilen.size() - 1) * n
	for j: int in n:
		var b := (j + 1) % n
		ix.append_array(PackedInt32Array([
			vorne, j, b,
			hinten, basis + b, basis + j
		]))

	k.raw(p, ix, 58.0)


# ---------------------------------------------------------------------------
# Traktorstrahltunnel
# ---------------------------------------------------------------------------

## Der tragende Ring umschließt den leeren Strahlkanal.
## Spulen und Emitter sitzen auf voneinander getrennten Montageflächen.
static func _tt_ring(k: MeshKit) -> void:
	k.mat(GRUEN, 0.65, 0.49)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(1.515, -0.187),
		Vector2(1.557, -0.151),
		Vector2(1.557, 0.151),
		Vector2(1.515, 0.187),
		Vector2(1.345, 0.187),
		Vector2(1.305, 0.146),
		Vector2(1.305, -0.146),
		Vector2(1.345, -0.187),
		Vector2(1.515, -0.187),
	]), 40, 26.0)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.81, 0.39)
		_ring(k, Vector3(0, 0, s * 0.188), Vector3.BACK,
			1.384, 0.031, 40, 6)

		k.mat(DUNKEL, 0.77, 0.45)
		_ring(k, Vector3(0, 0, s * 0.177), Vector3.BACK,
			1.514, 0.024, 40, 6)

	# Zwölf einzeln gefasste Spulenpakete.
	for i: int in 12:
		k.push(Vector3.ZERO, Vector3(0, 0, 15.0 + i * 30.0))

		k.mat(DUNKEL, 0.76, 0.46)
		k.box(Vector3(0.430, 0.138, 0.454),
			0.017, Vector3(0, 1.561, 0))

		k.mat(MESSING, 0.77, 0.40)
		for j: int in 4:
			k.box(Vector3(0.065, 0.095, 0.472), 0.008,
				Vector3(-0.129 + j * 0.086, 1.607, 0))

		k.mat(GELB, 0.48, 0.56)
		for s: float in [-1.0, 1.0]:
			k.box(Vector3(0.042, 0.157, 0.50),
				0.009, Vector3(s * 0.202, 1.577, 0))

		k.pop()

	# Die Emitter halten den freien Durchmesser von 2,50 m ein.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))

		k.mat(SCHWARZ, 0.75, 0.43)
		k.box(Vector3(0.475, 0.109, 0.352),
			0.014, Vector3(0, 1.320, 0))

		k.mat(CHROM, 0.83, 0.32)
		k.box(Vector3(0.419, 0.028, 0.293),
			0.005, Vector3(0, 1.271, 0))

		k.mat(STRAHL, 0.16, 0.23, 0.8)
		k.box(Vector3(0.355, 0.014, 0.215),
			0.004, Vector3(0, 1.257, 0))

		# Durchbrochene Befestigungslasche außen.
		k.mat(GELB, 0.49, 0.55)
		k.push(Vector3(0, 1.592, 0))
		k.frame(
			MeshKit.round_rect(0.29, 0.216, 0.042, 3),
			MeshKit.round_rect(0.112, 0.088, 0.032, 3),
			0.154
		)
		k.pop()

		for s: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * 0.167, 1.415, -0.187),
				Vector3.FORWARD, 0.022)
		k.pop()


## Beide Längsrohre enden bei z = +/-1,50.
## Die Füße und die diagonalen Streben verbinden beide Rohrseiten.
static func _tt_gestell(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := s * 1.25

		k.mat(GRUEN, 0.69, 0.49)
		_rohr(k, Vector3(x, -0.083, -1.5),
			Vector3(x, -0.083, 1.5), 0.083, 0.017, 14)

		for z: float in [-1.415, 0.0, 1.415]:
			k.mat(GELB, 0.49, 0.54)
			_rohr(k, Vector3(x, -0.083, z - 0.052),
				Vector3(x, -0.083, z + 0.052), 0.097, 0.020, 14)

			k.mat(DUNKEL, 0.75, 0.46)
			k.box(Vector3(0.197, 0.112, 0.122),
				0.012, Vector3(x, -0.142, z))

		k.mat(STAHL, 0.76, 0.48)
		_rohr(k, Vector3(x, -0.126, 0),
			Vector3(s * 1.43, -1.314, 0), 0.084, 0.017, 12)

		for z: float in [-1.385, 1.385]:
			_rohr(k, Vector3(x, -0.137, z),
				Vector3(s * 1.426, -1.284, 0), 0.049, 0.012, 10)

		k.mat(DUNKEL, 0.78, 0.48)
		k.box(Vector3(0.54, 0.112, 0.66), 0.018,
			Vector3(s * 1.43, -1.344, 0))

		k.mat(GELB, 0.50, 0.55)
		k.box(Vector3(0.34, 0.083, 0.39), 0.013,
			Vector3(s * 1.43, -1.269, 0))

		for dx: float in [-0.185, 0.185]:
			for z: float in [-0.235, 0.235]:
				_bolzen(k, Vector3(s * 1.43 + dx, -1.288, z),
					Vector3.UP, 0.023)

	for z: float in [-1.385, 0.0, 1.385]:
		k.mat(GRUEN, 0.68, 0.50)
		_rohr(k, Vector3(-1.27, -0.166, z),
			Vector3(1.27, -0.166, z), 0.062, 0.013, 12)

	k.mat(STAHL, 0.79, 0.45)
	for s: float in [-1.0, 1.0]:
		_rohr(k, Vector3(s * 1.23, -0.20, 0),
			Vector3(-s * 1.405, -1.245, 0), 0.046, 0.011, 10)

	_rohr(k, Vector3(-1.43, -1.199, 0),
		Vector3(1.43, -1.199, 0), 0.052, 0.012, 12)

	k.mat(GELB, 0.49, 0.57)
	k.box(Vector3(0.284, 0.22, 0.13), 0.013,
		Vector3(0, -0.716, 0))


## Zwei konische Häute mit umgelegten Rändern.
## Die Innenfläche reicht durchgehend von der weiten zur engen Öffnung.
static func _tt_trichter(k: MeshKit) -> void:
	k.mat(GRUEN, 0.65, 0.50)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.lathe(PackedVector2Array([
		Vector2(2.044, -0.9),
		Vector2(2.044, -0.848),
		Vector2(1.312, 0.829),
		Vector2(1.294, 0.9),
		Vector2(1.253, 0.9),
		Vector2(1.270, 0.82),
		Vector2(2.003, -0.855),
		Vector2(2.003, -0.9),
		Vector2(2.044, -0.9),
	]), 64, 24.0)
	k.pop()

	k.mat(GELB, 0.49, 0.56)
	_ring(k, Vector3(0, 0, -0.849), Vector3.BACK,
		2.054, 0.046, 48, 8)
	k.mat(STAHL, 0.81, 0.41)
	_ring(k, Vector3(0, 0, 0.842), Vector3.BACK,
		1.307, 0.038, 40, 7)

	# Außenliegende Steifen zwischen den umgebördelten Rändern.
	for i: int in 16:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 22.5))
		k.mat(STAHL if i % 4 else GELB, 0.66, 0.48)
		_holm(k, Vector3(0, 2.036, -0.855),
			Vector3(0, 1.31, 0.842), 0.065, 0.079, 0.009)

		k.mat(DUNKEL, 0.70, 0.47)
		k.box(Vector3(0.111, 0.058, 0.089), 0.007,
			Vector3(0, 2.045, -0.83))

		_bolzen(k, Vector3(0, 2.075, -0.831), Vector3.UP, 0.015)
		k.pop()

	k.mat(DUNKEL, 0.76, 0.49)
	for z: float in [-0.37, 0.27]:
		var r := 2.044 - (z + 0.848) * 0.4365
		_ring(k, Vector3(0, 0, z), Vector3.BACK,
			r + 0.006, 0.027, 48, 6)


## Zwölfeckiger Korb. Die gelochten Blechstreifen stehen zwischen
## den Längsrohren. Die elastische Rückwand liegt auf dem Waagenrahmen.
static func _tt_korb(k: MeshKit) -> void:
	var n := 12
	var r := 1.364
	var apothem := r * cos(PI / n)
	var breite := 2.0 * r * sin(PI / n)

	for z: float in [-1.23, 1.165]:
		k.mat(GRUEN, 0.67, 0.49)
		_ring(k, Vector3(0, 0, z), Vector3.BACK,
			1.361, 0.07, 36, 8)

	for i: int in n:
		var a := TAU * i / n
		var x := r * cos(a)
		var y := r * sin(a)
		k.mat(STAHL, 0.76, 0.45)
		_rohr(k, Vector3(x, y, -1.244),
			Vector3(x, y, 1.202), 0.053, 0.012, 10)

		var winkel := rad_to_deg(a) + 15.0
		k.push(Vector3.ZERO, Vector3(0, 0, winkel))
		k.push(Vector3(apothem, 0, -0.025), Vector3(0, 90, 0))

		for j: int in 5:
			var u := -0.94 + j * 0.47
			k.mat(GRUEN if (i + j) % 3 else STAHL, 0.64, 0.54)
			k.push(Vector3(u, 0, 0))
			k.frame(
				MeshKit.round_rect(0.48, breite + 0.008, 0.024, 1),
				MeshKit.round_rect(0.326, 0.51, 0.058, 1),
				0.028
			)
			k.pop()

		# Schmales Mittelband über den Öffnungen.
		k.mat(DUNKEL, 0.74, 0.49)
		k.box(Vector3(2.35, 0.035, 0.037),
			0.004, Vector3(0, 0, 0.018))
		k.pop()
		k.pop()

	k.mat(DUNKEL, 0.75, 0.47)
	_scheibe(k, Vector3(0, 0, 1.232), Vector3.BACK,
		1.382, 0.136, 24, 0.011)

	k.mat(GUMMI, 0.05, 0.84)
	_scheibe(k, Vector3(0, 0, 1.132), Vector3.BACK,
		1.286, 0.089, 24, 0.009)

	for i: int in range(-4, 5):
		var y := i * 0.245
		var w := 2.0 * sqrt(1.25 * 1.25 - y * y)
		k.mat(Color("354047"), 0.08, 0.71)
		k.box(Vector3(w, 0.034, 0.025), 0.006,
			Vector3(0, y, 1.083))

	# Vier außen sitzende Wägezellen.
	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		k.mat(GELB, 0.50, 0.54)
		k.box(Vector3(0.271, 0.16, 0.234), 0.017,
			Vector3(0, 1.42, 1.096))
		k.mat(DUNKEL, 0.76, 0.44)
		k.box(Vector3(0.186, 0.044, 0.158), 0.007,
			Vector3(0, 1.477, 1.096))
		k.pop()

	# Die Anzeige zeigt an der rechten Seite nach außen.
	k.push(Vector3(1.413, 0, 0.691), Vector3(0, -90, 0))
	k.mat(GELB, 0.48, 0.56)
	k.box(Vector3(0.53, 0.34, 0.125), 0.017)
	_anzeige(k, Vector3(0, 0.022, -0.069), 0.431, 0.197)
	k.pop()


static func _tt_schalter(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.75, 0.48)
	k.box(Vector3(0.61, 0.072, 0.43), 0.015,
		Vector3(0, 0.036, 0))

	for x: float in [-0.247, 0.247]:
		for z: float in [-0.157, 0.157]:
			_bolzen(k, Vector3(x, 0.072, z), Vector3.UP, 0.015)

	k.mat(GRUEN, 0.60, 0.54)
	k.box(Vector3(0.31, 0.581, 0.262), 0.019,
		Vector3(0, 0.346, 0.057))

	k.mat(DUNKEL, 0.74, 0.46)
	k.box(Vector3(0.249, 0.353, 0.024), 0.008,
		Vector3(0, 0.321, -0.08))

	for i: int in 5:
		k.mat(STAHL, 0.77, 0.44)
		k.box(Vector3(0.17, 0.012, 0.013), 0.002,
			Vector3(0, 0.23 + i * 0.035, -0.096))

	k.mat(GELB, 0.48, 0.56)
	k.box(Vector3(0.70, 0.535, 0.327), 0.029,
		Vector3(0, 0.8325, 0.0615))
	k.mat(DUNKEL, 0.73, 0.48)
	k.box(Vector3(0.636, 0.47, 0.038), 0.011,
		Vector3(0, 0.833, -0.116))

	_anzeige(k, Vector3(0.12, 0.914, -0.146), 0.284, 0.152)

	k.mat(SCHWARZ, 0.74, 0.46)
	_scheibe(k, Vector3(-0.159, 0.741, -0.151),
		Vector3.BACK, 0.091, 0.061, 14)
	k.mat(CHROM, 0.85, 0.33)
	_stab(k, Vector3(-0.159, 0.741, -0.166),
		Vector3(-0.231, 0.971, -0.194), 0.019, 10)

	k.mat(ROT, 0.41, 0.47)
	_stab(k, Vector3(-0.214, 0.91, -0.189),
		Vector3(-0.244, 1.006, -0.194), 0.031, 12, 0.005)

	for i: int in 3:
		k.mat(STRAHL if i == 0 else OCKER, 0.21, 0.34,
			0.68 if i == 0 else 0.0)
		_scheibe(k, Vector3(0.047 + i * 0.073, 0.746, -0.143),
			Vector3.BACK, 0.021, 0.022, 10, 0.002)

	k.push(Vector3(0.104, 0.648, -0.139), Vector3(0, 180, 0))
	_schild(k, "TKM-4", 0.047)
	k.pop()


# ---------------------------------------------------------------------------
# Lidar
# ---------------------------------------------------------------------------

static func _li_sockel(k: MeshKit) -> void:
	for i: int in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var d := Vector3(cos(a), 0, sin(a))
		var fuss := d * 0.308 + Vector3.UP * 0.032
		var oben := d * 0.073 + Vector3.UP * 0.865

		k.mat(DUNKEL, 0.77, 0.45)
		_scheibe(k, fuss, Vector3.UP, 0.042, 0.064, 12, 0.005)

		k.mat(GRUEN, 0.64, 0.49)
		_rohr(k, fuss, oben, 0.032, 0.009, 10)

		k.mat(CHROM, 0.84, 0.33)
		var mitte := fuss.lerp(oben, 0.39)
		_scheibe(k, mitte, oben - fuss, 0.041, 0.055, 10, 0.004)

		k.mat(STAHL, 0.79, 0.45)
		_stab(k, fuss.lerp(oben, 0.30),
			Vector3(0, 0.445, 0), 0.016, 8)

	k.mat(DUNKEL, 0.78, 0.46)
	_stab(k, Vector3(0, 0.394, 0),
		Vector3(0, 1.184, 0), 0.061, 12)

	k.mat(GELB, 0.47, 0.55)
	_scheibe(k, Vector3(0, 0.84, 0), Vector3.UP,
		0.137, 0.13, 16, 0.014)

	k.mat(GRUEN, 0.61, 0.53)
	k.box(Vector3(0.42, 0.31, 0.281), 0.023,
		Vector3(0, 0.984, -0.047))

	k.mat(DUNKEL, 0.74, 0.49)
	k.box(Vector3(0.38, 0.274, 0.029), 0.008,
		Vector3(0, 0.984, -0.194))

	_anzeige(k, Vector3(-0.044, 1.015, -0.216), 0.221, 0.136)

	for i: int in 3:
		k.mat(GELB if i == 2 else STAHL, 0.59, 0.45)
		_scheibe(k, Vector3(0.119, 0.94 + i * 0.058, -0.222),
			Vector3.FORWARD, 0.021, 0.032, 10)

	k.mat(CHROM, 0.85, 0.35)
	_scheibe(k, Vector3(0, 1.165, 0), Vector3.UP,
		0.109, 0.083, 16, 0.006)
	k.mat(SCHWARZ, 0.77, 0.43)
	_scheibe(k, Vector3(0, 1.225, 0), Vector3.UP,
		0.157, 0.068, 20, 0.005)
	k.mat(GELB, 0.51, 0.54)
	_scheibe(k, Vector3(0, 1.273, 0), Vector3.UP,
		0.144, 0.054, 20, 0.005)

	_kabel(k, PackedVector3Array([
		Vector3(0.18, 0.929, 0.03),
		Vector3(0.228, 0.79, 0.071),
		Vector3(0.157, 0.68, 0.104),
		Vector3(0.057, 0.661, 0),
	]), 0.011)


static func _li_kopf(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.78, 0.44)
	_scheibe(k, Vector3(0, 0.038, 0), Vector3.UP,
		0.142, 0.076, 20, 0.005)
	k.mat(GELB, 0.49, 0.55)
	_scheibe(k, Vector3(0, 0.078, 0), Vector3.UP,
		0.16, 0.039, 20, 0.004)

	k.mat(GRUEN, 0.62, 0.51)
	k.box(Vector3(0.468, 0.377, 0.30), 0.036,
		Vector3(0, 0.275, -0.004))

	k.mat(SCHWARZ, 0.77, 0.45)
	k.box(Vector3(0.437, 0.279, 0.045), 0.013,
		Vector3(0, 0.288, -0.165))

	k.mat(Color("381d23"), 0.64, 0.13, 0.07)
	k.box(Vector3(0.394, 0.236, 0.021), 0.009,
		Vector3(0, 0.288, -0.1895))

	k.mat(LASER, 0.37, 0.16, 0.55)
	k.box(Vector3(0.343, 0.014, 0.006), 0.002,
		Vector3(0, 0.287, -0.198))

	k.mat(Color("a5564d"), 0.54, 0.18, 0.11)
	k.box(Vector3(0.26, 0.008, 0.005), 0.001,
		Vector3(-0.042, 0.365, -0.198))

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.48, 0.56)
		k.box(Vector3(0.059, 0.313, 0.263), 0.014,
			Vector3(s * 0.2455, 0.273, 0.001))
		for y: float in [0.163, 0.377]:
			_bolzen(k, Vector3(s * 0.245, y, -0.1305),
				Vector3.FORWARD, 0.011)

	for i: int in 7:
		k.mat(STAHL, 0.79, 0.41)
		k.box(Vector3(0.367, 0.014, 0.067), 0.003,
			Vector3(0, 0.159 + i * 0.037, 0.1665))

	k.mat(GELB, 0.48, 0.55)
	k.box(Vector3(0.48, 0.052, 0.332), 0.012,
		Vector3(0, 0.474, -0.019))


# ---------------------------------------------------------------------------
# Kleberover
# Das Haus ist ein offener, doppelkonturierter Druckbehälter.
# Die beiden Spiralrippen sitzen auf seinen seitlichen Flanken.
# ---------------------------------------------------------------------------

static func _kl_rumpf(k: MeshKit) -> void:
	# Unterwanne mit weichem Querschnitt und abgesetzter Bugschürze.
	k.mat(PETROL, 0.48, 0.47)
	_koerper(k, [
		Vector4(-1.15, 0.239, 0.115, 0.203),
		Vector4(-1.104, 0.416, 0.174, 0.224),
		Vector4(-0.92, 0.559, 0.211, 0.254),
		Vector4(-0.61, 0.618, 0.248, 0.278),
		Vector4(-0.20, 0.641, 0.261, 0.281),
		Vector4(0.39, 0.626, 0.247, 0.267),
		Vector4(0.83, 0.538, 0.208, 0.241),
		Vector4(1.08, 0.36, 0.163, 0.213),
		Vector4(1.15, 0.172, 0.105, 0.188),
	], 28)

	k.mat(NACHT, 0.35, 0.58)
	k.box(Vector3(0.98, 0.103, 1.73), 0.042,
		Vector3(0, 0.0515, -0.025))

	k.mat(CREME, 0.37, 0.47)
	_koerper(k, [
		Vector4(-1.095, 0.326, 0.107, 0.303),
		Vector4(-0.97, 0.495, 0.178, 0.351),
		Vector4(-0.738, 0.574, 0.211, 0.371),
		Vector4(-0.542, 0.55, 0.184, 0.373),
		Vector4(-0.427, 0.401, 0.12, 0.374),
	], 24)

	# Halslager und Aufnahmen des Frontgreifers.
	k.mat(GUMMI, 0.09, 0.71)
	_scheibe(k, Vector3(0, 0.55, -0.935),
		Vector3.BACK, 0.194, 0.151, 20, 0.012)
	k.mat(STAHL, 0.79, 0.40)
	_scheibe(k, Vector3(0, 0.55, -0.989),
		Vector3.BACK, 0.173, 0.047, 18, 0.005)

	for s: float in [-1.0, 1.0]:
		k.mat(NACHT, 0.66, 0.49)
		k.box(Vector3(0.095, 0.17, 0.142), 0.018,
			Vector3(s * 0.237, 0.15, -1.069))
		_lager(k, Vector3(s * 0.281, 0.15, -1.097),
			Vector3(s, 0, 0), 0.070)

	# Seitliche Sattelschienen nehmen das Gewicht des Hauses auf.
	for s: float in [-1.0, 1.0]:
		k.mat(GUMMI, 0.08, 0.71)
		_oval(k, Vector3(s * 0.443, 0.412, 0.253),
			Vector3(0.175, 0.132, 0.612), 18, 8)

		k.mat(HAUT, 0.22, 0.37)
		_oval(k, Vector3(s * 0.478, 0.446, 0.267),
			Vector3(0.156, 0.107, 0.551), 18, 8)

		k.mat(CREME, 0.42, 0.48)
		k.box(Vector3(0.166, 0.192, 0.597), 0.034,
			Vector3(s * 0.593, 0.266, -0.259))

		k.mat(NACHT, 0.59, 0.49)
		k.box(Vector3(0.035, 0.125, 0.466), 0.009,
			Vector3(s * 0.679, 0.266, -0.259))

		for i: int in 4:
			k.mat(HAUT, 0.22, 0.40)
			k.box(Vector3(0.027, 0.081, 0.054), 0.005,
				Vector3(s * 0.70, 0.266, -0.4 + i * 0.094))

		_kabel(k, PackedVector3Array([
			Vector3(s * 0.598, 0.315, -0.503),
			Vector3(s * 0.639, 0.398, -0.588),
			Vector3(s * 0.561, 0.467, -0.723),
			Vector3(s * 0.451, 0.438, -0.828),
		]), 0.018)

	_kl_haus(k)

	# Heckstoßfänger und Rückleuchten.
	k.mat(NACHT, 0.46, 0.57)
	k.box(Vector3(0.642, 0.129, 0.131), 0.024,
		Vector3(0, 0.193, 1.074))

	for s: float in [-1.0, 1.0]:
		k.mat(ROT, 0.26, 0.28, 0.44)
		k.box(Vector3(0.117, 0.045, 0.019), 0.005,
			Vector3(s * 0.219, 0.204, 1.140))


## Außenradius des Hauses auf Höhe y.
## Wird zugleich für die anliegenden Spiralrippen verwendet.
static func _hausradius(y: float) -> float:
	var profil: Array[Vector2] = [
		Vector2(0.32, 0.405),
		Vector2(0.415, 0.548),
		Vector2(0.545, 0.657),
		Vector2(0.725, 0.702),
		Vector2(0.891, 0.697),
		Vector2(1.045, 0.648),
		Vector2(1.18, 0.535),
		Vector2(1.265, 0.397),
		Vector2(1.306, 0.347),
	]

	for i: int in range(profil.size() - 1):
		var a := profil[i]
		var b := profil[i + 1]
		if y <= b.x:
			return lerpf(a.y, b.y, clampf(
				(y - a.x) / (b.x - a.x), 0.0, 1.0))
	return 0.347


static func _kl_haus(k: MeshKit) -> void:
	k.push(Vector3(0, 0, 0.311))

	# Außenhaut, Lukenrand, Innenhaut und Behälterboden.
	# Die Luke bleibt über dem gesamten Innenraum offen.
	k.mat(HAUS, 0.32, 0.40)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.32),
		Vector2(0.405, 0.32),
		Vector2(0.548, 0.415),
		Vector2(0.657, 0.545),
		Vector2(0.702, 0.725),
		Vector2(0.697, 0.891),
		Vector2(0.648, 1.045),
		Vector2(0.535, 1.18),
		Vector2(0.397, 1.265),
		Vector2(0.347, 1.306),
		Vector2(0.347, 1.335),
		Vector2(0.302, 1.335),
		Vector2(0.302, 1.286),
		Vector2(0.365, 1.228),
		Vector2(0.496, 1.151),
		Vector2(0.602, 1.021),
		Vector2(0.651, 0.875),
		Vector2(0.656, 0.732),
		Vector2(0.615, 0.564),
		Vector2(0.512, 0.451),
		Vector2(0.391, 0.369),
		Vector2(0, 0.369),
	]), 36, 48.0)

	k.mat(KUPFER, 0.58, 0.39)
	k.lathe(PackedVector2Array([
		Vector2(0.358, 1.288),
		Vector2(0.377, 1.302),
		Vector2(0.377, 1.334),
		Vector2(0.36, 1.35),
		Vector2(0.302, 1.35),
		Vector2(0.302, 1.328),
		Vector2(0.337, 1.328),
		Vector2(0.337, 1.288),
		Vector2(0.358, 1.288),
	]), 32, 25.0)

	k.mat(HONIG, 0.45, 0.37)
	_ring(k, Vector3(0, 1.331, 0), Vector3.UP,
		0.337, 0.014, 32, 6)

	# Umlaufende Fassreifen an den beiden Schultern.
	for y: float in [0.505, 1.137]:
		var r := _hausradius(y)
		k.mat(FUGE, 0.43, 0.51)
		_ring(k, Vector3(0, y, 0), Vector3.UP, r, 0.026, 36, 6)
		k.mat(KUPFER, 0.59, 0.37)
		_ring(k, Vector3(0, y + 0.024, 0), Vector3.UP,
			_hausradius(y + 0.024), 0.018, 36, 6)

	# Zwei gegenüberliegende Posthornspiralen.
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array()
		var q := PackedVector3Array()
		for i: int in range(57):
			var u := float(i) / 56.0
			var a := u * TAU * 1.82 - 1.27
			var r := 0.045 + 0.345 * u
			var y := 0.802 + r * cos(a)
			var z := r * 1.08 * sin(a)
			var radius := _hausradius(y)
			var x := sqrt(maxf(0.001, radius * radius - z * z))
			p.push_back(Vector3(s * (x + 0.004), y, z))
			q.push_back(Vector3(s * (x + 0.025), y, z))

		k.mat(FUGE, 0.37, 0.49)
		k.tube(p, 0.033, 8, true)
		k.mat(KUPFER, 0.55, 0.37)
		k.tube(q, 0.021, 8, true)

		var c := p[0]
		k.mat(HONIG, 0.53, 0.35)
		_scheibe(k, c, Vector3(s, 0, 0), 0.071, 0.053, 14, 0.006)

		# Verschlüsse des Lukenrings.
		for z: float in [-0.136, 0.136]:
			k.mat(DUNKEL, 0.75, 0.46)
			k.box(Vector3(0.063, 0.068, 0.073), 0.008,
				Vector3(s * 0.349, 1.292, z))

	k.pop()


## Der Kopf ist ein schwenkbarer Geräteblock.
## Die Ohren sind gestaffelte Kühlbleche mit Durchlüftung.
static func _kl_kopf(k: MeshKit) -> void:
	k.mat(GUMMI, 0.12, 0.67)
	_scheibe(k, Vector3(0, 0, 0.014), Vector3.BACK,
		0.157, 0.142, 18, 0.009)

	k.mat(PETROL, 0.45, 0.45)
	_koerper(k, [
		Vector4(-0.467, 0.151, 0.108, -0.015),
		Vector4(-0.433, 0.234, 0.177, 0.004),
		Vector4(-0.353, 0.283, 0.209, 0.016),
		Vector4(-0.25, 0.30, 0.222, 0.024),
		Vector4(-0.122, 0.28, 0.211, 0.018),
		Vector4(-0.018, 0.229, 0.175, 0.006),
		Vector4(0.075, 0.143, 0.128, 0),
	], 24)

	k.mat(CREME, 0.36, 0.43)
	_oval(k, Vector3(0, -0.113, -0.346),
		Vector3(0.252, 0.115, 0.136), 20, 10)

	# Zwei unabhängige Scheinwerfer mit eingelassenen Linsen.
	for s: float in [-1.0, 1.0]:
		var x := s * 0.141
		k.mat(NACHT, 0.65, 0.44)
		_scheibe(k, Vector3(x, 0.039, -0.438),
			Vector3.FORWARD, 0.103, 0.087, 18, 0.009)

		k.mat(STAHL, 0.82, 0.34)
		_ring(k, Vector3(x, 0.039, -0.482),
			Vector3.BACK, 0.085, 0.014, 18, 6)

		k.mat(IRIS, 0.21, 0.22, 0.55)
		_scheibe(k, Vector3(x, 0.039, -0.483),
			Vector3.FORWARD, 0.074, 0.024, 18, 0.004)

		k.mat(LICHT, 0.14, 0.18, 0.91)
		_oval(k, Vector3(x, 0.039, -0.489),
			Vector3(0.057, 0.057, 0.026), 14, 8)

		k.mat(PETROL, 0.46, 0.44)
		k.box(Vector3(0.207, 0.036, 0.113), 0.013,
			Vector3(x, 0.133, -0.446))

		# Dreieckiger Kühlkörper mit hellen Lamellen.
		k.mat(PETROL, 0.57, 0.45)
		k.push(Vector3(0, 0, -0.228))
		k.extrude(PackedVector2Array([
			Vector2(s * 0.105, 0.174),
			Vector2(s * 0.257, 0.142),
			Vector2(s * 0.272, 0.322),
			Vector2(s * 0.228, 0.304),
		]), 0.135, 0.008)
		k.pop()

		for j: int in 3:
			var y := 0.201 + j * 0.029
			k.mat(KUPFER, 0.67, 0.40)
			k.box(Vector3(0.096 - j * 0.017, 0.013, 0.021),
				0.002, Vector3(s * (0.204 + j * 0.011), y, -0.301))

		# Fühlerfüße liegen genau bei (+/-0.17, 0.27, -0.05).
		k.mat(NACHT, 0.59, 0.48)
		_stab(k, Vector3(s * 0.17, 0.127, -0.088),
			Vector3(s * 0.17, 0.265, -0.05), 0.041, 12)
		k.mat(CHROM, 0.82, 0.34)
		_scheibe(k, Vector3(s * 0.17, 0.258, -0.05),
			Vector3.UP, 0.049, 0.024, 12)

	# Frontkamera und Luftschlitze unter den Scheinwerfern.
	k.mat(AUGE, 0.57, 0.24)
	k.box(Vector3(0.087, 0.047, 0.039), 0.009,
		Vector3(0, -0.092, -0.473))
	k.mat(GLAS, 0.28, 0.17, 0.32)
	_scheibe(k, Vector3(0, -0.092, -0.493),
		Vector3.FORWARD, 0.017, 0.012, 12)

	for i: int in range(-2, 3):
		k.mat(NACHT, 0.56, 0.52)
		k.box(Vector3(0.019, 0.038, 0.019), 0.004,
			Vector3(i * 0.031, -0.167, -0.455))


static func _kl_fuehler(k: MeshKit) -> void:
	k.mat(NACHT, 0.63, 0.45)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.044, 0),
		Vector2(0.05, 0.011),
		Vector2(0.05, 0.039),
		Vector2(0.032, 0.067),
		Vector2(0.027, 0.09),
		Vector2(0, 0.09),
	]), 12)

	k.mat(HAUT, 0.23, 0.35)
	k.lathe(PackedVector2Array([
		Vector2(0, 0.074),
		Vector2(0.026, 0.074),
		Vector2(0.023, 0.16),
		Vector2(0.017, 0.385),
		Vector2(0.025, 0.429),
		Vector2(0, 0.429),
	]), 12)

	for y: float in [0.10, 0.135, 0.394]:
		k.mat(TUPFEN, 0.28, 0.45)
		_scheibe(k, Vector3(0, y, 0), Vector3.UP,
			0.027, 0.014, 10, 0.002)

	k.mat(KUPFER, 0.58, 0.38)
	_scheibe(k, Vector3(0, 0.419, 0), Vector3.UP,
		0.034, 0.028, 12, 0.003)

	k.mat(HONIG, 0.31, 0.28)
	_oval(k, Vector3(0, 0.454, 0),
		Vector3(0.046, 0.046, 0.046), 12, 8)

	k.mat(GLAS, 0.20, 0.19, 0.55)
	_oval(k, Vector3(0, 0.454, -0.038),
		Vector3(0.022, 0.021, 0.012), 10, 6)


## Weicher Träger mit quer laufenden Wellen und Haftpolstern.
static func _kl_sohle(k: MeshKit) -> void:
	k.mat(TUPFEN, 0.06, 0.57)
	k.push(Vector3(0, 0.033, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(1.22, 2.14, 0.47, 6),
		0.154, 0.035, 42.0)
	k.pop()

	k.mat(HAUT, 0.04, 0.33)
	k.push(Vector3(0, -0.015, 0), Vector3(90, 0, 0))
	k.extrude(MeshKit.round_rect(1.30, 2.20, 0.51, 7),
		0.101, 0.029, 42.0)
	k.pop()

	# Jede Welle taucht über ihre gesamte Länge in die Grundsohle ein.
	for i: int in 13:
		var z := -0.935 + float(i) * 0.1558
		var t := maxf(0.0, absf(z) - 0.54)
		var w := 0.105 + sqrt(maxf(0.01, 0.49 * 0.49 - t * t))
		var p := PackedVector3Array()

		for j: int in 13:
			var f := float(j) / 12.0
			var x := lerpf(-w, w, f)
			p.push_back(Vector3(x, -0.080,
				z + 0.037 * cos(f * TAU)))

		k.mat(TUPFEN if i % 3 else HAUT, 0.03, 0.37)
		k.tube(p, 0.030, 8, true)

	# Kleine ovale Haftfelder an den Flanken.
	for s: float in [-1.0, 1.0]:
		for i: int in 7:
			var z := -0.64 + i * 0.213
			var x := 0.606 if absf(z) < 0.59 else 0.59
			k.mat(BAUCH if i % 3 == 0 else TUPFEN, 0.06, 0.34)
			_oval(k, Vector3(s * x, 0.014, z),
				Vector3(0.041, 0.031, 0.062), 10, 6)

	k.mat(NACHT, 0.30, 0.56)
	k.push(Vector3(0, 0.087, 0), Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(0.99, 1.77, 0.30, 4),
		MeshKit.round_rect(0.82, 1.60, 0.25, 4),
		0.045
	)
	k.pop()


## Kleine Ladeschaufel mit offenem Maul und versteifter Schneidkante.
static func _kl_greifer(k: MeshKit) -> void:
	k.mat(NACHT, 0.72, 0.45)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT,
		0.079, 0.394, 16, 0.007)

	for s: float in [-1.0, 1.0]:
		k.mat(KUPFER, 0.61, 0.43)
		_scheibe(k, Vector3(s * 0.201, 0, 0),
			Vector3.RIGHT, 0.067, 0.034, 14, 0.004)

		k.mat(PETROL, 0.56, 0.48)
		_wange(k, s * 0.176, PackedVector2Array([
			Vector2(0.026, 0.054),
			Vector2(-0.128, 0.067),
			Vector2(-0.355, -0.008),
			Vector2(-0.405, -0.127),
			Vector2(-0.328, -0.159),
			Vector2(-0.087, -0.069),
			Vector2(0.023, -0.054),
		]), 0.072, 0.009)

	k.mat(DUNKEL, 0.76, 0.45)
	_stab(k, Vector3(-0.224, -0.075, -0.335),
		Vector3(0.224, -0.075, -0.335), 0.045, 12, 0.004)

	k.mat(CREME, 0.46, 0.48)
	var seite := PackedVector2Array([
		Vector2(-0.293, -0.085),
		Vector2(-0.346, -0.235),
		Vector2(-0.696, -0.274),
		Vector2(-0.677, -0.218),
		Vector2(-0.535, -0.115),
		Vector2(-0.408, 0.061),
		Vector2(-0.352, 0.094),
	])

	for s: float in [-1.0, 1.0]:
		_wange(k, s * 0.233, seite, 0.034, 0.005)

	k.mat(PETROL, 0.64, 0.46)
	_wange(k, 0, PackedVector2Array([
		Vector2(-0.305, -0.064),
		Vector2(-0.341, -0.221),
		Vector2(-0.388, -0.26),
		Vector2(-0.691, -0.285),
		Vector2(-0.695, -0.249),
		Vector2(-0.405, -0.219),
		Vector2(-0.378, -0.19),
		Vector2(-0.347, -0.051),
	]), 0.455, 0.005)

	k.mat(CHROM, 0.87, 0.30)
	k.box(Vector3(0.494, 0.036, 0.078), 0.005,
		Vector3(0, -0.288, -0.682))

	for i: int in 5:
		k.mat(STAHL, 0.81, 0.37)
		k.box(Vector3(0.039, 0.027, 0.12), 0.004,
			Vector3(-0.192 + i * 0.096, -0.259, -0.626))


## Niedrige, geschlossene Linsenform mit unregelmäßigem Rand.
static func _kl_schleim(k: MeshKit) -> void:
	var n := 32
	var p := PackedVector3Array()
	var ix := PackedInt32Array()
	var farben := PackedColorArray()
	var rng := RandomNumberGenerator.new()
	rng.seed = 60419

	var radien := PackedFloat32Array()
	for i: int in n:
		var a := TAU * i / n
		var r := 0.41 + 0.022 * sin(a * 5.0) + rng.randf_range(-0.018, 0.018)
		if i % 8 == 0:
			r = 0.45
		radien.push_back(minf(0.45, r))

	for j: int in 4:
		var f: float = [1.0, 0.994, 0.80, 0.43][j]
		var y: float = [0.0, 0.009, 0.021, 0.027][j]

		for i: int in n:
			var a := TAU * i / n
			var r := radien[i] * f
			var h := y
			if j > 1:
				h += 0.0015 * sin(a * 3.0 + j)
			p.push_back(Vector3(cos(a) * r, h, sin(a) * r))
			farben.push_back(HAUT.lerp(GLAS, 0.22 + 0.19 * j))

	for j: int in 3:
		for i: int in n:
			var a := j * n + i
			var b := j * n + (i + 1) % n
			ix.append_array(PackedInt32Array([
				a, b, b + n, a, b + n, a + n
			]))

	var unten := p.size()
	p.push_back(Vector3.ZERO)
	farben.push_back(TUPFEN)
	var oben := p.size()
	p.push_back(Vector3(0.017, 0.03, -0.02))
	farben.push_back(GLAS)

	for i: int in n:
		var j := (i + 1) % n
		ix.append_array(PackedInt32Array([
			unten, j, i,
			oben, 3 * n + i, 3 * n + j
		]))

	k.mat(GLAS, 0.04, 0.095, 0.025)
	k.raw(p, ix, 61.0, farben)

	for q: Vector3 in [
		Vector3(-0.19, 0.021, 0.13),
		Vector3(0.24, 0.019, -0.075),
		Vector3(0.148, 0.023, 0.131),
	]:
		k.mat(Color("a1e4d5"), 0.03, 0.07)
		_oval(k, q, Vector3(0.035, 0.006, 0.027), 10, 5)


# ---------------------------------------------------------------------------
# Navigationsdüsen
# ---------------------------------------------------------------------------

## Hohle Düsenglocke mit geschlossenem Halsansatz.
## Lokale +Y-Achse zeigt in Ausströmrichtung.
static func _glocke(k: MeshKit, p: Vector3,
		d: Vector3, r: float, l: float) -> void:
	k.push_dir(p, d)

	k.mat(DUNKEL, 0.79, 0.43)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(r * 0.63, 0),
		Vector2(r * 0.68, l * 0.13),
		Vector2(r * 0.48, l * 0.34),
		Vector2(r * 0.56, l * 0.51),
		Vector2(r * 0.84, l * 0.82),
		Vector2(r, l * 0.95),
		Vector2(r, l),
		Vector2(r * 0.83, l),
		Vector2(r * 0.73, l * 0.88),
		Vector2(r * 0.42, l * 0.56),
		Vector2(r * 0.30, l * 0.36),
		Vector2(r * 0.30, l * 0.21),
		Vector2(0, l * 0.21),
	]), 14, 27.0)

	k.mat(CHROM, 0.87, 0.30)
	_ring(k, Vector3(0, l * 0.943, 0), Vector3.UP,
		r * 0.927, r * 0.071, 14, 5)

	k.mat(MESSING, 0.75, 0.41)
	_scheibe(k, Vector3(0, l * 0.125, 0), Vector3.UP,
		r * 0.725, l * 0.11, 12, 0.001)
	k.pop()


static func _nd_einzel(k: MeshKit) -> void:
	# Magnetfuß, Klebeebene bei z = 0.
	k.mat(GUMMI, 0.12, 0.71)
	_scheibe(k, Vector3(0, 0, -0.015),
		Vector3.BACK, 0.15, 0.030, 20, 0.003)
	k.mat(DUNKEL, 0.80, 0.45)
	_scheibe(k, Vector3(0, 0, -0.047),
		Vector3.BACK, 0.144, 0.052, 20, 0.005)
	k.mat(GELB, 0.47, 0.55)
	_scheibe(k, Vector3(0, 0, -0.076),
		Vector3.BACK, 0.122, 0.034, 18, 0.004)

	# Kugeltank mit Innenhaut und zwei geschlossenen Polen.
	k.mat(GRUEN, 0.63, 0.45)
	k.push_dir(Vector3(0, 0, -0.175), Vector3.FORWARD)
	k.lathe(PackedVector2Array([
		Vector2(0, -0.105),
		Vector2(0.053, -0.091),
		Vector2(0.091, -0.053),
		Vector2(0.105, 0),
		Vector2(0.091, 0.053),
		Vector2(0.053, 0.091),
		Vector2(0, 0.105),
	]), 16, 50.0)
	k.pop()

	k.mat(STAHL, 0.78, 0.42)
	_ring(k, Vector3(0, 0, -0.175), Vector3.BACK,
		0.104, 0.011, 16, 6)

	k.mat(MESSING, 0.78, 0.41)
	_stab(k, Vector3(0, 0, -0.256),
		Vector3(0, 0, -0.31), 0.043, 10, 0.003)

	k.mat(ROT, 0.42, 0.50)
	_stab(k, Vector3(-0.074, 0.047, -0.272),
		Vector3(0.074, 0.047, -0.272), 0.012, 8, 0.002)
	k.mat(STAHL, 0.78, 0.44)
	_stab(k, Vector3(0, 0.021, -0.272),
		Vector3(0, 0.05, -0.272), 0.014, 8)

	_glocke(k, Vector3(0, 0, -0.293), Vector3.FORWARD, 0.084, 0.127)

	# Sicherungsbügel über dem Tank.
	k.mat(GELB, 0.54, 0.51)
	k.tube(MeshKit.smooth_points(PackedVector3Array([
		Vector3(-0.095, 0.057, -0.064),
		Vector3(-0.111, 0.085, -0.149),
		Vector3(-0.086, 0.112, -0.237),
		Vector3(0, 0.122, -0.253),
		Vector3(0.086, 0.112, -0.237),
		Vector3(0.111, 0.085, -0.149),
		Vector3(0.095, 0.057, -0.064),
	]), 2), 0.011, 7, true)


static func _nd_vierer(k: MeshKit) -> void:
	k.mat(GUMMI, 0.13, 0.68)
	_scheibe(k, Vector3(0, 0, -0.014),
		Vector3.BACK, 0.183, 0.028, 20, 0.004)

	k.mat(GRUEN, 0.63, 0.49)
	k.push(Vector3(0, 0, -0.079))
	k.extrude(MeshKit.round_rect(0.333, 0.333, 0.065, 3),
		0.118, 0.009)
	k.pop()

	k.mat(DUNKEL, 0.78, 0.45)
	_scheibe(k, Vector3(0, 0, -0.164),
		Vector3.BACK, 0.147, 0.105, 16, 0.008)

	for i: int in 4:
		k.push(Vector3.ZERO, Vector3(0, 0, i * 90.0))
		k.mat(MESSING, 0.76, 0.43)
		_stab(k, Vector3(0, 0.108, -0.173),
			Vector3(0, 0.17, -0.173), 0.057, 10, 0.003)
		_glocke(k, Vector3(0, 0.159, -0.173), Vector3.UP,
			0.071, 0.116)

		k.mat(GELB, 0.52, 0.53)
		k.box(Vector3(0.072, 0.061, 0.09), 0.008,
			Vector3(0.096, 0.096, -0.15))
		k.pop()

	k.mat(GELB, 0.49, 0.54)
	_scheibe(k, Vector3(0, 0, -0.235),
		Vector3.BACK, 0.125, 0.071, 16, 0.007)

	k.mat(STAHL, 0.79, 0.40)
	_scheibe(k, Vector3(0, 0, -0.283),
		Vector3.BACK, 0.087, 0.054, 14, 0.005)
	k.mat(SCHWARZ, 0.71, 0.48)
	_scheibe(k, Vector3(0, 0, -0.325),
		Vector3.BACK, 0.059, 0.05, 12, 0.004)

	k.mat(STRAHL, 0.22, 0.25, 0.55)
	_ring(k, Vector3(0, 0, -0.342), Vector3.BACK,
		0.044, 0.006, 14, 5)


## Vier nach vorne offene Mulden in zwei Reihen.
## Die Grundplatte nimmt die Magnetfüße auf.
static func _nd_ablage(k: MeshKit) -> void:
	k.mat(GRUEN, 0.63, 0.51)
	k.box(Vector3(1.10, 0.70, 0.058), 0.019,
		Vector3(0, 0, 0.146))

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.77, 0.47)
		k.box(Vector3(0.056, 0.647, 0.166), 0.009,
			Vector3(s * 0.511, 0, 0.057))
		for y: float in [-0.255, 0.255]:
			_bolzen(k, Vector3(s * 0.511, y, -0.026),
				Vector3.FORWARD, 0.014)

	for x: float in [-0.245, 0.245]:
		for y: float in [-0.169, 0.169]:
			k.push(Vector3(x, y, 0))

			k.mat(GUMMI, 0.09, 0.68)
			_scheibe(k, Vector3(0, 0, 0.101),
				Vector3.BACK, 0.151, 0.039, 20, 0.004)

			k.mat(STAHL, 0.78, 0.45)
			k.push(Vector3(0, 0, 0.032))
			k.frame(MeshKit.ngon(0.165, 20),
				MeshKit.ngon(0.145, 20), 0.172)
			k.pop()

			# Untere Halbschale als geschlossener extrudierter Bogen.
			var mulde := PackedVector2Array()
			for i: int in 13:
				var a := PI + PI * i / 12.0
				mulde.push_back(Vector2(cos(a), sin(a)) * 0.163)
			for i: int in range(12, -1, -1):
				var a := PI + PI * i / 12.0
				mulde.push_back(Vector2(cos(a), sin(a)) * 0.141)

			k.mat(GELB, 0.49, 0.55)
			k.push(Vector3(0, 0, -0.108))
			k.extrude(mulde, 0.134, 0.003)
			k.pop()

			k.mat(ROT, 0.39, 0.52)
			k.box(Vector3(0.077, 0.047, 0.098), 0.006,
				Vector3(0, 0.144, -0.071))
			k.pop()


# ---------------------------------------------------------------------------
# Ausklappbarer Antennenmast
# ---------------------------------------------------------------------------

## Der Stahlrohrbock trägt das untere Gelenk.
## Zwischen den beiden Wangen bleiben 0,62 m frei.
static func _ma_fuss(k: MeshKit) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(sx * 0.535, 0.035, sz * 0.535)
			k.mat(DUNKEL, 0.78, 0.47)
			k.box(Vector3(0.23, 0.07, 0.23), 0.012, p)
			_bolzen(k, p + Vector3(0, 0.035, 0), Vector3.UP, 0.025)

			k.mat(GRUEN, 0.68, 0.49)
			_rohr(k, Vector3(sx * 0.535, 0.057, sz * 0.535),
				Vector3(sx * 0.358, 0.77, 0),
				0.052, 0.012, 12)

		k.mat(STAHL, 0.77, 0.46)
		_rohr(k, Vector3(sx * 0.535, 0.091, -0.535),
			Vector3(sx * 0.535, 0.091, 0.535), 0.044, 0.011, 10)

		k.mat(GELB, 0.49, 0.55)
		_wange(k, sx * 0.36, PackedVector2Array([
			Vector2(-0.231, 0.473),
			Vector2(-0.089, 0.846),
			Vector2(-0.047, 0.891),
			Vector2(0.046, 0.891),
			Vector2(0.094, 0.849),
			Vector2(0.228, 0.473),
			Vector2(0.109, 0.459),
			Vector2(0, 0.669),
			Vector2(-0.109, 0.459),
		]), 0.10, 0.008)

		k.mat(DUNKEL, 0.77, 0.45)
		_scheibe(k, Vector3(sx * 0.368, 0.8, 0),
			Vector3.RIGHT, 0.10, 0.116, 16, 0.005)
		_lager(k, Vector3(sx * 0.426, 0.8, 0),
			Vector3(sx, 0, 0), 0.081)

	for z: float in [-0.535, 0.535]:
		k.mat(STAHL, 0.78, 0.46)
		_rohr(k, Vector3(-0.535, 0.093, z),
			Vector3(0.535, 0.093, z), 0.044, 0.011, 10)

	# Windenbock auf der Rückseite.
	k.mat(GRUEN, 0.65, 0.50)
	k.box(Vector3(0.76, 0.079, 0.217), 0.012,
		Vector3(0, 0.154, 0.465))
	_holm(k, Vector3(-0.505, 0.103, 0.521),
		Vector3(-0.323, 0.157, 0.446), 0.072, 0.075)
	_holm(k, Vector3(0.505, 0.103, 0.521),
		Vector3(0.323, 0.157, 0.446), 0.072, 0.075)

	for s: float in [-1.0, 1.0]:
		k.mat(DUNKEL, 0.77, 0.46)
		k.box(Vector3(0.055, 0.261, 0.158), 0.009,
			Vector3(s * 0.227, 0.286, 0.457))

	k.mat(STAHL, 0.80, 0.39)
	_stab(k, Vector3(-0.289, 0.36, 0.457),
		Vector3(0.329, 0.36, 0.457), 0.043, 12)

	k.mat(DUNKEL, 0.78, 0.45)
	_scheibe(k, Vector3(0, 0.36, 0.457),
		Vector3.RIGHT, 0.103, 0.384, 16)

	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.50, 0.54)
		_scheibe(k, Vector3(s * 0.186, 0.36, 0.457),
			Vector3.RIGHT, 0.149, 0.034, 16, 0.005)

	k.mat(CHROM, 0.84, 0.36)
	for i: int in 8:
		_ring(k, Vector3(-0.147 + i * 0.042, 0.36, 0.457),
			Vector3.RIGHT, 0.115, 0.021, 14, 6)

	k.mat(STAHL, 0.79, 0.42)
	_holm(k, Vector3(0.311, 0.36, 0.457),
		Vector3(0.311, 0.543, 0.457), 0.03, 0.038)
	k.mat(GUMMI, 0.09, 0.79)
	_stab(k, Vector3(0.294, 0.543, 0.457),
		Vector3(0.452, 0.543, 0.457), 0.024, 10)

	# Bedienkasten vor der Winde.
	k.mat(GELB, 0.49, 0.56)
	k.box(Vector3(0.414, 0.278, 0.211), 0.018,
		Vector3(0, 0.241, -0.486))
	k.mat(DUNKEL, 0.76, 0.46)
	k.box(Vector3(0.368, 0.235, 0.032), 0.008,
		Vector3(0, 0.241, -0.601))
	_anzeige(k, Vector3(-0.037, 0.271, -0.622),
		0.219, 0.129)

	k.mat(ROT, 0.40, 0.47)
	_scheibe(k, Vector3(0.117, 0.226, -0.628),
		Vector3.FORWARD, 0.035, 0.042, 12, 0.004)


## Vier geschweißte Eckrohre und sechs Fachwerkfelder.
## Untere Zunge und obere Gabel haben ihre X-Achsen bei 0 und 2,8.
static func _ma_glied(k: MeshKit) -> void:
	var r := 0.032
	var a := 0.267
	var y0 := 0.163
	var y1 := 2.61

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.mat(GRUEN, 0.68, 0.49)
			_rohr(k, Vector3(sx * a, y0, sz * a),
				Vector3(sx * a, y1, sz * a), r, 0.008, 10)

	# Querrahmen und diagonale Rohrstreben.
	for j: int in 7:
		var y := lerpf(y0, y1, float(j) / 6.0)
		for s: float in [-1.0, 1.0]:
			k.mat(STAHL, 0.76, 0.46)
			_rohr(k, Vector3(-a, y, s * a),
				Vector3(a, y, s * a), 0.021, 0.006, 8)
			_rohr(k, Vector3(s * a, y, -a),
				Vector3(s * a, y, a), 0.021, 0.006, 8)

			if j < 6:
				var y2 := lerpf(y0, y1, float(j + 1) / 6.0)
				var d := 1.0 if j % 2 == 0 else -1.0

				k.mat(GRUEN, 0.66, 0.52)
				_rohr(k, Vector3(-d * a, y, s * a),
					Vector3(d * a, y2, s * a), 0.019, 0.006, 8)
				_rohr(k, Vector3(s * a, y, d * a),
					Vector3(s * a, y2, -d * a), 0.019, 0.006, 8)

	# Schmale Zunge am unteren Ende.
	k.mat(GELB, 0.50, 0.54)
	_wange(k, 0, PackedVector2Array([
		Vector2(-0.218, 0.19),
		Vector2(-0.079, -0.019),
		Vector2(-0.043, -0.049),
		Vector2(0.043, -0.049),
		Vector2(0.079, -0.019),
		Vector2(0.218, 0.19),
		Vector2(0.199, 0.227),
		Vector2(-0.199, 0.227),
	]), 0.318, 0.008)

	k.mat(DUNKEL, 0.79, 0.45)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT,
		0.05, 0.352, 16, 0.004)

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.80, 0.43)
		_scheibe(k, Vector3(s * 0.177, 0, 0),
			Vector3.RIGHT, 0.039, 0.014, 12, 0.002)

		k.mat(GELB, 0.49, 0.55)
		_holm(k, Vector3(s * 0.267, 0.169, -0.265),
			Vector3(s * 0.12, 0.131, -0.112),
			0.055, 0.058)
		_holm(k, Vector3(s * 0.267, 0.169, 0.265),
			Vector3(s * 0.12, 0.131, 0.112),
			0.055, 0.058)

	# Obere Gabel mit 0,38 m lichter Weite.
	for s: float in [-1.0, 1.0]:
		k.mat(GELB, 0.49, 0.55)
		_wange(k, s * 0.232, PackedVector2Array([
			Vector2(-0.273, 2.564),
			Vector2(-0.263, 2.641),
			Vector2(-0.066, 2.816),
			Vector2(-0.038, 2.846),
			Vector2(0.038, 2.846),
			Vector2(0.066, 2.816),
			Vector2(0.263, 2.641),
			Vector2(0.273, 2.564),
			Vector2(0.146, 2.559),
			Vector2(0, 2.705),
			Vector2(-0.146, 2.559),
		]), 0.084, 0.006)

		k.mat(DUNKEL, 0.78, 0.44)
		_scheibe(k, Vector3(s * 0.235, 2.8, 0),
			Vector3.RIGHT, 0.05, 0.09, 14, 0.004)
		_lager(k, Vector3(s * 0.28, 2.8, 0),
			Vector3(s, 0, 0), 0.043)

	# Koaxialkabel an einer Innenkante mit drei Schellen.
	k.mat(GUMMI, 0.08, 0.79)
	_stab(k, Vector3(-0.23, 0.173, 0.232),
		Vector3(-0.23, 2.596, 0.232), 0.013, 8, 0.001)

	for y: float in [0.19, 1.386, 2.585]:
		k.mat(MESSING, 0.72, 0.44)
		k.box(Vector3(0.073, 0.04, 0.073), 0.005,
			Vector3(-0.248, y, 0.248))


## Antennenträger mit drei Peitschen, zwei Dipolen und Gitterreflektor.
static func _ma_spitze(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.78, 0.45)
	_scheibe(k, Vector3.ZERO, Vector3.RIGHT,
		0.05, 0.35, 16, 0.004)

	k.mat(GELB, 0.49, 0.54)
	_wange(k, 0, PackedVector2Array([
		Vector2(-0.043, -0.031),
		Vector2(-0.151, 0.164),
		Vector2(-0.13, 0.238),
		Vector2(0.13, 0.238),
		Vector2(0.151, 0.164),
		Vector2(0.043, -0.031),
	]), 0.318, 0.009)

	k.mat(GRUEN, 0.67, 0.49)
	_rohr(k, Vector3(0, 0.157, 0),
		Vector3(0, 1.117, 0), 0.052, 0.012, 12)
	_rohr(k, Vector3(-0.789, 0.432, 0),
		Vector3(0.789, 0.432, 0), 0.042, 0.010, 12)

	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.78, 0.44)
		_rohr(k, Vector3(0, 0.208, 0),
			Vector3(s * 0.643, 0.43, 0), 0.025, 0.007, 10)

	k.mat(GRUEN, 0.61, 0.53)
	k.box(Vector3(0.389, 0.277, 0.276), 0.022,
		Vector3(0, 0.54, 0.031))
	k.mat(DUNKEL, 0.74, 0.46)
	k.box(Vector3(0.345, 0.206, 0.032), 0.008,
		Vector3(0, 0.54, -0.117))

	k.push(Vector3(0, 0.54, -0.135), Vector3(0, 180, 0))
	_schild(k, "TKM-8", 0.068)
	k.pop()

	# Unterschiedliche freie Längen und schlanke Federfüße.
	var peitschen: Array[Vector4] = [
		Vector4(-0.695, 0.432, 2.19, -0.119),
		Vector4(0.0, 1.025, 2.55, 0.035),
		Vector4(0.695, 0.432, 1.912, 0.143),
	]

	for q: Vector4 in peitschen:
		var p := Vector3(q.x, q.y, 0)
		k.mat(DUNKEL, 0.77, 0.45)
		_stab(k, p, p + Vector3.UP * 0.121, 0.038, 12)

		for i: int in 5:
			k.mat(CHROM, 0.87, 0.34)
			_scheibe(k, p + Vector3.UP * (0.046 + i * 0.018),
				Vector3.UP, 0.042, 0.011, 10, 0.001)

		var l := q.z - q.y
		var pts := PackedVector3Array([
			p + Vector3.UP * 0.11,
			p + Vector3(q.w * 0.04, l * 0.27, 0.006),
			p + Vector3(q.w * 0.25, l * 0.54, 0.026),
			p + Vector3(q.w * 0.62, l * 0.79, 0.072),
			p + Vector3(q.w, l, 0.115),
		])

		k.mat(STAHL, 0.80, 0.41)
		k.tube(pts, 0.013, 8, true,
			PackedFloat32Array([0.015, 0.013, 0.011, 0.009, 0.007]))

		k.mat(WEISS, 0.31, 0.48)
		_oval(k, pts[pts.size() - 1],
			Vector3(0.012, 0.017, 0.012), 8, 5)

	# Zwei kurze symmetrische Dipole quer zum Mast.
	for i: int in 2:
		var y := 0.778 + i * 0.183
		var w := 0.95 if i == 0 else 0.727
		var z := 0.173 + i * 0.054

		k.mat(GRUEN, 0.65, 0.49)
		_stab(k, Vector3(0, y, 0),
			Vector3(0, y, z), 0.023, 10)
		k.mat(SCHWARZ, 0.56, 0.51)
		k.box(Vector3(0.144, 0.067, 0.063), 0.009,
			Vector3(0, y, z))

		for s: float in [-1.0, 1.0]:
			k.mat(CHROM, 0.83, 0.36)
			_stab(k, Vector3(s * 0.057, y, z),
				Vector3(s * w, y, z), 0.012, 8, 0.001)
			k.mat(DUNKEL, 0.71, 0.46)
			_stab(k, Vector3(s * (w - 0.042), y, z),
				Vector3(s * w, y, z), 0.016, 8, 0.001)

	_ma_schuessel(k)

	# Leuchte am Fuß der mittleren Peitsche.
	k.mat(DUNKEL, 0.72, 0.47)
	_stab(k, Vector3(0, 1.06, 0),
		Vector3(0.105, 1.126, 0), 0.025, 10)
	k.mat(ROT, 0.30, 0.23, 0.87)
	_oval(k, Vector3(0.106, 1.155, 0),
		Vector3(0.036, 0.051, 0.036), 12, 7)


static func _ma_schuessel(k: MeshKit) -> void:
	# Parabolisches Drahtgitter mit ringförmigen Querverbindungen.
	var mitte := Vector3(0, 0.803, -0.115)
	k.mat(DUNKEL, 0.76, 0.46)
	_stab(k, Vector3(0, 0.803, 0.026),
		mitte, 0.044, 12)

	k.mat(STAHL, 0.81, 0.39)
	_scheibe(k, mitte, Vector3.BACK, 0.057, 0.046, 14)

	for i: int in 12:
		var a := TAU * i / 12.0
		var d := Vector3(cos(a), sin(a), 0)
		var p := PackedVector3Array()

		for j: int in 6:
			var f := float(j) / 5.0
			p.push_back(mitte + d * (0.258 * f)
				+ Vector3.FORWARD * (0.094 * f * f))

		k.mat(CHROM, 0.84, 0.35)
		k.tube(p, 0.0065, 6, true)

	for i: int in range(1, 6):
		var f := float(i) / 5.0
		k.mat(STAHL, 0.79, 0.40)
		_ring(k, mitte + Vector3.FORWARD * (0.094 * f * f),
			Vector3.BACK, 0.258 * f,
			0.009 if i == 5 else 0.0055, 24, 5)

	var fokus := mitte + Vector3.FORWARD * 0.159
	for i: int in 3:
		var a := TAU * i / 3.0
		k.mat(DUNKEL, 0.73, 0.46)
		_stab(k, mitte + Vector3(cos(a) * 0.254,
			sin(a) * 0.254, -0.093), fokus, 0.008, 6, 0.001)

	k.mat(MESSING, 0.73, 0.41)
	_scheibe(k, fokus, Vector3.BACK, 0.026, 0.05, 10, 0.002)


## Vier Meter zwischen den äußeren Enden der beiden Seilösen.
## Das Spannschloss besitzt einen tatsächlich offenen Innenraum.
static func _ma_abspannung(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		k.mat(STAHL, 0.84, 0.38)
		_stab(k, Vector3(0, 0, s * 0.214),
			Vector3(0, 0, s * 1.904), 0.009, 8, 0.001)

		k.mat(CHROM, 0.86, 0.35)
		_stab(k, Vector3(0, 0, s * 0.128),
			Vector3(0, 0, s * 0.252), 0.017, 10, 0.002)
		_stab(k, Vector3(0, 0, s * 1.838),
			Vector3(0, 0, s * 1.916), 0.019, 10, 0.002)

		k.mat(DUNKEL, 0.76, 0.47)
		_ring(k, Vector3(0, 0, s * 1.94),
			Vector3.UP, 0.046, 0.014, 16, 6)

		k.mat(MESSING, 0.76, 0.41)
		_scheibe(k, Vector3(0, 0, s * 0.156),
			Vector3.BACK, 0.033, 0.034, 6, 0.003)

	k.mat(GRUEN, 0.69, 0.48)
	k.push(Vector3.ZERO, Vector3(90, 0, 0))
	k.frame(
		MeshKit.round_rect(0.12, 0.308, 0.042, 3),
		MeshKit.round_rect(0.062, 0.204, 0.025, 3),
		0.058
	)
	k.pop()

	k.mat(GELB, 0.49, 0.55)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(0.026, 0.068, 0.068), 0.004,
			Vector3(s * 0.046, 0, 0))
