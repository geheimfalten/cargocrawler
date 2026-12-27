extends RefCounted

## CARGOCRAWLER – Außenmodelle der Privatyacht und der Händlerschiffe.
## Jedes Schiff ist ein einziges Modell aus getrennten Einzelkörpern.
## Ursprung mittig unter der Rumpfhaut, Bug -Z, Heck +Z, oben +Y.
## Die Baukoordinaten verwenden Meter.
##
## Die Spanten folgen den achteckigen Querschnitten der Schiffspläne.
## Bei den Händlern bleiben Laderaum und Verkaufsöffnung tatsächlich offen.
## Die großen Anbauten sind für die Gesamtansicht vereinfacht.

const LACK := Color("c4672a")
const BRAUN := Color("7b4a2d")
const ROST := Color("8a4a30")
const GRUND := Color("7a3a2c")
const OCKER := Color("b88136")
const ROT := Color("a53e30")
const GELB := Color("e0b324")
const SCHWARZ := Color("1a1d1f")
const STAHL := Color("9aa3a6")
const ALU := Color("bec8ca")
const EISEN := Color("515c60")
const DUNKEL := Color("343f44")
const NAHT := Color("777b78")
const GUMMI := Color("252a2c")
const MESSING := Color("b58e50")
const KUPFER := Color("ae7049")
const CREME := Color("ded6b9")
const PAPIER := Color("e3dbc1")
const HOLZ := Color("986b43")
const HOLZHELL := Color("b58a57")
const SEIL := Color("a28e6c")
const SEILALT := Color("71634e")
const STOFFROT := Color("bc6555")
const STOFFHELL := Color("dbcba9")
const STOFFFLECK := Color("998268")
const GLAS := Color("48656a")
const BILD := Color("122124")
const GRUEN := Color("80d995")
const CYAN := Color("74d9cc")
const WEISS := Color("fff0c8")
const BLAU := Color("42677d")
const AMBER := Color("ffac43")

const PERL := Color("f4f4f0")
const ELFENBEIN := Color("e8e4d8")
const SILBER := Color("c9ced0")
const CHROM := Color("d9dde0")
const GOLD := Color("c9a45a")
const FUGE := Color("2a2f33")
const LUXGLAS := Color("a5c8cc")
const LUXDUNKEL := Color("365566")
const LEUCHT := Color("a6f1f3")
const POSROT := Color("e44f4f")
const POSGRUEN := Color("5be4a0")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK

const WERFT := [
	Color("a9562b"),
	Color("b8652f"),
	Color("8f4a2a"),
	Color("8c5a38"),
	Color("c27b3a"),
	Color("7d4a30"),
	Color("b05e2d"),
	Color("945131"),
	Color("c4672a"),
	Color("98462c"),
]

const YACHT := [
	Color("f4f4f0"),
	Color("e8e4d8"),
	Color("c9ced0"),
	Color("f0f0ec"),
	Color("dfe3e2"),
	Color("efeee8"),
]


static func ids() -> PackedStringArray:
	return PackedStringArray([
		"lx_boot_yacht",
		"ut_boot_alteisenmann",
		"ut_boot_kolonial",
	])


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"lx_boot_yacht":
			_yacht(k)
		"ut_boot_alteisenmann":
			_alteisen(k)
		"ut_boot_kolonial":
			_kolonial(k)
		_:
			push_error("Unbekanntes Außenmodell: " + id)
	return k


# ---------------------------------------------------------------------------
# Grundformen
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c in WERFT or c in [LACK, BRAUN, ROST, GRUND, OCKER, ROT, GELB]:
		k.mat(c, 0.1, 0.72)
	elif c in YACHT or c in [PERL, ELFENBEIN, SILBER]:
		k.mat(c, 0.16, 0.29)
	elif c in [STAHL, ALU, EISEN, DUNKEL, NAHT, MESSING, KUPFER]:
		k.mat(c, 0.8, 0.4)
	elif c in [CHROM, GOLD]:
		k.mat(c, 0.86, 0.23)
	elif c in [GLAS, LUXGLAS, LUXDUNKEL]:
		k.mat(c, 0.22, 0.14)
	elif c in [GUMMI, SCHWARZ, SEIL, SEILALT, STOFFHELL, STOFFROT, STOFFFLECK]:
		k.mat(c, 0.04, 0.84)
	elif c in [CYAN, LEUCHT, POSROT, POSGRUEN, AMBER, WEISS]:
		k.mat(c, 0.09, 0.19)
	else:
		k.mat(c, 0.08, 0.68)


static func _b(
	k: MeshKit, p: Vector3, mass: Vector3, c: Color,
	fase := 0.0, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.box(mass, fase)
	k.pop()


static func _rad(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, c: Color, n := 12, fase := 0.0
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.cyl(r, h, n, fase)
	k.pop()


static func _stab(
	k: MeshKit, a: Vector3, b: Vector3,
	r: float, c: Color, n := 7
) -> void:
	var d := b - a
	if d.length_squared() < 0.0000001:
		return
	_rad(k, (a + b) * 0.5, d, r, d.length() + 0.012, c, n)


static func _holm(
	k: MeshKit, a: Vector3, b: Vector3,
	breite: float, tiefe: float, c: Color
) -> void:
	var d := b - a
	if d.length_squared() < 0.0000001:
		return
	_mat(k, c)
	k.push_dir((a + b) * 0.5, d.normalized())
	k.box(Vector3(breite, d.length() + 0.014, tiefe))
	k.pop()


static func _rohr(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, h: float, wand: float, c: Color, n := 16
) -> void:
	var t := h * 0.5
	var innen := maxf(0.001, r - wand)
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.lathe(PackedVector2Array([
		Vector2(innen, -t),
		Vector2(r, -t),
		Vector2(r, t),
		Vector2(innen, t),
		Vector2(innen, -t),
	]), n)
	k.pop()


static func _ring(
	k: MeshKit, p: Vector3, achse: Vector3,
	r: float, draht: float, c: Color,
	n := 18, seiten := 6
) -> void:
	_mat(k, c)
	k.push_dir(p, achse.normalized())
	k.torus(r, draht, n, seiten)
	k.pop()


static func _kugel(
	k: MeshKit, p: Vector3, radien: Vector3,
	c: Color, n := 12, reihen := 6
) -> void:
	var profil := PackedVector2Array()
	for i: int in range(reihen + 1):
		var a := -PI * 0.5 + PI * float(i) / float(reihen)
		profil.push_back(Vector2(maxf(0.0, cos(a)), sin(a)))
	profil[0] = Vector2(0, -1)
	profil[reihen] = Vector2(0, 1)
	_mat(k, c)
	k.push(p, Vector3.ZERO, radien)
	k.lathe(profil, n, 150.0)
	k.pop()


static func _schrift(
	k: MeshKit, text: String, p: Vector3,
	hoehe: float, c: Color, rot := Vector3.ZERO
) -> void:
	_mat(k, c)
	k.push(p, rot)
	k.label(text, hoehe)
	k.pop()


static func _bolzen(
	k: MeshKit, p: Vector3, achse: Vector3, r := 0.032
) -> void:
	_rad(k, p, achse, r * 1.28, 0.015, DUNKEL, 8)
	_rad(k, p + achse.normalized() * 0.009,
		achse, r, 0.025, STAHL, 6)


static func _warnung(
	k: MeshKit, p: Vector3, w: float, h: float, zahl: int
) -> void:
	_b(k, p, Vector3(w, h, 0.016), SCHWARZ)
	var schritt := w / float(zahl)
	for i: int in zahl:
		var x := -w * 0.5 + (float(i) + 0.5) * schritt
		_b(k, p + Vector3(x, 0, -0.009),
			Vector3(schritt * 0.45, h * 0.86, 0.012),
			GELB, 0, Vector3(0, 0, -19))


static func _flicken(
	k: MeshKit, p: Vector3, w: float, h: float, c: Color
) -> void:
	_b(k, p, Vector3(w, h, 0.012), c)
	for s: float in [-1.0, 1.0]:
		_stab(k, p + Vector3(-w * 0.48, s * h * 0.48, -0.005),
			p + Vector3(w * 0.48, s * h * 0.48, -0.005),
			0.011, NAHT, 5)
		_stab(k, p + Vector3(s * w * 0.48, -h * 0.47, -0.005),
			p + Vector3(s * w * 0.48, h * 0.47, -0.005),
			0.011, NAHT, 5)


## Geschlossenes Dreiecksblech in beliebiger räumlicher Lage.
## Die lokale Z-Achse ist die Flächennormale.
static func _dreieck(
	k: MeshKit, a: Vector3, b: Vector3, c: Vector3,
	dicke: float, farbe: Color
) -> void:
	var ab := b - a
	var ac := c - a
	var n := ab.cross(ac)
	if n.length_squared() < 0.00000001:
		return

	var ex := ab.normalized()
	var ez := n.normalized()
	var ey := ez.cross(ex).normalized()

	var profil := PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0),
		Vector2(ac.dot(ex), ac.dot(ey)),
	])

	_mat(k, farbe)
	k.push_x(Transform3D(Basis(ex, ey, ez), a))
	k.extrude(profil, dicke)
	k.pop()


## Vierseitiges Blech, bei Verwindung aus zwei geschlossenen Hälften.
static func _blech(
	k: MeshKit, a: Vector3, b: Vector3,
	c: Vector3, d: Vector3, dicke: float, farbe: Color
) -> void:
	var ab := b - a
	var ad := d - a
	var n := ab.cross(ad)

	if n.length_squared() < 0.00000001:
		return

	var ez := n.normalized()
	if absf((c - a).dot(ez)) > 0.002:
		_dreieck(k, a, b, c, dicke, farbe)
		_dreieck(k, a, c, d, dicke, farbe)
		return

	var ex := ab.normalized()
	var ey := ez.cross(ex).normalized()
	var ac := c - a
	var profil := PackedVector2Array([
		Vector2.ZERO,
		Vector2(ab.length(), 0),
		Vector2(ac.dot(ex), ac.dot(ey)),
		Vector2(ad.dot(ex), ad.dot(ey)),
	])

	_mat(k, farbe)
	k.push_x(Transform3D(Basis(ex, ey, ez), a))
	k.extrude(profil, dicke)
	k.pop()


# ---------------------------------------------------------------------------
# Stationsbauweise
#
# Stationen enthalten s, Halbbreite, halbe Höhe, Eckabschrägung
# und Höhenversatz. s wächst vom Heck zum Bug.
#
# Flächen 0 Dach, 1 obere rechte Schräge, 2 rechte Bordwand,
# 3 rechte Kimm, 4 Boden, 5 linke Kimm, 6 linke Bordwand,
# 7 obere linke Schräge.
# ---------------------------------------------------------------------------

static func _station(stationen: Array, s: float) -> Array:
	for i: int in range(stationen.size() - 1):
		var a: Array = stationen[i]
		var b: Array = stationen[i + 1]
		if s <= float(b[0]) + 0.00001:
			var f := clampf(
				(s - float(a[0])) / (float(b[0]) - float(a[0])),
				0.0, 1.0
			)
			return [
				s,
				lerpf(a[1], b[1], f),
				lerpf(a[2], b[2], f),
				lerpf(a[3], b[3], f),
				lerpf(a[4], b[4], f),
			]
	return stationen[-1]


static func _querschnitt(
	stationen: Array, s: float, mitte: float, boden: float
) -> PackedVector3Array:
	var q := _station(stationen, s)
	var w: float = q[1]
	var h: float = q[2]
	var e: float = q[3]
	var y: float = boden + float(q[4])
	var z := mitte - s

	return PackedVector3Array([
		Vector3(-w + e, y + h, z),
		Vector3(w - e, y + h, z),
		Vector3(w, y + h - e, z),
		Vector3(w, y - h + e, z),
		Vector3(w - e, y - h, z),
		Vector3(-w + e, y - h, z),
		Vector3(-w, y - h + e, z),
		Vector3(-w, y + h - e, z),
	])


static func _offen(typ: int, s: float, seite: int) -> bool:
	if typ == 1 and s > 7.39 and s < 26.01:
		return seite in [0, 1, 2, 6, 7]
	if typ == 2 and s > 7.99 and s < 12.01:
		return seite == 6
	return false


static func _fenster(typ: int, s: float, seite: int) -> bool:
	if typ == 0:
		if seite in [2, 6] and s > 7.99 and s < 17.01:
			return true
		if seite in [0, 1, 7] and s > 19.99 and s < 22.51:
			return true
	elif typ == 1:
		if seite in [0, 1, 7] and s > 27.59 and s < 31.51:
			return true
	elif typ == 2:
		if seite in [0, 1, 7] and s > 19.99 and s < 22.81:
			return true
	return false


static func _rumpf(
	k: MeshKit, stationen: Array, felder: Array,
	mitte: float, boden: float, typ: int
) -> void:
	var lux := typ == 0
	var spantfarbe := SILBER if lux else EISEN
	var stegfarbe := FUGE if lux else BRAUN

	for i: int in range(felder.size() - 1):
		var s0: float = felder[i]
		var s1: float = felder[i + 1]
		var sm := (s0 + s1) * 0.5
		var a := _querschnitt(stationen, s0, mitte, boden)
		var b := _querschnitt(stationen, s1, mitte, boden)

		for j: int in 8:
			var j1 := (j + 1) % 8
			if _offen(typ, sm, j):
				continue

			var ist_glas := _fenster(typ, sm, j)
			var spalten := 3 if j in [0, 4] else 2
			if j in [1, 3, 5, 7]:
				spalten = 1

			var reihen := maxi(1, ceili((s1 - s0) / 1.75))

			for reihe: int in reihen:
				var t0 := float(reihe) / float(reihen)
				var t1 := float(reihe + 1) / float(reihen)
				var a0 := a[j].lerp(b[j], t0)
				var a1 := a[j1].lerp(b[j1], t0)
				var b0 := a[j].lerp(b[j], t1)
				var b1 := a[j1].lerp(b[j1], t1)

				for spalte: int in spalten:
					var f0 := float(spalte) / float(spalten)
					var f1 := float(spalte + 1) / float(spalten)
					var p := a0.lerp(a1, f0)
					var q := a0.lerp(a1, f1)
					var r := b0.lerp(b1, f1)
					var t := b0.lerp(b1, f0)

					var nr := i * 19 + j * 7 + reihe * 3 + spalte * 11
					var farbe: Color
					if lux:
						farbe = YACHT[nr % YACHT.size()]
					else:
						farbe = WERFT[nr % WERFT.size()]

					if ist_glas:
						farbe = LUXGLAS if lux else GLAS

					_blech(k, p, q, r, t, 0.004 if ist_glas else 0.010, farbe)

					# Schmale Längsstege verbinden die Bleche.
					if spalte > 0:
						_stab(k, p, t, 0.016 if lux else 0.024,
							FUGE if lux else DUNKEL, 5)

					if reihe > 0:
						_stab(k, p, q, 0.014 if lux else 0.021,
							FUGE if lux else NAHT, 5)

			_stab(k, a[j], b[j], 0.030 if lux else 0.048, stegfarbe, 6)

	# Spanten bleiben an den offenen Mulden und an der Theke sichtbar.
	for i: int in felder.size():
		var s: float = felder[i]
		var q := _querschnitt(stationen, s, mitte, boden)
		for j: int in 8:
			if typ == 1 and s > 7.41 and s < 25.99 and j in [0, 1, 7]:
				continue
			if typ == 2 and s > 8.01 and s < 11.99 and j == 6:
				continue

			var a := q[j]
			var b := q[(j + 1) % 8]
			_stab(k, a, b, 0.028 if lux else 0.052, spantfarbe, 6)

	# Heckabschluss.
	var hinten := _querschnitt(stationen, 0, mitte, boden)
	_schott(k, hinten, PERL if lux else BRAUN, lux)

	# Geschlossene Stirn mit abgesetzter Bugverglasung.
	var ende: float = stationen[-1][0]
	var vorne := _querschnitt(stationen, ende, mitte, boden)
	_bug(k, vorne, lux)

	if typ == 1:
		for s: float in [7.4, 26.0]:
			_schott(k, _querschnitt(stationen, s, mitte, boden), GRUND, false)

	if not lux:
		_reparaturen(k, stationen, felder, mitte, boden, typ)


static func _schott(
	k: MeshKit, q: PackedVector3Array, c: Color, lux: bool
) -> void:
	var mitte := (q[0] + q[4]) * 0.5
	for i: int in 8:
		var a := q[i]
		var b := q[(i + 1) % 8]
		_dreieck(k, mitte, a, b, 0.012,
			c if i % 3 else (ELFENBEIN if lux else ROST))
		_stab(k, mitte, a, 0.020 if lux else 0.037,
			SILBER if lux else EISEN, 6)


static func _bug(k: MeshKit, q: PackedVector3Array, lux: bool) -> void:
	var mitte := (q[0] + q[4]) * 0.5
	var innen := PackedVector3Array()

	for i: int in 8:
		var d := q[i] - mitte
		innen.push_back(mitte + Vector3(d.x * 0.78, d.y * 0.68, 0))

	for i: int in 8:
		var j := (i + 1) % 8
		_blech(k, q[i], q[j], innen[j], innen[i], 0.010,
			PERL if lux else WERFT[(i * 3) % WERFT.size()])
		_stab(k, innen[i], innen[j], 0.032 if lux else 0.050,
			CHROM if lux else EISEN, 7)

	var kern := mitte - Z * (0.22 if lux else 0.10)
	for i: int in 8:
		var j := (i + 1) % 8
		_dreieck(k, kern, innen[i], innen[j], 0.004,
			LUXDUNKEL if lux else GLAS)
		if i % 2 == 0:
			_stab(k, kern, innen[i], 0.018 if lux else 0.027,
				CHROM if lux else DUNKEL, 6)


static func _reparaturen(
	k: MeshKit, stationen: Array, felder: Array,
	mitte: float, boden: float, typ: int
) -> void:
	for i: int in range(1, felder.size() - 1):
		var s := (float(felder[i]) + float(felder[i + 1])) * 0.5
		var q := _station(stationen, s)
		var x: float = q[1]
		var z := mitte - s

		for seite: float in [-1.0, 1.0]:
			if _offen(typ, s, 6 if seite < 0 else 2):
				continue
			if s > float(stationen[-2][0]):
				continue

			k.push(Vector3(seite * x, boden + float(q[4]), z),
				Vector3(0, -90 * seite, 0))

			if (i + (1 if seite > 0 else 0)) % 3 == 0:
				_flicken(k, Vector3(0, -0.38, -0.009),
					0.84, 0.43, GRUND if i % 2 else OCKER)

			_b(k, Vector3(0, 0.62, -0.012),
				Vector3(0.88, 0.055, 0.034), DUNKEL)
			for dx: float in [-0.35, 0.35]:
				_bolzen(k, Vector3(dx, 0.62, -0.033), -Z, 0.023)

			for j: int in 3:
				_stab(k, Vector3(-0.33 + j * 0.09, 0.12, -0.006),
					Vector3(-0.23 + j * 0.09, 0.24 + j * 0.03, -0.006),
					0.006, STAHL, 5)
			k.pop()


# ---------------------------------------------------------------------------
# Gemeinsame Außenanlagen
# ---------------------------------------------------------------------------

static func _duese(k: MeshKit, p: Vector3, r: float, lang: float, lux: bool) -> void:
	k.push(p)
	var rand := CHROM if lux else STAHL
	var mantel := PERL if lux else BRAUN

	_rohr(k, Z * lang * 0.33, Z, r * 1.08, lang * 0.76,
		r * 0.17, mantel, 18)
	_rohr(k, Z * lang * 0.58, Z, r, lang * 0.82,
		r * 0.14, EISEN, 20)
	_rohr(k, Z * lang * 0.93, Z, r * 1.04, lang * 0.14,
		r * 0.22, rand, 20)
	_rad(k, Z * lang * 0.24, Z, r * 0.88, 0.055, SCHWARZ, 18)
	_rad(k, Z * lang * 0.31, Z, r * 0.30, 0.13, DUNKEL, 12)

	for i: int in 12:
		var a := TAU * float(i) / 12.0
		var d := Vector3(cos(a), sin(a), 0)
		_stab(k, d * r * 0.28 + Z * lang * 0.35,
			d * r * 0.9 + Z * lang * 0.47,
			r * 0.041, rand, 5)
		_b(k, d * r * 1.04 + Z * lang * 0.55,
			Vector3(0.055, r * 0.20, lang * 0.67),
			SILBER if lux else GRUND, 0,
			Vector3(0, 0, rad_to_deg(a)))
	k.pop()


static func _lampe(k: MeshKit, p: Vector3, c: Color, lux := false) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.062, 0), Vector3(0.32, 0.124, 0.26),
		SILBER if lux else BRAUN, 0.018)
	_rad(k, Vector3(0, 0.15, 0), Y, 0.112, 0.09, DUNKEL, 12)
	_rad(k, Vector3(0, 0.235, 0), Y, 0.096, 0.113, c, 12, 0.012)
	_ring(k, Vector3(0, 0.18, 0), Y, 0.098, 0.012,
		CHROM if lux else STAHL, 12, 5)
	k.pop()


static func _strahler(k: MeshKit, p: Vector3, lux := false) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.064, 0), Vector3(0.34, 0.128, 0.25),
		SILBER if lux else GRUND, 0.015)
	_rad(k, Vector3(0, 0.196, 0), Z, 0.167, 0.22,
		PERL if lux else EISEN, 14)
	_rad(k, Vector3(0, 0.196, -0.115), Z, 0.139, 0.025, WEISS, 14)
	_ring(k, Vector3(0, 0.196, -0.119), Z, 0.15,
		0.018, CHROM if lux else STAHL, 14, 5)
	k.pop()


static func _radar(k: MeshKit, p: Vector3, lux: bool, skala := 1.0) -> void:
	k.push(p, Vector3.ZERO, Vector3.ONE * skala)
	var c := PERL if lux else LACK
	var metall := CHROM if lux else EISEN

	_rad(k, Y * 0.063, Y, 0.36, 0.126, c, 16, 0.018)
	_rad(k, Y * 0.36, Y, 0.096, 0.57, metall, 12)
	for i: int in 3:
		var a := TAU * float(i) / 3.0
		_stab(k, Vector3(cos(a) * 0.29, 0.08, sin(a) * 0.29),
			Vector3(0, 0.53, 0), 0.042, metall)
	_rad(k, Y * 0.64, X, 0.125, 0.45, c, 12)

	k.push(Vector3(0, 0.72, 0), Vector3(55, 25, 0))
	_mat(k, c)
	k.lathe(PackedVector2Array([
		Vector2(0, 0),
		Vector2(0.15, 0.012),
		Vector2(0.32, 0.053),
		Vector2(0.51, 0.139),
		Vector2(0.69, 0.26),
		Vector2(0.72, 0.28),
		Vector2(0.71, 0.299),
		Vector2(0.68, 0.279),
		Vector2(0.50, 0.158),
		Vector2(0.31, 0.072),
		Vector2(0.14, 0.031),
		Vector2(0, 0.019),
	]), 24, 55.0)
	_ring(k, Y * 0.279, Y, 0.709, 0.019, metall, 24, 5)

	for i: int in 3:
		var a := TAU * float(i) / 3.0
		_stab(k, Vector3(cos(a) * 0.644, 0.239, sin(a) * 0.644),
			Vector3(0, 0.65, 0), 0.016, metall, 6)
	_rad(k, Y * 0.65, Y, 0.072, 0.17, GOLD if lux else MESSING, 10)
	k.pop()
	k.pop()


static func _landekralle(k: MeshKit, p: Vector3, seite: float) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.12, 0), Vector3(0.47, 0.28, 0.69),
		BRAUN, 0.035)
	_rad(k, Vector3(0, 0.03, 0), Z, 0.157, 0.73, EISEN, 12)
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(0, 0.15, s * 0.21),
			Vector3(seite * 0.17, -0.23, s * 0.34),
			0.072, LACK)
		_stab(k, Vector3(seite * 0.17, -0.23, s * 0.34),
			Vector3(seite * 0.05, -0.28, s * 0.55),
			0.065, EISEN)
		_b(k, Vector3(seite * 0.05, -0.30, s * 0.51),
			Vector3(0.28, 0.065, 0.22), GUMMI, 0.014)
	k.pop()


static func _steuerduese(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p, Vector3(0, -90 * s, 0))
	_b(k, Vector3(0, 0, 0.015), Vector3(0.56, 0.47, 0.13),
		GRUND, 0.035)
	_rohr(k, Vector3(0, 0, -0.065), Z, 0.181, 0.15, 0.031, STAHL, 14)
	_rad(k, Vector3(0, 0, -0.022), Z, 0.153, 0.025, SCHWARZ, 12)
	_ring(k, Vector3(0, 0, -0.13), Z, 0.165, 0.018, ROST, 14, 5)
	k.pop()


static func _maschinenhaut(k: MeshKit, breite: float, y: float, z: float) -> void:
	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * breite, y, z), Vector3(0, -90 * s, 0))
		_b(k, Vector3(0, 0, -0.024),
			Vector3(2.42, 1.18, 0.066), GRUND, 0.022)
		_b(k, Vector3(0, 0, -0.06),
			Vector3(2.18, 0.93, 0.026), SCHWARZ)
		for i: int in 11:
			_b(k, Vector3(-0.95 + i * 0.19, 0, -0.084),
				Vector3(0.105, 0.87, 0.079), EISEN, 0,
				Vector3(0, -22, 0))
		for dx: float in [-1.11, 1.11]:
			for dy: float in [-0.49, 0.49]:
				_bolzen(k, Vector3(dx, dy, -0.064), -Z)
		k.pop()


# ---------------------------------------------------------------------------
# LX – Weiße Privatyacht
# ---------------------------------------------------------------------------

static func _yacht(k: MeshKit) -> void:
	var stationen: Array = [
		[0.0, 3.0, 1.8, 0.9, 0.0],
		[2.0, 4.2, 2.2, 1.2, 0.0],
		[18.0, 4.2, 2.2, 1.2, 0.0],
		[22.5, 3.3, 1.9, 1.1, -0.1],
		[26.0, 1.8, 1.1, 0.7, -0.3],
	]
	var felder: Array = [
		0.0, 2.0, 5.0, 8.0, 11.0, 14.0, 17.0, 18.0,
		20.0, 22.5, 24.2, 26.0,
	]

	_rumpf(k, stationen, felder, 13.0, 2.2, 0)
	_fluegel(k)
	_sprungkranz(k)
	_cockpitglas(k)

	for s: float in [-1.0, 1.0]:
		_flosse(k, s)
		_turbine(k, s)
		_tank(k, s)

		# Durchgehende goldene Zierlinie unterhalb des Fensterbands.
		_stab(k, Vector3(s * 4.205, 1.32, -4.95),
			Vector3(s * 4.205, 1.32, 10.96), 0.023, GOLD, 7)
		_stab(k, Vector3(s * 4.207, 3.16, -4.96),
			Vector3(s * 4.207, 3.16, 10.94), 0.017, CHROM, 6)

		for z: float in [-5.0, 6.0]:
			_fahrwerksklappe(k, Vector3(s * 2.61, 0.015, z), s)

		_duese(k, Vector3(s * 0.89, 2.2, 12.92), 0.61, 1.08, true)

	# Schwenkantenne und Sensoren.
	_radar(k, Vector3(-1.73, 4.365, 4.0), true, 1.53)
	_science(k)

	# Runde Schleuse auf Steuerbord.
	k.push(Vector3(4.204, 2.25, 0), Vector3(0, -90, 0))
	_rad(k, Vector3(0, 0, -0.028), Z, 0.71, 0.085, SILBER, 28)
	_ring(k, Vector3(0, 0, -0.081), Z, 0.635, 0.058, CHROM, 28)
	_rad(k, Vector3(0, 0, -0.092), Z, 0.565, 0.056, PERL, 28)
	_ring(k, Vector3(0, 0, -0.122), Z, 0.476, 0.014, GOLD, 24, 5)
	_rad(k, Vector3(0, 0.126, -0.128), Z, 0.236, 0.021, LUXDUNKEL, 20)
	_ring(k, Vector3(0, 0.126, -0.145), Z, 0.229, 0.021, CHROM, 20)
	_b(k, Vector3(0, -0.28, -0.146),
		Vector3(0.34, 0.052, 0.047), GOLD, 0.012)
	_b(k, Vector3(0, -0.706, -0.28),
		Vector3(1.38, 0.075, 0.65), PERL, 0.018)
	for i: int in 6:
		_b(k, Vector3(0, -0.662, -0.09 - i * 0.09),
			Vector3(1.21, 0.016, 0.043), FUGE)
	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 0.64, -0.71, -0.56),
			Vector3(s * 0.64, -0.34, -0.05), 0.026, CHROM)
	k.pop()

	# Sieben einzeln eingefasste Bugleuchten.
	_b(k, Vector3(0, 1.61, -13.017),
		Vector3(2.39, 0.303, 0.105), SILBER, 0.024)
	for i: int in 7:
		var x := -0.99 + i * 0.33
		_rad(k, Vector3(x, 1.61, -13.076), Z,
			0.137, 0.084, FUGE, 14)
		_rad(k, Vector3(x, 1.61, -13.121), Z,
			0.112, 0.018, WEISS, 14)
		_ring(k, Vector3(x, 1.61, -13.124), Z,
			0.122, 0.012, CHROM, 14, 5)


static func _fluegel(k: MeshKit) -> void:
	# Pfeilung und gekrümmte Profiloberseite aus einzelnen Schalen.
	for s: float in [-1.0, 1.0]:
		var stationen: Array = [
			[0.0, -5.0, 2.0, 0.49, 0.25],
			[2.95, -4.3, 3.15, 0.52, 0.24],
			[4.18, -3.0, 5.22, 0.56, 0.22],
			[5.85, 0.16, 7.12, 0.65, 0.17],
			[6.72, 2.54, 7.52, 0.73, 0.11],
			[7.0, 3.41, 7.42, 0.78, 0.065],
		]
		var profil: Array = [
			[0.0, 0.0],
			[0.047, 0.70],
			[0.17, 0.96],
			[0.36, 1.0],
			[0.65, 0.62],
			[0.84, 0.33],
			[1.0, 0.07],
			[0.84, -0.29],
			[0.45, -0.70],
			[0.14, -0.77],
			[0.035, -0.47],
		]

		for i: int in range(stationen.size() - 1):
			var a: Array = stationen[i]
			var b: Array = stationen[i + 1]

			for j: int in profil.size():
				var j1 := (j + 1) % profil.size()
				var p := _fluegelpunkt(a, profil[j], s)
				var q := _fluegelpunkt(a, profil[j1], s)
				var r := _fluegelpunkt(b, profil[j1], s)
				var t := _fluegelpunkt(b, profil[j], s)
				var c := PERL
				if j in [5, 6]:
					c = ELFENBEIN
				elif j in [7, 8, 9]:
					c = SILBER
				_blech(k, p, q, r, t, 0.010, c)

				if j in [0, 5, 6]:
					_stab(k, p, t, 0.016, FUGE if j == 5 else CHROM, 5)
				if i > 0:
					_stab(k, p, q, 0.014, SILBER, 5)

		var ende: Array = stationen[-1]
		var kern := Vector3(s * 7.0, 0.78, 5.4)
		for j: int in profil.size():
			_dreieck(k, kern, _fluegelpunkt(ende, profil[j], s),
				_fluegelpunkt(ende, profil[(j + 1) % profil.size()], s),
				0.010, CHROM)

		_b(k, Vector3(s * 6.927, 0.79, 4.22),
			Vector3(0.145, 0.129, 0.62),
			POSROT if s < 0 else POSGRUEN, 0.032)

		# Flügelwurzel und Lastanschluss.
		_b(k, Vector3(s * 3.52, 0.64, 0.72),
			Vector3(1.28, 0.34, 5.13), ELFENBEIN, 0.11)
		for z: float in [-0.4, 2.65, 4.83]:
			_stab(k, Vector3(s * 3.78, 0.76, z),
				Vector3(s * 4.62, 0.89, z + 0.62), 0.105, SILBER)


static func _fluegelpunkt(a: Array, profil: Array, s: float) -> Vector3:
	return Vector3(
		s * float(a[0]),
		float(a[3]) + float(a[4]) * float(profil[1]),
		lerpf(a[1], a[2], profil[0])
	)


static func _flosse(k: MeshKit, s: float) -> void:
	k.push(Vector3(s * 3.15, 3.98, 7.6),
		Vector3(0, 0, -14 * s))

	# Lokales Profil in der YZ-Ebene.
	var kontur := PackedVector2Array([
		Vector2(-1.70, 0.0),
		Vector2(-1.32, 0.43),
		Vector2(0.48, 2.28),
		Vector2(0.80, 2.52),
		Vector2(1.26, 2.54),
		Vector2(1.41, 2.42),
		Vector2(1.48, 0.16),
		Vector2(1.30, 0.0),
	])

	for seite: float in [-1.0, 1.0]:
		var mitte := Vector3(seite * 0.10, 0.73, 0.49)
		for i: int in kontur.size():
			var a := kontur[i]
			var b := kontur[(i + 1) % kontur.size()]
			var p := Vector3(seite * (0.13 - a.y * 0.034), a.y, a.x)
			var q := Vector3(seite * (0.13 - b.y * 0.034), b.y, b.x)
			_dreieck(k, mitte, p, q, 0.010, PERL if i != 5 else ELFENBEIN)
			if seite > 0:
				_blech(k, p, q, Vector3(-q.x, q.y, q.z),
					Vector3(-p.x, p.y, p.z), 0.010, SILBER)

		_stab(k, Vector3(seite * 0.113, 0.25, 0.92),
			Vector3(seite * 0.044, 2.36, 1.03), 0.014, FUGE, 5)
		_stab(k, Vector3(seite * 0.089, 1.18, -0.48),
			Vector3(seite * 0.067, 1.85, 0.28), 0.021, GOLD, 6)

	_b(k, Vector3(0, 0.074, 0),
		Vector3(0.42, 0.22, 3.25), ELFENBEIN, 0.07)
	_b(k, Vector3(0, 2.51, 0.99),
		Vector3(0.12, 0.091, 0.39), POSROT if s < 0 else POSGRUEN, 0.022)
	k.pop()


static func _turbine(k: MeshKit, s: float) -> void:
	k.push(Vector3(s * 5.02, 1.20, 4.93))

	# Flaches, ovales Triebwerksgehäuse mit offenen Stirnseiten.
	var abschnitte: Array = [
		[-2.0, 1.22, 0.34],
		[-1.81, 1.46, 0.45],
		[-1.35, 1.58, 0.50],
		[0.58, 1.54, 0.46],
		[1.51, 1.37, 0.36],
		[2.0, 1.23, 0.28],
	]
	for i: int in range(abschnitte.size() - 1):
		var a: Array = abschnitte[i]
		var b: Array = abschnitte[i + 1]
		for j: int in 16:
			var f := TAU * float(j) / 16.0
			var g := TAU * float(j + 1) / 16.0
			var p := Vector3(cos(f) * a[1], sin(f) * a[2], a[0])
			var q := Vector3(cos(g) * a[1], sin(g) * a[2], a[0])
			var r := Vector3(cos(g) * b[1], sin(g) * b[2], b[0])
			var t := Vector3(cos(f) * b[1], sin(f) * b[2], b[0])
			_blech(k, p, q, r, t, 0.010,
				PERL if j < 8 else SILBER)
			if i in [0, 2, 4]:
				_stab(k, p, q, 0.018, CHROM if i == 0 else FUGE, 5)

	_b(k, Vector3(0, 0, -1.65), Vector3(2.51, 0.56, 0.033), FUGE)
	for i: int in 15:
		var x := -1.12 + i * 0.16
		var h := 0.52 * sqrt(1.0 - x * x / 1.55)
		_b(k, Vector3(x, 0, -1.82), Vector3(0.031, h, 0.34),
			CHROM, 0, Vector3(0, 12, 0))

	for j: float in [-1.0, 1.0]:
		_b(k, Vector3(j * 0.56, 0, 1.88),
			Vector3(1.03, 0.38, 0.28), FUGE, 0.05)
		for h: float in [-1.0, 1.0]:
			_b(k, Vector3(j * 0.56, h * 0.167, 2.025),
				Vector3(1.04, 0.045, 0.37), CHROM, 0.012,
				Vector3(h * 8, 0, 0))
		_b(k, Vector3(j * 0.56, 0, 2.025),
			Vector3(0.84, 0.075, 0.025), LEUCHT)

	_b(k, Vector3(0, -0.43, 0), Vector3(1.34, 0.25, 2.89),
		ELFENBEIN, 0.08)
	k.pop()


static func _sprungkranz(k: MeshKit) -> void:
	var p := Vector3(0, 2.2, 12.84)

	_rohr(k, p, Z, 2.17, 0.65, 0.36, SILBER, 36)
	_rohr(k, p + Z * 0.18, Z, 1.84, 0.43, 0.13, FUGE, 36)
	_ring(k, p + Z * 0.34, Z, 2.05, 0.079, CHROM, 36, 7)
	_ring(k, p + Z * 0.365, Z, 1.80, 0.045, LEUCHT, 36, 6)
	_ring(k, p - Z * 0.23, Z, 1.92, 0.035, GOLD, 36, 6)

	for i: int in 24:
		var a := TAU * float(i) / 24.0
		var d := Vector3(cos(a), sin(a), 0)
		k.push(p + d * 1.989, Vector3(0, 0, rad_to_deg(a)))
		_b(k, Vector3.ZERO, Vector3(0.37, 0.46, 0.72),
			PERL if i % 3 else ELFENBEIN, 0.035)
		_b(k, Vector3(-0.11, 0, 0.367),
			Vector3(0.094, 0.31, 0.027), LEUCHT)
		if i % 3 == 0:
			_b(k, Vector3(0.17, 0, -0.22),
				Vector3(0.16, 0.21, 0.62), CHROM, 0.023)
		k.pop()


static func _tank(k: MeshKit, s: float) -> void:
	k.push(Vector3(s * 2.18, -0.48, -2.0), Vector3(90, 0, 0))

	# Zylindrische Außenhaut mit geschlossenen, gerundeten Enden.
	var profil := PackedVector2Array([
		Vector2(0, -2.25),
		Vector2(0.26, -2.19),
		Vector2(0.48, -2.03),
		Vector2(0.63, -1.80),
		Vector2(0.69, -1.56),
		Vector2(0.69, 1.56),
		Vector2(0.63, 1.80),
		Vector2(0.48, 2.03),
		Vector2(0.26, 2.19),
		Vector2(0, 2.25),
		Vector2(0, 2.238),
		Vector2(0.255, 2.178),
		Vector2(0.47, 2.018),
		Vector2(0.618, 1.794),
		Vector2(0.678, 1.555),
		Vector2(0.678, -1.555),
		Vector2(0.618, -1.794),
		Vector2(0.47, -2.018),
		Vector2(0.255, -2.178),
		Vector2(0, -2.238),
	])
	_mat(k, ELFENBEIN)
	k.lathe(profil, 20, 55.0)

	for y: float in [-1.07, 1.07]:
		_rohr(k, Y * y, Y, 0.728, 0.17, 0.046, CHROM, 20)
		_b(k, Vector3(0, y, -0.593),
			Vector3(0.54, 0.25, 0.39), SILBER, 0.04)
		_b(k, Vector3(s * 0.49, y, -0.47),
			Vector3(0.23, 0.20, 0.26), GOLD, 0.025)

	_b(k, Vector3(s * 0.69, 0, 0),
		Vector3(0.025, 1.31, 0.128), LUXGLAS)
	k.pop()


static func _fahrwerksklappe(k: MeshKit, p: Vector3, s: float) -> void:
	k.push(p)
	_b(k, Vector3(0, -0.025, 0),
		Vector3(0.78, 0.062, 1.57), FUGE, 0.018)
	for q: float in [-1.0, 1.0]:
		_b(k, Vector3(q * 0.187, -0.061, 0),
			Vector3(0.364, 0.039, 1.51), PERL, 0.015)
	for z: float in [-0.49, 0.49]:
		_rad(k, Vector3(s * 0.36, -0.042, z), Z,
			0.047, 0.27, CHROM, 10)
	k.pop()


static func _science(k: MeshKit) -> void:
	k.push(Vector3(1.39, 4.38, 0.2))
	_b(k, Vector3(0, 0.106, 0), Vector3(2.91, 0.25, 0.53), PERL, 0.062)
	_b(k, Vector3(0, 0.172, -0.25), Vector3(2.63, 0.183, 0.056), FUGE)

	_rad(k, Vector3(-0.93, 0.24, -0.283), Z, 0.221, 0.19, CHROM, 18)
	_rad(k, Vector3(-0.93, 0.24, -0.385), Z, 0.174, 0.026, LUXDUNKEL, 18)
	_ring(k, Vector3(-0.93, 0.24, -0.397), Z, 0.171, 0.015, GOLD, 18)

	_b(k, Vector3(0, 0.227, -0.287), Vector3(0.83, 0.31, 0.17), SILBER, 0.036)
	_b(k, Vector3(0, 0.227, -0.379), Vector3(0.65, 0.037, 0.024), LEUCHT)

	for i: int in 5:
		_rad(k, Vector3(0.66 + i * 0.135, 0.25, -0.32),
			Z, 0.052, 0.18, GOLD if i == 2 else CHROM, 10)

	for x: float in [-1.31, 1.31]:
		_rad(k, Vector3(x, 0.37, 0), Y, 0.023, 0.47, CHROM, 8)
		_rad(k, Vector3(x, 0.598, 0), Y, 0.036, 0.059, LEUCHT, 8)
	k.pop()


static func _cockpitglas(k: MeshKit) -> void:
	# Gewölbte, schmale Scheibensegmente vor dem Cockpit.
	for i: int in 12:
		var a := -1.0 + float(i) / 6.0
		var b := -1.0 + float(i + 1) / 6.0
		var p := Vector3(a * 2.76, 2.52 - a * a * 0.18,
			-10.75 + a * a * 0.76)
		var q := Vector3(b * 2.76, 2.52 - b * b * 0.18,
			-10.75 + b * b * 0.76)
		var r := Vector3(b * 2.92, 3.93 - b * b * 0.41,
			-8.51 + b * b * 0.42)
		var t := Vector3(a * 2.92, 3.93 - a * a * 0.41,
			-8.51 + a * a * 0.42)
		_blech(k, p, q, r, t, 0.004, LUXDUNKEL)
		_stab(k, p, q, 0.036, CHROM, 6)
		_stab(k, t, r, 0.042, PERL, 6)
		if i % 2 == 0:
			_stab(k, p, t, 0.025, SILBER, 6)
		if i == 11:
			_stab(k, q, r, 0.035, CHROM, 6)


# ---------------------------------------------------------------------------
# ALTEISENMANN – offene Sortierfläche
# ---------------------------------------------------------------------------

static func _alteisen(k: MeshKit) -> void:
	var stationen: Array = [
		[0.0, 3.0, 2.0, 1.0, 0.0],
		[2.4, 3.8, 2.5, 1.2, 0.0],
		[28.0, 3.8, 2.5, 1.2, 0.0],
		[31.5, 3.0, 2.1, 1.0, -0.2],
		[34.0, 1.8, 1.3, 0.7, -0.3],
	]
	var felder: Array = [
		0.0, 2.4, 6.0, 7.4, 9.6, 13.2, 16.8, 20.4,
		24.0, 26.0, 27.6, 28.0, 31.5, 34.0,
	]
	_rumpf(k, stationen, felder, 17.0, 2.5, 1)

	# Schrottdeck zwischen den beiden verbliebenen Aufbauten.
	for i: int in 10:
		var z := 8.67 - float(i) * 1.86
		for j: int in 3:
			_b(k, Vector3(-2.22 + j * 2.22, 0.697, z),
				Vector3(2.225, 0.012, 1.866),
				WERFT[(i * 3 + j) % WERFT.size()])
		_b(k, Vector3(0, 0.63, z - 0.91),
			Vector3(6.88, 0.14, 0.10), EISEN)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 3.34, 0.89, 0.30),
			Vector3(0.18, 0.45, 18.62), GRUND)
		_stab(k, Vector3(s * 3.35, 2.16, 9.60),
			Vector3(s * 3.35, 2.16, -9.0), 0.068, BRAUN)

		for j: int in 7:
			var z := 9.48 - float(j) * 3.06
			_b(k, Vector3(s * 3.35, 1.43, z),
				Vector3(0.14, 1.55, 0.14), LACK)
			_stab(k, Vector3(s * 3.35, 0.81, z),
				Vector3(s * 3.35, 2.15, z - 0.77), 0.048, EISEN)

		for j: int in 3:
			var z: float = [6.9, 1.35, -4.45][j]
			_fangnetz(k, s, z, j)

		_duese(k, Vector3(s * 1.58, 2.03, 16.95), 0.79, 0.55, false)
		_steuerduese(k, Vector3(s * 3.8, 3.11, 13.6), s)

		for z: float in [-7.0, 9.0]:
			_landekralle(k, Vector3(s * 2.82, 0.29, z), s)

	_maschinenhaut(k, 3.8, 2.27, 12.32)

	for z: float in [6.5, 2.0]:
		_mulde(k, z)
		_magnet(k, z)

	_presse(k, -4.5)
	_sortierplatz(k)
	_horn(k, Vector3(1.55, 4.49, -12.15))
	_radar(k, Vector3(-1.70, 4.94, 10.56), false, 0.49)
	_lampe(k, Vector3(1.62, 4.98, 12.0), AMBER)
	_strahler(k, Vector3(-0.9, 3.70, -15.85))

	k.push(Vector3(3.806, 2.98, -10.08), Vector3(0, -90, 0))
	_preistafel(k, 1.56, 0.88)
	k.pop()

	k.push(Vector3(-3.806, 2.66, -10.32), Vector3(0, 90, 0))
	_b(k, Vector3(0, 0, -0.02), Vector3(1.68, 0.88, 0.067), GRUND)
	_schrift(k, "ALTEISEN", Vector3(0, 0.17, -0.058), 0.223, CREME)
	for i: int in 3:
		var x := -0.44 + i * 0.44
		_rad(k, Vector3(x, -0.17, -0.065), Z, 0.146, 0.041, MESSING, 14)
		_ring(k, Vector3(x, -0.17, -0.088), Z, 0.118, 0.009, KUPFER, 12, 5)
		_schrift(k, str(21 + i), Vector3(x, -0.17, -0.089), 0.09, DUNKEL)
	k.pop()


static func _mulde(k: MeshKit, z: float) -> void:
	k.push(Vector3(0, 0.69, z))

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 0.76, 0.103, 0),
			Vector3(0.15, 0.22, 3.03), BRAUN)
		_b(k, Vector3(s * 1.02, 0.72, 0),
			Vector3(0.014, 1.09, 3.03), LACK)
		_b(k, Vector3(0, 0.72, s * 1.5),
			Vector3(2.053, 1.09, 0.014), BRAUN)
		_b(k, Vector3(s * 1.02, 1.25, 0),
			Vector3(0.084, 0.084, 3.11), GRUND)
		_b(k, Vector3(0, 1.25, s * 1.5),
			Vector3(2.07, 0.082, 0.082), STAHL)
		for zz: float in [-1.39, -0.46, 0.46, 1.39]:
			_b(k, Vector3(s * 1.04, 0.705, zz),
				Vector3(0.072, 1.08, 0.063), ROST)

	_b(k, Vector3(0, 0.203, 0), Vector3(2.05, 0.012, 3.04), EISEN)
	for zz: float in [-0.53, 0.53]:
		_b(k, Vector3(0, 0.43, zz), Vector3(2.04, 0.46, 0.014), GRUND)
		_stab(k, Vector3(-1.03, 0.65, zz),
			Vector3(1.03, 0.65, zz), 0.035, STAHL)

	for i: int in 7:
		_b(k, Vector3(-0.23 + sin(i) * 0.051, 0.238 + i * 0.063, -1.0),
			Vector3(1.22 - i * 0.065, 0.064, 0.67),
			WERFT[(i * 3) % WERFT.size()], 0,
			Vector3(0, -8 + i * 2.3, 0))

	for i: int in 4:
		_rohr(k, Vector3(0, 0.312, -0.36 + i * 0.235),
			X, 0.112, 1.66 - i * 0.096, 0.016,
			EISEN if i % 2 else ROST, 10)
	for i: int in 3:
		_rohr(k, Vector3(0.12, 0.501, -0.25 + i * 0.23),
			X, 0.109, 1.37, 0.014, STAHL, 10)

	_zahnrad(k, Vector3(-0.34, 0.275, 1.0), Y, 0.426)
	_zahnrad(k, Vector3(0.30, 0.342, 1.07), Y, 0.31)
	for i: int in 4:
		_ring(k, Vector3(0.36, 0.43 + i * 0.052, 0.97),
			Y, 0.24 - i * 0.009, 0.03, GUMMI, 12, 5)

	_warnung(k, Vector3(0, 1.16, -1.516), 1.73, 0.12, 10)
	_schrift(k, "FE", Vector3(0, 0.78, -1.515), 0.25, CREME)
	k.pop()


static func _zahnrad(k: MeshKit, p: Vector3, achse: Vector3, r: float) -> void:
	k.push_dir(p, achse.normalized())
	_rohr(k, Vector3.ZERO, Y, r * 0.85, r * 0.22,
		r * 0.19, EISEN, 14)
	_rohr(k, Vector3.ZERO, Y, r * 0.29, r * 0.30,
		r * 0.17, STAHL, 10)
	for i: int in 5:
		var a := TAU * float(i) / 5.0
		var d := Vector3(cos(a), 0, sin(a))
		_stab(k, d * r * 0.21, d * r * 0.76, r * 0.075, ROST, 5)
	for i: int in 12:
		var a := TAU * float(i) / 12.0
		_b(k, Vector3(cos(a) * r * 0.888, 0, sin(a) * r * 0.888),
			Vector3(r * 0.21, r * 0.19, r * 0.16), STAHL, 0,
			Vector3(0, -rad_to_deg(a), 0))
	k.pop()


static func _magnet(k: MeshKit, z: float) -> void:
	k.push(Vector3(0, 0.69, z))
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.61, 0.09, 0),
			Vector3(0.52, 0.20, 0.85), BRAUN, 0.024)
		_rohr(k, Vector3(s * 1.61, 1.65, 0), Y,
			0.135, 3.21, 0.014, LACK, 14)
		_stab(k, Vector3(s * 1.61, 3.18, 0),
			Vector3(s * 1.33, 3.49, 0), 0.132, LACK, 10)
		_stab(k, Vector3(s * 1.61, 2.69, 0),
			Vector3(s * 0.89, 3.49, 0), 0.060, BRAUN)

		for y: float in [0.37, 1.65, 2.91]:
			_rohr(k, Vector3(s * 1.61, y, 0),
				Y, 0.158, 0.086, 0.034, STAHL, 12)
		for i: int in 2:
			var dz := -0.06 + i * 0.12
			_stab(k, Vector3(s * 1.47, 0.17, dz),
				Vector3(s * 1.47, 3.13, dz), 0.024, GUMMI, 6)
			_stab(k, Vector3(s * 1.47, 3.13, dz),
				Vector3(s * 0.34, 3.37, dz), 0.024, GUMMI, 6)

	_rohr(k, Vector3(0, 3.49, 0), X, 0.14, 2.79, 0.015, LACK, 14)
	_b(k, Vector3(0, 3.27, 0),
		Vector3(0.62, 0.47, 0.44), EISEN, 0.032)

	_rad(k, Vector3(0, 2.85, 0), Y, 0.32, 0.62, DUNKEL, 16)
	for i: int in 7:
		_ring(k, Vector3(0, 2.582 + i * 0.078, 0),
			Y, 0.36, 0.043, KUPFER, 14, 5)

	_b(k, Vector3(0, 2.48, 0), Vector3(1.25, 0.18, 0.69), EISEN, 0.025)
	_warnung(k, Vector3(0, 2.48, -0.351), 1.12, 0.125, 9)

	for i: int in 4:
		var x := -0.45 + i * 0.30
		_b(k, Vector3(x, 2.17, 0),
			Vector3(0.26, 0.49 + i % 2 * 0.14, 0.026),
			ROST if i % 2 else STAHL)
		_b(k, Vector3(x, 2.38, 0),
			Vector3(0.23, 0.14, 0.13), DUNKEL)

	_lampe(k, Vector3(1.24, 3.53, 0), AMBER)
	k.pop()


static func _fangpunkt(u: float, v: float) -> Vector3:
	var x := u * (1.32 - 0.14 * v)
	var y := 2.53 - 1.75 * v + 0.31 * u * u * v
	y -= 0.19 * (1.0 - u * u) * (1.0 - v)
	var z := -0.09 - (0.43 + 0.17 * (1.0 - u * u)) * sin(v * PI)
	z -= 0.035 * sin(u * 7 + v * 3) * sin(v * PI)
	return Vector3(x, y, z)


static func _fangnetz(k: MeshKit, s: float, z: float, variante: int) -> void:
	# Die Taschen liegen in den offenen Bordfeldern zwischen den Spanten.
	k.push(Vector3(s * 3.30, 0, z), Vector3(0, -90 * s, 0))

	_stab(k, Vector3(-1.40, 2.53, 0),
		Vector3(1.40, 2.53, 0), 0.055, BRAUN)
	for q: float in [-1.0, 1.0]:
		_stab(k, Vector3(q * 1.32, 0.71, 0),
			Vector3(q * 1.32, 2.54, 0), 0.047, EISEN)
		_ring(k, Vector3(q * 1.32, 2.49, -0.055),
			Z, 0.087, 0.018, STAHL, 10, 5)
		_stab(k, Vector3(q * 1.32, 2.51, 0),
			_fangpunkt(q, 0), 0.025, SEILALT, 6)
		_stab(k, Vector3(q * 1.32, 0.78, 0),
			_fangpunkt(q, 1), 0.025, SEILALT, 6)

	# Lose Ladung aus Rohren, Behältern, Kisten und Zahnrädern.
	for i: int in 3:
		var x := -0.70 + i * 0.70
		_b(k, Vector3(x, 1.26 + 0.045 * (i % 2), -0.19),
			Vector3(0.65, 0.71, 0.48), WERFT[(variante * 3 + i) % WERFT.size()],
			0.025, Vector3(0, 0, -4 + i * 4))
		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(x + q * 0.21, 1.27, -0.43),
				Vector3(0.039, 0.71, 0.031), DUNKEL)

	for i: int in 3:
		_rohr(k, Vector3(0.04 * i, 1.69 + i * 0.16, -0.21),
			X, 0.094, 2.08 - i * 0.23, 0.014,
			STAHL if i % 2 else ROST, 10)

	_zahnrad(k, Vector3(-0.54, 1.47, -0.456), Z, 0.273)
	_zahnrad(k, Vector3(0.48, 1.53, -0.46), Z, 0.214)
	_rad(k, Vector3(0.75, 2.058, -0.17), X, 0.164, 0.43, MESSING, 10)
	_rad(k, Vector3(-0.61, 2.074, -0.12), X, 0.172, 0.51, EISEN, 10)

	# Einzelne Netzmaschen mit gemeinsamem Durchhang.
	for i: int in 10:
		var u := -1.0 + float(i) * 2.0 / 9.0
		var linie := PackedVector3Array()
		for j: int in 8:
			linie.push_back(_fangpunkt(u, float(j) / 7.0))
		_mat(k, SEILALT if i in [0, 9] else SEIL)
		k.tube(linie, 0.017 if i in [0, 9] else 0.011, 5, true)

	for j: int in 8:
		var linie := PackedVector3Array()
		for i: int in 10:
			linie.push_back(_fangpunkt(-1.0 + float(i) * 2.0 / 9.0,
				float(j) / 7.0))
		_mat(k, SEILALT if j in [0, 7] else SEIL)
		k.tube(linie, 0.015, 5, true)

	for q: float in [-1.0, 1.0]:
		for j: int in 6:
			var a := _fangpunkt(q, float(j) / 6.0)
			_stab(k, a, Vector3(q * 1.32, a.y, 0), 0.012, SEIL, 5)
	k.pop()


static func _presse(k: MeshKit, z: float) -> void:
	k.push(Vector3(0, 0.69, z))

	_b(k, Vector3(0, 0.104, 0), Vector3(3.5, 0.23, 3.83), EISEN, 0.035)
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 1.27, 1.46, q * 1.47),
				Vector3(0.21, 2.74, 0.22), LACK, 0.023)
			_b(k, Vector3(s * 1.27, 0.36, q * 1.47),
				Vector3(0.31, 0.29, 0.32), GRUND)
		_b(k, Vector3(s * 1.27, 2.78, 0),
			Vector3(0.28, 0.27, 3.31), BRAUN, 0.028)
		_b(k, Vector3(s * 1.27, 0.78, 0),
			Vector3(0.015, 1.14, 3.06), BRAUN)
		_b(k, Vector3(0, 2.78, s * 1.47),
			Vector3(2.79, 0.28, 0.25), GRUND)

	for x: float in [-0.68, 0.68]:
		_b(k, Vector3(x, 2.76, 0),
			Vector3(0.38, 0.23, 3.05), LACK)
		_rad(k, Vector3(x, 2.38, 0), Y, 0.23, 1.11, OCKER, 14)
		_rad(k, Vector3(x, 1.78, 0), Y, 0.12, 0.54, STAHL, 12)
		_rad(k, Vector3(x, 2.91, 0), Y, 0.256, 0.11, EISEN, 14)
		_stab(k, Vector3(x, 2.59, 0.18),
			Vector3(x + 0.25, 2.77, 1.40), 0.039, GUMMI, 6)

	_b(k, Vector3(0, 1.47, 0), Vector3(2.35, 0.19, 2.73), EISEN, 0.025)
	_b(k, Vector3(0, 1.36, 0), Vector3(2.38, 0.046, 2.74), STAHL)
	_warnung(k, Vector3(0, 1.47, -1.377), 2.16, 0.14, 15)

	# Fertiger, gebänderter Schrottballen.
	for i: int in 8:
		for j: int in 3:
			_b(k, Vector3(-0.63 + j * 0.63, 0.27 + i * 0.105,
				0.22 + 0.024 * sin(i * 3 + j)),
				Vector3(0.642, 0.108, 1.78 - j * 0.06),
				WERFT[(i * 3 + j) % WERFT.size()], 0,
				Vector3(i % 3 - 1, j - 1, 0))

	for x: float in [-0.61, 0.61]:
		_b(k, Vector3(x, 1.06, 0.22), Vector3(0.08, 0.028, 1.91), DUNKEL)
		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(x, 0.65, 0.22 + q * 0.92),
				Vector3(0.08, 0.86, 0.032), DUNKEL)

	_b(k, Vector3(1.34, 1.23, -1.58),
		Vector3(0.53, 0.81, 0.25), BRAUN, 0.025)
	_b(k, Vector3(1.34, 1.38, -1.72),
		Vector3(0.43, 0.30, 0.046), BILD)
	_schrift(k, "350", Vector3(1.34, 1.38, -1.747), 0.112, GRUEN)
	for i: int in 3:
		_rad(k, Vector3(1.18 + i * 0.16, 1.045, -1.72),
			Z, 0.052, 0.069, [GRUEN, GELB, ROT][i], 8)
	k.pop()


static func _sortierplatz(k: MeshKit) -> void:
	# Scannertor am Übergang zum Kontor.
	k.push(Vector3(-2.25, 0.69, -7.78))
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 0.52, 0.87, 0),
			Vector3(0.13, 1.78, 0.24), LACK)
		_b(k, Vector3(s * 0.45, 0.91, -0.04),
			Vector3(0.029, 1.32, 0.115), CYAN)
	_b(k, Vector3(0, 1.72, 0), Vector3(1.2, 0.16, 0.28), BRAUN)
	_b(k, Vector3(0, 0.22, 0), Vector3(1.13, 0.25, 0.86), EISEN)
	for i: int in 7:
		_rad(k, Vector3(0, 0.357, -0.35 + i * 0.115),
			X, 0.055, 0.91, GUMMI, 8)
	k.pop()

	# Messgabel und Gegengewicht auf der anderen Seite.
	k.push(Vector3(2.20, 0.69, -7.75))
	_b(k, Vector3(0, 0.08, 0), Vector3(1.58, 0.17, 1.55), BRAUN)
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 0.62, 0.46, 0),
			Vector3(0.14, 0.84, 0.22), LACK)
		_b(k, Vector3(s * 0.36, 0.55, 0),
			Vector3(0.13, 0.13, 1.39), STAHL)
	_rad(k, Vector3(0, 0.53, 0), X, 0.073, 1.48, EISEN)
	_b(k, Vector3(0, 0.78, 0.48), Vector3(0.93, 0.35, 0.33), DUNKEL)
	_b(k, Vector3(0, 0.86, -0.11), Vector3(1.31, 0.14, 0.14), GRUND)
	k.pop()


static func _horn(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.08, 0), Vector3(0.52, 0.19, 0.51), BRAUN)
	_rad(k, Vector3(0, 0.34, 0), Y, 0.078, 0.64, STAHL)
	k.push(Vector3(0, 0.58, -0.11), Vector3(90, 0, 0))
	_mat(k, LACK)
	k.lathe(PackedVector2Array([
		Vector2(0.28, -0.36), Vector2(0.30, -0.36),
		Vector2(0.255, -0.27), Vector2(0.12, -0.06),
		Vector2(0.073, 0.15), Vector2(0.058, 0.15),
		Vector2(0.105, -0.07), Vector2(0.24, -0.28),
		Vector2(0.28, -0.36),
	]), 18)
	k.pop()
	_rad(k, Vector3(0, 0.58, 0.12), Z, 0.113, 0.24, DUNKEL)
	_b(k, Vector3(0, 0.273, -0.076),
		Vector3(1.09, 0.31, 0.053), GRUND)
	_schrift(k, "KAUFT", Vector3(0, 0.273, -0.104), 0.143, CREME)
	k.pop()


static func _preistafel(k: MeshKit, w: float, h: float) -> void:
	_b(k, Vector3(0, 0, -0.022), Vector3(w, h, 0.069), BRAUN, 0.017)
	_b(k, Vector3(0, 0, -0.06),
		Vector3(w * 0.93, h * 0.87, 0.035), GRUND)
	_schrift(k, "HEUTE", Vector3(0, h * 0.255, -0.08),
		h * 0.22, CREME)
	for i: int in 6:
		var x := (float(i) - 2.5) * w * 0.141
		_b(k, Vector3(x, -h * 0.12, -0.083),
			Vector3(w * 0.124, h * 0.34, 0.043), SCHWARZ)
		_schrift(k, str([0, 1, 2, 0, 8, 5][i]),
			Vector3(x, -h * 0.12, -0.106), h * 0.21, CREME)
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			_bolzen(k, Vector3(s * w * 0.46, q * h * 0.42, -0.064),
				-Z, 0.018)


# ---------------------------------------------------------------------------
# KOLONIALWAREN – fliegender Laden
# ---------------------------------------------------------------------------

static func _kolonial(k: MeshKit) -> void:
	var stationen: Array = [
		[0.0, 2.6, 1.8, 0.9, 0.0],
		[2.0, 3.3, 2.2, 1.1, 0.0],
		[20.0, 3.3, 2.2, 1.1, 0.0],
		[22.8, 2.6, 1.8, 0.9, -0.2],
		[24.4, 1.8, 1.2, 0.6, -0.3],
	]
	var felder: Array = [
		0.0, 2.0, 5.0, 8.0, 10.0, 12.0, 14.0,
		17.0, 20.0, 22.8, 24.4,
	]

	_rumpf(k, stationen, felder, 12.2, 2.2, 2)
	_maschinenhaut(k, 3.3, 2.13, 8.63)

	for s: float in [-1.0, 1.0]:
		_duese(k, Vector3(s * 1.37, 1.96, 12.13), 0.687, 0.67, false)
		_steuerduese(k, Vector3(s * 3.30, 2.72, 9.8), s)

		for z: float in [-3.8, 6.2]:
			_landekralle(k, Vector3(s * 2.41, 0.235, z), s)

		# Schmale, nachträglich aufgeschweißte Stoßkante.
		_stab(k, Vector3(s * 3.304, 1.19, -7.8),
			Vector3(s * 3.304, 1.19, 10.2), 0.043, ROST)
		for i: int in 8:
			var z := -7.45 + float(i) * 2.35
			if s < 0 and z > 0.15 and z < 4.3:
				continue
			_b(k, Vector3(s * 3.311, 1.42, z),
				Vector3(0.055, 0.31, 0.17), BRAUN, 0.012)

	# Die Backbordöffnung liegt zwischen s 8 und 12.
	# Lokales -Z dieser Baugruppe zeigt nach Backbord.
	k.push(Vector3(-3.27, 0, 2.20), Vector3(0, 90, 0))
	_laden(k)
	k.pop()

	_ladenschild(k)
	_radar(k, Vector3(-1.48, 4.36, 5.2), false, 0.57)
	_lampe(k, Vector3(1.05, 4.38, -5.8), AMBER)
	_strahler(k, Vector3(0, 3.78, -10.21))

	# Seitlich aufgenietete, ausgebleichte Geschäftsanschrift.
	k.push(Vector3(3.305, 2.18, 1.5), Vector3(0, -90, 0))
	_b(k, Vector3(0, 0, -0.018),
		Vector3(5.52, 1.07, 0.047), BRAUN, 0.015)
	_b(k, Vector3(0, 0, -0.045),
		Vector3(5.36, 0.94, 0.022), STOFFHELL)
	_schrift(k, "KOLONIAL", Vector3(0, 0.07, -0.059), 0.52, GRUND)
	_schrift(k, "WAREN ALLER ART", Vector3(0, -0.306, -0.059),
		0.146, BRAUN)
	for x: float in [-2.57, -1.29, 0.0, 1.29, 2.57]:
		for y: float in [-0.423, 0.423]:
			_bolzen(k, Vector3(x, y, -0.059), -Z, 0.024)
	k.pop()


static func _laden(k: MeshKit) -> void:
	# Rahmen und dunkle äußere Rückwand der Verkaufsnische.
	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 1.97, 2.20, 0),
			Vector3(0.145, 2.26, 0.21), LACK, 0.015)
		_b(k, Vector3(s * 1.91, 2.17, 0.36),
			Vector3(0.013, 2.10, 0.85), GRUND)

	for y: float in [1.13, 3.27]:
		_b(k, Vector3(0, y, 0),
			Vector3(4.09, 0.14, 0.225), BRAUN)
	_b(k, Vector3(0, 2.17, 0.77),
		Vector3(3.86, 2.13, 0.012), DUNKEL)

	# Aufgeklappte ehemalige Rumpfwand.
	for i: int in 6:
		var x := -1.62 + i * 0.648
		_b(k, Vector3(x, 1.49, -0.381),
			Vector3(0.646, 0.013, 0.79), WERFT[(i * 3) % WERFT.size()])
		_b(k, Vector3(x, 1.541, -0.381),
			Vector3(0.646, 0.058, 0.79), HOLZ if i % 2 else HOLZHELL)
		_b(k, Vector3(x, 1.46, -0.381),
			Vector3(0.068, 0.083, 0.81), BRAUN)

	_b(k, Vector3(0, 1.488, -0.777),
		Vector3(3.97, 0.17, 0.075), LACK, 0.012)
	_b(k, Vector3(0, 1.575, -0.784),
		Vector3(3.99, 0.029, 0.057), MESSING)

	for i: int in 7:
		var x := -1.68 + i * 0.56
		_b(k, Vector3(x, 1.49, -0.818),
			Vector3(0.376, 0.116, 0.011), PAPIER)
		_schrift(k, str(2 + (i * 3) % 8) + " CR",
			Vector3(x, 1.49, -0.825), 0.068, DUNKEL)

	for x: float in [-1.71, -0.57, 0.57, 1.71]:
		_rad(k, Vector3(x, 1.51, 0.005),
			X, 0.066, 0.38, EISEN, 12)
		_rohr(k, Vector3(x, 1.51, 0.005),
			X, 0.081, 0.16, 0.024, STAHL, 12)
		_b(k, Vector3(x, 1.319, 0.022),
			Vector3(0.16, 0.36, 0.094), BRAUN)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 1.79, 1.12, 0),
			Vector3(s * 1.79, 1.46, -0.74), 0.038, EISEN)
		_rad(k, Vector3(s * 1.79, 1.29, -0.36), X,
			0.064, 0.11, STAHL, 10)

	_markise(k)
	_thekennetz(k)
	_obstkiste(k, Vector3(-0.97, 1.562, -0.39))
	_obstkiste(k, Vector3(-0.24, 1.562, -0.39))

	# Kleine mechanische Kasse am Ende der Theke.
	_b(k, Vector3(0.70, 1.71, -0.32),
		Vector3(0.59, 0.31, 0.44), BRAUN, 0.033)
	_b(k, Vector3(0.70, 1.913, -0.22),
		Vector3(0.50, 0.20, 0.19), LACK, 0.027)
	_b(k, Vector3(0.70, 1.925, -0.32),
		Vector3(0.42, 0.115, 0.016), SCHWARZ)
	_schrift(k, "0375", Vector3(0.70, 1.925, -0.331), 0.078, CREME)

	for i: int in 6:
		_rad(k, Vector3(0.49 + i * 0.083, 1.875, -0.46),
			Y, 0.027, 0.054, CREME if i < 5 else ROT, 8)

	_b(k, Vector3(1.44, 1.92, -0.36),
		Vector3(0.075, 0.75, 0.075), EISEN)
	k.push(Vector3(1.44, 2.21, -0.37))
	_preistafel(k, 0.86, 0.55)
	k.pop()

	# Flache Außenregale mit sichtbaren Dosen und Päckchen.
	for j: int in 3:
		var y := 1.67 + j * 0.47
		_b(k, Vector3(0, y, 0.54),
			Vector3(3.73, 0.047, 0.48), HOLZ)
		for i: int in 12:
			var x := -1.65 + float(i) * 0.30
			var c: Color = [OCKER, ROT, BLAU, CREME, LACK][(i + j) % 5]
			if (i + j) % 3 == 0:
				_b(k, Vector3(x, y + 0.165, 0.51),
					Vector3(0.25, 0.29, 0.29), c, 0.012)
				_b(k, Vector3(x, y + 0.17, 0.36),
					Vector3(0.17, 0.09, 0.012), PAPIER)
			else:
				_rad(k, Vector3(x, y + 0.16, 0.51),
					Y, 0.105, 0.28, c, 10)
				_rad(k, Vector3(x, y + 0.297, 0.51),
					Y, 0.11, 0.019, ALU, 10)
				_rad(k, Vector3(x, y + 0.159, 0.51),
					Y, 0.109, 0.079, CREME, 10)
		_stab(k, Vector3(-1.91, y + 0.13, 0.30),
			Vector3(1.91, y + 0.13, 0.30), 0.014, STAHL, 6)

	for x: float in [-1.75, 0.0, 1.75]:
		_b(k, Vector3(x, 3.12, 0.17),
			Vector3(0.54, 0.10, 0.23), EISEN, 0.014)
		_b(k, Vector3(x, 3.066, 0.17),
			Vector3(0.47, 0.022, 0.18), WEISS)


static func _markisenpunkt(t: float) -> Vector3:
	return Vector3(
		0,
		3.391 - 0.47 * t - 0.061 * sin(t * PI),
		0.075 - 0.876 * t
	)


static func _markise(k: MeshKit) -> void:
	_rad(k, Vector3(0, 3.39, 0.075), X,
		0.099, 4.53, BRAUN, 14)
	_rad(k, Vector3(0, 2.922, -0.80), X,
		0.041, 4.43, STAHL, 10)

	for s: float in [-1.0, 1.0]:
		_b(k, Vector3(s * 2.10, 3.277, 0.029),
			Vector3(0.15, 0.40, 0.20), GRUND, 0.014)
		_stab(k, Vector3(s * 2.10, 3.17, 0),
			Vector3(s * 2.10, 2.76, -0.35), 0.032, EISEN)
		_stab(k, Vector3(s * 2.10, 2.76, -0.35),
			Vector3(s * 2.10, 2.922, -0.80), 0.029, LACK)
		_rad(k, Vector3(s * 2.10, 2.76, -0.35),
			X, 0.055, 0.096, STAHL, 10)

	for i: int in 16:
		var x := -2.0625 + i * 0.275
		var c := STOFFROT if i % 2 == 0 else STOFFHELL
		if i == 10:
			c = Color("ad6658")

		for j: int in 5:
			var a := _markisenpunkt(float(j) / 5.0)
			var b := _markisenpunkt(float(j + 1) / 5.0)
			_blech(k, a + X * (x - 0.1376), a + X * (x + 0.1376),
				b + X * (x + 0.1376), b + X * (x - 0.1376),
				0.006, c)
			_stab(k, a + X * (x - 0.135),
				b + X * (x - 0.135), 0.005, STOFFFLECK, 5)

		var h := 0.221 + float(i % 4) * 0.013
		_b(k, Vector3(x, 2.93 - h * 0.5, -0.802),
			Vector3(0.274, h, 0.009), c,
			0, Vector3(3, 0, 0))
		_stab(k, Vector3(x - 0.134, 2.93 - h, -0.809),
			Vector3(x + 0.134, 2.93 - h, -0.809),
			0.009, STOFFFLECK, 5)

	# Stoffflicken und versetzte Saumnaht.
	_b(k, Vector3(-1.227, 2.805, -0.812),
		Vector3(0.209, 0.132, 0.012), STOFFFLECK, 0,
		Vector3(0, 0, -5))
	for i: int in 6:
		_b(k, Vector3(-1.309 + i * 0.032, 2.847, -0.82),
			Vector3(0.019, 0.006, 0.006), CREME)


static func _thekenpunkt(u: float, v: float) -> Vector3:
	return Vector3(
		u * 1.75,
		1.39 - 0.69 * (1.0 - u * u) * sin(v * PI),
		-0.045 - v * 0.67
	)


static func _thekennetz(k: MeshKit) -> void:
	for i: int in 17:
		var u := -1.0 + float(i) / 8.0
		var linie := PackedVector3Array()
		for j: int in 7:
			linie.push_back(_thekenpunkt(u, float(j) / 6.0))
		_mat(k, SEIL)
		k.tube(linie, 0.009, 5, true)

	for j: int in 7:
		var linie := PackedVector3Array()
		for i: int in 17:
			linie.push_back(_thekenpunkt(-1.0 + float(i) / 8.0,
				float(j) / 6.0))
		_mat(k, SEILALT)
		k.tube(linie, 0.012, 5, true)

	for s: float in [-1.0, 1.0]:
		_stab(k, Vector3(s * 1.75, 1.39, -0.045),
			Vector3(s * 1.75, 1.47, -0.045), 0.026, EISEN)
		_stab(k, Vector3(s * 1.75, 1.39, -0.715),
			Vector3(s * 1.75, 1.47, -0.715), 0.026, EISEN)


static func _obstkiste(k: MeshKit, p: Vector3) -> void:
	k.push(p)
	_b(k, Vector3(0, 0.014, 0), Vector3(0.62, 0.028, 0.43), HOLZ)
	for s: float in [-1.0, 1.0]:
		for q: float in [-1.0, 1.0]:
			_b(k, Vector3(s * 0.285, 0.13, q * 0.19),
				Vector3(0.045, 0.26, 0.044), BRAUN)
		for y: float in [0.063, 0.18]:
			_b(k, Vector3(0, y, s * 0.205),
				Vector3(0.61, 0.072, 0.021), HOLZHELL)
			_b(k, Vector3(s * 0.30, y, 0),
				Vector3(0.022, 0.071, 0.407), HOLZ)

	for j: int in 3:
		for i: int in 5:
			var x := -0.218 + float(i) * 0.109
			var z := -0.113 + float(j) * 0.113
			var c: Color = [Color("bb4636"), Color("d8b63e"),
				Color("8ea44e")][(i + j) % 3]
			_kugel(k, Vector3(x, 0.095, z),
				Vector3(0.057, 0.065, 0.054), c, 8, 4)

	for i: int in 4:
		_kugel(k, Vector3(-0.163 + i * 0.109, 0.195, -0.045),
			Vector3(0.058, 0.055, 0.055),
			Color("c94d3b") if i % 2 else Color("e4c04b"), 8, 4)
	k.pop()


static func _ladenschild(k: MeshKit) -> void:
	k.push(Vector3(-1.35, 4.40, 2.2), Vector3(0, 90, 0))

	for x: float in [-1.42, 1.42]:
		_b(k, Vector3(x, 0.136, 0),
			Vector3(0.125, 0.33, 0.17), BRAUN, 0.012)
		_b(k, Vector3(x, 0.017, 0),
			Vector3(0.40, 0.076, 0.46), GRUND, 0.012)
		_stab(k, Vector3(x, 0.037, 0.19),
			Vector3(x, 0.30, 0), 0.035, STAHL)

	_b(k, Vector3(0, 0.429, 0),
		Vector3(3.78, 0.66, 0.084), BRAUN, 0.026)
	_b(k, Vector3(0, 0.429, -0.054),
		Vector3(3.65, 0.55, 0.038), GRUND, 0.015)

	for y: float in [0.131, 0.728]:
		_b(k, Vector3(0, y, -0.035),
			Vector3(3.80, 0.065, 0.11), LACK, 0.012)

	var wort := "KOLONIAL"
	for i: int in wort.length():
		var x := -1.54 + float(i) * 0.44
		_b(k, Vector3(x, 0.43, -0.081),
			Vector3(0.411, 0.429, 0.028),
			BRAUN if i != 5 else ROST)
		_schrift(k, wort.substr(i, 1), Vector3(x, 0.43, -0.098),
			0.32, MESSING)
		_rad(k, Vector3(x, 0.72, -0.104),
			Z, 0.049, 0.064, EISEN, 10)
		_rad(k, Vector3(x, 0.72, -0.142),
			Z, 0.035, 0.031, SCHWARZ if i == 5 else WEISS, 10)

	# Rückseitige Werbeschrift für den Anflug von Steuerbord.
	_schrift(k, "KOLONIAL", Vector3(0, 0.429, 0.046),
		0.32, STOFFHELL, Vector3(0, 180, 0))
	k.pop()
