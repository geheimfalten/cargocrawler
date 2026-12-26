extends RefCounted
## Bruecken und Uebergaenge fuer das Rohrbuendel in den Gaengen (models/ausstattung_b.gd, "rohrbuendel").
## Alle Stuecke liegen laengs X, Mitte im Ursprung, Wandebene bei z = WAND. Sie passen an beiden Enden ans Buendel und
## aneinander. Laeuft der Strang gegen ein Hindernis, taucht er mit rohr_bogen in die Wand ab, geht im Hohlraum mit
## rohr_innen weiter, weicht mit rohr_steig nach oben aus und kommt mit rohr_bogen wieder heraus.
## _l: das besondere Ende liegt bei -X, _r: bei +X.

const B := preload("res://models/ausstattung_b.gd")
const WAND := 0.12              ## Wandflaeche hinter der Rohrachse
const ACHSE := -0.01075         ## Rohrachse, wie beim fertigen Buendel
const INNEN := 0.235            ## Rohrachse im Hohlraum hinter den Platten
const STUFE := 0.6              ## so hoch steigt rohr_steig
const LAENGE := {"rohrbuendel": 2.0, "rohr_meter": 1.0, "rohr_halb": 0.5, "rohr_schott_l": 0.4, "rohr_schott_r": 0.4,
	"rohr_bogen_l": 0.5, "rohr_bogen_r": 0.5, "rohr_steig_l": 1.3, "rohr_steig_r": 1.3, "rohr_innen": 1.3}
const FARBEN: Array[Color] = [Color("497679"), Color("a45a39"), Color("7d8988"), Color("52626a")]
const RADIEN: Array[float] = [0.048, 0.041, 0.052, 0.038]


static func ids() -> PackedStringArray:
	return ["rohr_meter", "rohr_halb", "rohr_schott_l", "rohr_schott_r", "rohr_bogen_l", "rohr_bogen_r", "rohr_steig_l", "rohr_steig_r", "rohr_innen"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var s := -1.0 if id.ends_with("_l") else 1.0
	match id:
		"rohr_meter": _gerade(k, 0.5, [-0.26, 0.26])
		"rohr_halb": _gerade(k, 0.25, [0.0])
		"rohr_schott_l", "rohr_schott_r": _schott(k, s)
		"rohr_bogen_l", "rohr_bogen_r": _bogen(k, s)
		"rohr_steig_l", "rohr_steig_r": _steig(k, s)
		"rohr_innen": _innen(k)
	return k


static func _hoehe(i: int) -> float:
	return (1.5 - float(i)) * 0.171


## Streckenzug mit runden Ecken
static func _rund(p: PackedVector3Array, r: float) -> PackedVector3Array:
	var out := PackedVector3Array([p[0]])
	for i in range(1, p.size() - 1):
		var u := (p[i - 1] - p[i]).normalized()
		var v := (p[i + 1] - p[i]).normalized()
		var halb := u.angle_to(v) * 0.5
		var m := p[i] + (u + v).normalized() * (r / sin(halb))
		var a := p[i] + u * (r / tan(halb)) - m
		var b := p[i] + v * (r / tan(halb)) - m
		for n in 7:
			out.push_back(m + a.slerp(b, n / 6.0))
	out.push_back(p[p.size() - 1])
	return out


static func _rohr(k: MeshKit, i: int, p: PackedVector3Array) -> void:
	k.mat(FARBEN[i], 0.58, 0.55).tube(p, RADIEN[i], 14)


## Muffe oder Kragen rund um das Rohr
static func _ring(k: MeshKit, i: int, at: Vector3, dir: Vector3, breit: float, dick: float, col: Color) -> void:
	k.mat(col, 0.66, 0.5).push_dir(at, dir)
	k.cyl(RADIEN[i] + dick, breit, 14, 0.003).pop()


static func _flansch(k: MeshKit, i: int, x: float, s: float) -> void:
	k.push(Vector3(0, 0, ACHSE))
	B._rohrflansch(k, x - s * 0.0037, _hoehe(i), s, RADIEN[i])
	k.pop()


## Farbring, damit man die Leitung wiedererkennt
static func _band(k: MeshKit, i: int, x: float) -> void:
	k.mat(B.GELB if i != 1 else B.ELFENBEIN, 0.17, 0.62).push_dir(Vector3(x, _hoehe(i), ACHSE), Vector3.RIGHT)
	k.cyl(RADIEN[i] + 0.0028, 0.03, 12, 0.001).pop()


## Tragschiene mit vier Schellen
static func _schiene(k: MeshKit, x: float, z: float, tief: float) -> void:
	k.mat(B.GUSS, 0.72, 0.47).box(Vector3(0.09, 0.715, 0.02), 0.005, Vector3(x, 0, tief - 0.01))
	for i in 4:
		var y := _hoehe(i)
		k.mat(B.GUSS, 0.66, 0.5).box(Vector3(0.05, 0.025, tief - z - 0.02), 0.003, Vector3(x, y, (tief + z) * 0.5 - 0.01))
		_ring(k, i, Vector3(x, y, z), Vector3.RIGHT, 0.05, 0.008, Color("8e9997"))
	for y: float in [-0.332, 0.332]:
		B._bolzen(k, Vector3(x, y, tief - 0.02), 0.009)


static func _gerade(k: MeshKit, h: float, schienen: Array) -> void:
	for i in 4:
		_rohr(k, i, PackedVector3Array([Vector3(-h + 0.04, _hoehe(i), ACHSE), Vector3(h - 0.04, _hoehe(i), ACHSE)]))
		for s: float in [-1.0, 1.0]:
			_flansch(k, i, s * h, s)
			_band(k, i, s * (h - 0.11))
	for x: float in schienen:
		_schiene(k, x, ACHSE, WAND)


## Der Strang verschwindet in einer Stirnwand. s: auf dieser Seite liegt sie.
static func _schott(k: MeshKit, s: float) -> void:
	for i in 4:
		var y := _hoehe(i)
		_rohr(k, i, PackedVector3Array([Vector3(-s * 0.16, y, ACHSE), Vector3(s * 0.32, y, ACHSE)]))
		_flansch(k, i, -s * 0.2, -s)
		_band(k, i, -s * 0.09)
		_ring(k, i, Vector3(s * 0.175, y, ACHSE), Vector3.RIGHT, 0.03, 0.016, B.STAHL)
	k.mat(B.GUSS, 0.6, 0.55).box(Vector3(0.016, 0.76, 0.2), 0.004, Vector3(s * 0.192, 0, WAND - 0.1))
	for y: float in [-0.352, 0.352]:
		for z: float in [0.05, -0.05]:
			k.mat(B.STAHL, 0.82, 0.38).bolt(Vector3(s * 0.184, y, WAND - 0.1 + z), Vector3(-s, 0, 0), 0.009)


## Zwei Boegen: aus dem Gang durch eine Blende in den Hohlraum der Wand. s: auf dieser Seite ist er in der Wand.
static func _bogen(k: MeshKit, s: float) -> void:
	var x := s * -0.03
	for i in 4:
		var y := _hoehe(i)
		_rohr(k, i, _rund(PackedVector3Array([Vector3(-s * 0.21, y, ACHSE), Vector3(x, y, ACHSE), Vector3(x, y, INNEN), Vector3(s * 0.25, y, INNEN)]), 0.1))
		_flansch(k, i, -s * 0.25, -s)
		_ring(k, i, Vector3(x, y, WAND - 0.018), Vector3.BACK, 0.028, 0.014, B.STAHL)
		_ring(k, i, Vector3(s * 0.225, y, INNEN), Vector3.RIGHT, 0.045, 0.009, B.GUSS)
	k.mat(B.GUSS, 0.6, 0.55).box(Vector3(0.21, 0.76, 0.014), 0.004, Vector3(x, 0, WAND - 0.007))
	for y: float in [-0.355, 0.355]:
		for w: float in [-0.08, 0.08]:
			B._bolzen(k, Vector3(x + w, y, WAND - 0.014), 0.009)


## In der Wand nach oben ausweichen. s: auf dieser Seite liegt der Strang STUFE hoeher.
static func _steig(k: MeshKit, s: float) -> void:
	for i in 4:
		var y := _hoehe(i)
		_rohr(k, i, _rund(PackedVector3Array([Vector3(-s * 0.65, y, INNEN), Vector3(-s * 0.47, y, INNEN), Vector3(s * 0.47, y + STUFE, INNEN), Vector3(s * 0.65, y + STUFE, INNEN)]), 0.25))
		_ring(k, i, Vector3(-s * 0.625, y, INNEN), Vector3.RIGHT, 0.045, 0.009, B.GUSS)
		_ring(k, i, Vector3(s * 0.625, y + STUFE, INNEN), Vector3.RIGHT, 0.045, 0.009, B.GUSS)
	_innentraeger(k, -s * 0.625, 0.0)
	_innentraeger(k, s * 0.625, STUFE)


static func _innentraeger(k: MeshKit, x: float, versatz: float) -> void:
	k.mat(B.GUSS, 0.72, 0.47).box(Vector3(0.038, 0.60, 0.011), 0.002, Vector3(x, versatz, INNEN + 0.0575))
	for i: int in [1, 3]:
		var anfang: float = RADIEN[i] + 0.002
		k.box(Vector3(0.032, 0.026, 0.059 - anfang), 0.002, Vector3(x, versatz + _hoehe(i), INNEN + (anfang + 0.059) * 0.5))


static func _innen(k: MeshKit) -> void:
	for i in 4:
		var y := _hoehe(i)
		_rohr(k, i, PackedVector3Array([Vector3(-0.65, y, INNEN), Vector3(0.65, y, INNEN)]))
		for s: float in [-1.0, 1.0]:
			_ring(k, i, Vector3(s * 0.625, y, INNEN), Vector3.RIGHT, 0.045, 0.009, B.GUSS)
	for s: float in [-1.0, 1.0]:
		_innentraeger(k, s * 0.625, 0.0)
	k.mat(B.GUSS, 0.72, 0.47).box(Vector3(0.06, 0.66, 0.012), 0.003, Vector3(0, 0, INNEN + 0.052))
	for i: int in [0, 1, 3]:
		var anfang: float = RADIEN[i] - 0.007
		k.box(Vector3(0.044, 0.026, 0.053 - anfang), 0.002, Vector3(0, _hoehe(i), INNEN + (anfang + 0.053) * 0.5))


## Enden eines Stuecks: [Ort, Richtung nach aussen]. Eine Stirnwand zaehlt nicht, dort ist die Leitung versorgt.
static func enden(id: String) -> Array:
	var h: float = LAENGE[id] * 0.5
	var l := Vector3(-h, 0, ACHSE)
	var r := Vector3(h, 0, ACHSE)
	match id:
		"rohr_schott_l": return [[r, Vector3.RIGHT]]
		"rohr_schott_r": return [[l, Vector3.LEFT]]
		"rohr_bogen_l": l.z = INNEN
		"rohr_bogen_r": r.z = INNEN
		"rohr_innen", "rohr_steig_l", "rohr_steig_r":
			l.z = INNEN
			r.z = INNEN
	if id == "rohr_steig_l": l.y = STUFE
	if id == "rohr_steig_r": r.y = STUFE
	return [[l, Vector3.LEFT], [r, Vector3.RIGHT]]
