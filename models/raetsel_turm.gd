extends RefCounted

# Cargocrawler – Turm, Ausleger und Verbindungswege.
# Der Shell-Lesebefehl fuer MeshKit und masse.json wurde durch die
# Ausfuehrungsrichtlinie abgewiesen. Keine Umgehung, kein Prueflauf.
# Daher ASCII-Beschriftung und vorlaeufiges, zentral anpassbares
# Einbaumass fuer den Bordcomputer.

const COMPUTER := Vector3(0.80, 0.60, 0.60)

const STAHL := Color("637b87")
const DUNKEL := Color("354852")
const HELL := Color("a6b5b7")
const BLANK := Color("c6cbc4")
const HUELLE := Color("a8a99e")
const GUMMI := Color("202a2d")
const ROST := Color("90583b")
const ORANGE := Color("ed812d")
const GELB := Color("e4b438")
const ROT := Color("bd483a")
const GRUEN := Color("488779")
const EMAIL := Color("e8e4cc")
const SCHRIFT := Color("26383e")
const LICHT := Color("ffe7ac")
const HECK := Color("386b82")
const BUG := Color("387d73")
const TURM := Color("ac632e")


static func ids() -> PackedStringArray:
	return [
		"rr_ausleger_feld",
		"rr_ausleger_fuss",
		"rr_ausleger_kopf",
		"rr_halter_ganz",
		"rr_halter_riss",
		"rr_leitungsschelle",
		"rr_handlauf",
		"rr_haltebuegel",
		"rr_leine",
		"rr_brueckenbogen",
		"rr_brueckenpult_rand",
		"rr_akkuwarnung",
		"rr_sparschild",
		"rr_wandflicken",
		"rr_spantrahmen",
		"rr_kriechrost",
		"rr_kabelrinne",
		"rr_raum_1",
		"rr_raum_2",
		"rr_raum_3",
		"rr_raum_4",
		"rr_raum_5",
		"rr_raum_6",
		"rr_raum_7",
		"rr_raum_8",
		"rr_wegpfeil",
		"rr_notizzettel",
		"rr_schraubenglas",
	]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	var mass := Vector3.ZERO
	match id:
		"rr_ausleger_feld":
			_ausleger_feld(k)
			mass = Vector3(2.2, 2.1, 3.0)
		"rr_ausleger_fuss":
			_ausleger_fuss(k)
			mass = Vector3(2.4, 2.3, 0.9)
		"rr_ausleger_kopf":
			_ausleger_kopf(k)
			mass = Vector3(2.4, 2.1, 1.6)
		"rr_halter_ganz":
			_halter(k, false)
			mass = Vector3(0.5, 0.5, 0.7)
		"rr_halter_riss":
			_halter(k, true)
			mass = Vector3(0.5, 0.5, 0.5)
		"rr_leitungsschelle":
			_leitungsschelle(k)
			mass = Vector3(0.3, 0.3, 0.12)
		"rr_handlauf":
			_handlauf(k)
			mass = Vector3(2.0, 0.16, 0.12)
		"rr_haltebuegel":
			_haltebuegel(k)
			mass = Vector3(0.4, 0.14, 0.14)
		"rr_leine":
			_leine(k)
			mass = Vector3(0.12, 0.12, 3.0)
		"rr_brueckenbogen":
			_brueckenbogen(k)
			mass = Vector3(5.0, 0.7, 0.5)
		"rr_brueckenpult_rand":
			_brueckenpult(k)
			mass = Vector3(2.4, 1.0, 0.8)
		"rr_akkuwarnung":
			_akkuwarnung(k)
			mass = Vector3(0.6, 0.45, 0.03)
		"rr_sparschild":
			_sparschild(k)
			mass = Vector3(0.6, 0.45, 0.03)
		"rr_wandflicken":
			_wandflicken(k)
			mass = Vector3(1.2, 1.0, 0.06)
		"rr_spantrahmen":
			_spantrahmen(k)
			mass = Vector3(2.0, 2.2, 0.25)
		"rr_kriechrost":
			_kriechrost(k)
			mass = Vector3(1.0, 0.06, 2.0)
		"rr_kabelrinne":
			_kabelrinne(k)
			mass = Vector3(0.35, 0.14, 2.0)
		"rr_raum_1", "rr_raum_2", "rr_raum_3", "rr_raum_4", \
		"rr_raum_5", "rr_raum_6", "rr_raum_7", "rr_raum_8":
			_raum(k, id.right(1).to_int())
			mass = Vector3(0.9, 0.32, 0.03)
		"rr_wegpfeil":
			_wegpfeil(k)
			mass = Vector3(0.7, 0.28, 0.03)
		"rr_notizzettel":
			_notizzettel(k)
			mass = Vector3(0.22, 0.28, 0.01)
		"rr_schraubenglas":
			_schraubenglas(k)
			mass = Vector3(0.12, 0.18, 0.12)
		_:
			return k

	# Auch unregelmaessige Bruchkanten und vorstehende Beschlaege
	# gehoeren zum angegebenen Aussenmass.
	var ist := k.aabb().size
	if ist.x > 0.0 and ist.y > 0.0 and ist.z > 0.0:
		var fertig := MeshKit.new()
		fertig.add_kit(k, Transform3D(Basis.from_scale(mass / ist), Vector3.ZERO))
		return fertig.recenter()
	return k.recenter()


# ------------------------------------------------------------------
# Gemeinsame Beschlaege
# ------------------------------------------------------------------

static func _kasten(k: MeshKit, p: Vector3, d: Vector3, farbe: Color,
		fase: float = 0.004) -> void:
	k.mat(farbe, 0.48, 0.55)
	k.box(d, fase, p)


static func _stab(k: MeshKit, a: Vector3, b: Vector3, breite: float,
		tiefe: float, farbe: Color, fase: float = 0.003) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.mat(farbe, 0.58, 0.49)
	k.box(Vector3(breite, a.distance_to(b), tiefe), fase)
	k.pop()


static func _rund(k: MeshKit, a: Vector3, b: Vector3, r: float,
		farbe: Color, seiten: int = 12, fase: float = 0.001) -> void:
	k.push_dir((a + b) * 0.5, b - a)
	k.mat(farbe, 0.56, 0.48)
	k.cyl(r, a.distance_to(b), seiten, fase)
	k.pop()


static func _niet(k: MeshKit, p: Vector3, n: Vector3,
		r: float = 0.012) -> void:
	k.push_dir(p, n)
	k.mat(BLANK, 0.76, 0.39)
	k.cyl(r, r * 0.66, 6, 0.0)
	k.pop()


static func _text(k: MeshKit, wort: String, p: Vector3, h: float,
		farbe: Color, winkel: float = 0.0) -> void:
	k.push(p, Vector3(0.0, 180.0, winkel))
	k.mat(farbe, 0.04, 0.72)
	k.label(wort, h)
	k.pop()


static func _rahmen(k: MeshKit, p: Vector3, aussen: Vector2,
		innen: Vector2, ra: float, ri: float, tief: float,
		farbe: Color) -> void:
	k.push(p)
	k.mat(farbe, 0.51, 0.52)
	k.frame(
		MeshKit.round_rect(aussen.x, aussen.y, ra, 5),
		MeshKit.round_rect(innen.x, innen.y, ri, 5),
		tief
	)
	k.pop()


# ------------------------------------------------------------------
# Ausleger
# ------------------------------------------------------------------

static func _gurt(k: MeshKit, x: float, y: float, laenge: float) -> void:
	# Doppel-T-Profil. Beide Stirnseiten liegen exakt in der Feldebene.
	_kasten(k, Vector3(x, y, 0), Vector3(0.044, 0.126, laenge), DUNKEL, 0.002)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(x, y + s * 0.062, 0),
			Vector3(0.14, 0.026, laenge), STAHL, 0.002)


static func _ausleger_feld(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		var x := 1.03 * s
		for t: float in [-1.0, 1.0]:
			_gurt(k, x, t * 0.975, 3.0)

		for z: float in [-1.428, 0.0, 1.428]:
			_kasten(k, Vector3(x, 0, z),
				Vector3(0.098, 1.86, 0.098), STAHL, 0.006)
			for t: float in [-1.0, 1.0]:
				_kasten(k, Vector3(x + s * 0.048, t * 0.874, z),
					Vector3(0.033, 0.205, 0.14), HELL, 0.004)
				for dy: float in [-0.051, 0.051]:
					_niet(k, Vector3(x + s * 0.066,
						t * 0.874 + dy, z), Vector3.RIGHT * s, 0.016)

		for i: int in range(2):
			var z0 := -1.41 + 1.41 * i
			var y0 := -0.90 if i == 0 else 0.90
			_stab(k, Vector3(x, y0, z0),
				Vector3(x, -y0, z0 + 1.41), 0.076, 0.076, STAHL)
			_stab(k, Vector3(x - s * 0.048, -y0, z0),
				Vector3(x - s * 0.048, y0, z0 + 1.41),
				0.045, 0.045, DUNKEL)

		for z: float in [-1.14, 1.14]:
			_kasten(k, Vector3(x, -0.973, z),
				Vector3(0.14, 0.084, 0.18), ORANGE, 0.004)

	for z: float in [-1.43, 0.0, 1.43]:
		for t: float in [-1.0, 1.0]:
			_kasten(k, Vector3(0, t * 0.976, z),
				Vector3(1.98, 0.09, 0.11), STAHL, 0.005)

	# Flache Windverbaende ausserhalb des freien Innenraums.
	for t: float in [-1.0, 1.0]:
		_stab(k, Vector3(-0.96, t * 0.975, -1.39),
			Vector3(0.96, t * 0.975, 1.39), 0.052, 0.052, DUNKEL)
		_stab(k, Vector3(0.96, t * 0.935, -1.39),
			Vector3(-0.96, t * 0.935, 1.39), 0.044, 0.044, STAHL)


static func _halter(k: MeshKit, defekt: bool) -> void:
	# Bezugsebene der Wand bei Z = 0. Alle Arme zeigen nach -Z.
	_kasten(k, Vector3(0, 0, -0.035),
		Vector3(0.5, 0.5, 0.07), ORANGE, 0.018)
	_kasten(k, Vector3(0, 0, -0.078),
		Vector3(0.35, 0.34, 0.046), DUNKEL, 0.009)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.mat(BLANK, 0.73, 0.42)
			k.bolt(Vector3(s * 0.194, t * 0.194, -0.071),
				Vector3.FORWARD, 0.023)

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.116, 0, 0), Vector3(0, 90, 0))
		k.mat(ORANGE, 0.46, 0.57)
		if defekt:
			var versatz := 0.033 * s
			k.extrude(PackedVector2Array([
				Vector2(0.065, -0.16),
				Vector2(0.344, -0.105),
				Vector2(0.414 + versatz, -0.079),
				Vector2(0.355, -0.038),
				Vector2(0.466 + versatz, 0.012),
				Vector2(0.378, 0.028),
				Vector2(0.432, 0.075),
				Vector2(0.296, 0.119),
				Vector2(0.065, 0.16),
			]), 0.056, 0.002)
		else:
			k.extrude(PackedVector2Array([
				Vector2(0.065, -0.16),
				Vector2(0.57, -0.117),
				Vector2(0.665, -0.075),
				Vector2(0.7, 0.0),
				Vector2(0.665, 0.075),
				Vector2(0.57, 0.117),
				Vector2(0.065, 0.16),
			]), 0.056, 0.005)
		k.pop()

		_stab(k, Vector3(s * 0.146, -0.145, -0.075),
			Vector3(s * 0.146, -0.076, -0.29),
			0.028, 0.042, ORANGE)

	if defekt:
		for s: float in [-1.0, 1.0]:
			k.mat(BLANK, 0.8, 0.34)
			k.tube(PackedVector3Array([
				Vector3(s * 0.145, -0.079, -0.414 - 0.033 * s),
				Vector3(s * 0.145, -0.038, -0.355),
				Vector3(s * 0.145, 0.012, -0.466 - 0.033 * s),
				Vector3(s * 0.145, 0.028, -0.378),
				Vector3(s * 0.145, 0.075, -0.432),
			]), 0.006, 6)
		_stab(k, Vector3(-0.11, 0.04, -0.20),
			Vector3(0.07, 0.09, -0.33), 0.038, 0.024, ROST)
	else:
		_rund(k, Vector3(-0.185, 0, -0.571),
			Vector3(0.185, 0, -0.571), 0.054, BLANK, 16)
		for s: float in [-1.0, 1.0]:
			_rund(k, Vector3(s * 0.148, 0, -0.571),
				Vector3(s * 0.181, 0, -0.571), 0.079, DUNKEL, 16)
			_niet(k, Vector3(s * 0.187, 0, -0.571),
				Vector3.RIGHT * s, 0.042)


static func _ausleger_fuss(k: MeshKit) -> void:
	_rahmen(k, Vector3(0, 0, 0.364), Vector2(2.4, 2.3),
		Vector2(1.43, 1.36), 0.105, 0.105, 0.172, DUNKEL)
	_rahmen(k, Vector3(0, 0, 0.264), Vector2(2.32, 2.22),
		Vector2(1.48, 1.41), 0.09, 0.09, 0.042, STAHL)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			k.push(Vector3(s * 0.95, t * 0.9, 0.25))
			_halter(k, t > 0.0)
			k.pop()

		for y: float in [-0.47, 0.0, 0.47]:
			_kasten(k, Vector3(s * 0.971, y, 0.232),
				Vector3(0.31, 0.092, 0.033), HELL, 0.004)
			_niet(k, Vector3(s * 0.971, y, 0.212),
				Vector3.FORWARD, 0.026)

		for x: float in [-0.42, 0.0, 0.42]:
			_niet(k, Vector3(x, s * 0.941, 0.24),
				Vector3.FORWARD, 0.023)

	# Die Farbmarkierungen an den unteren Aufnahmen gehoeren zur
	# verbleibenden tragenden Verbindung.
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.57, -0.93, 0.234),
			Vector3(0.18, 0.08, 0.023), GELB, 0.003)


static func _ausleger_kopf(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_gurt(k, s * 1.03, t * 0.975, 1.6)

		for z: float in [-0.726, 0.726]:
			_kasten(k, Vector3(s * 1.03, 0, z),
				Vector3(0.114, 1.9, 0.105), STAHL, 0.006)
			_kasten(k, Vector3(0, s * 0.97, z),
				Vector3(2.06, 0.11, 0.104), STAHL, 0.005)

		_stab(k, Vector3(s * 1.03, -0.9, 0.7),
			Vector3(s * 1.03, 0.9, -0.7), 0.083, 0.083, DUNKEL)

		_kasten(k, Vector3(s * 1.135, -0.26, 0),
			Vector3(0.13, 0.25, 0.45), STAHL, 0.012)
		_rund(k, Vector3(s * 1.105, -0.26, 0),
			Vector3(s * 1.2, -0.26, 0), 0.092, BLANK, 16)

	# Der Rechner bleibt ein separates, bergbares Objekt.
	var boden := -COMPUTER.y * 0.5 - 0.045
	var hw := COMPUTER.x * 0.5 + 0.012
	var ht := COMPUTER.z * 0.5 + 0.012

	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(0, boden - 0.065, s * ht),
			Vector3(2.06, 0.115, 0.104), DUNKEL, 0.006)
		_stab(k, Vector3(s * 0.98, -0.91, 0),
			Vector3(s * 0.49, boden - 0.077, 0),
			0.092, 0.092, STAHL)

	_kasten(k, Vector3(0, boden - 0.018, 0),
		Vector3(COMPUTER.x + 0.26, 0.052, COMPUTER.z + 0.22),
		STAHL, 0.014)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * hw * 0.64, boden + 0.021, 0),
			Vector3(0.087, 0.028, COMPUTER.z), GUMMI, 0.006)

		for t: float in [-1.0, 1.0]:
			var x := s * (hw + 0.044)
			var z := t * (ht - 0.064)
			_kasten(k, Vector3(x, boden + 0.101, z),
				Vector3(0.079, 0.208, 0.119), ORANGE, 0.009)
			_kasten(k, Vector3(s * (hw + 0.007), boden + 0.132, z),
				Vector3(0.014, 0.106, 0.096), GUMMI, 0.003)
			_rund(k, Vector3(x, boden + 0.092, z),
				Vector3(x + s * 0.091, boden + 0.092, z),
				0.027, BLANK, 12)
			_niet(k, Vector3(x + s * 0.093, boden + 0.092, z),
				Vector3.RIGHT * s, 0.039)

	# Steckleiste hinter der Wiege.
	_kasten(k, Vector3(0, boden + 0.077, ht + 0.048),
		Vector3(COMPUTER.x * 0.72, 0.14, 0.066), DUNKEL, 0.006)
	for i: int in range(8):
		var x := (float(i) - 3.5) * 0.047
		_kasten(k, Vector3(x, boden + 0.096, ht + 0.012),
			Vector3(0.019, 0.061, 0.012), GELB, 0.001)


# ------------------------------------------------------------------
# Rohrschelle, Griffe und Sicherungsleine
# ------------------------------------------------------------------

static func _leitungsschelle(k: MeshKit) -> void:
	# Bohrung 146 mm, darin 6 mm Spiel fuer das 140-mm-Rohr.
	k.mat(STAHL, 0.64, 0.46)
	k.frame(MeshKit.ngon(0.108, 24), MeshKit.ngon(0.079, 24), 0.098)
	k.mat(GUMMI, 0.08, 0.82)
	k.frame(MeshKit.ngon(0.080, 24), MeshKit.ngon(0.073, 24), 0.104)

	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 0.121, t * 0.017, 0),
				Vector3(0.058, 0.023, 0.12), STAHL, 0.003)
		_rund(k, Vector3(s * 0.131, -0.037, 0),
			Vector3(s * 0.131, 0.037, 0), 0.010, BLANK, 8)
		_niet(k, Vector3(s * 0.131, 0.036, 0), Vector3.UP, 0.015)

		_kasten(k, Vector3(0, s * 0.124, 0),
			Vector3(0.068, 0.052, 0.077), DUNKEL, 0.004)
		_niet(k, Vector3(0, s * 0.126, -0.041),
			Vector3.FORWARD, 0.014)


static func _handlauf(k: MeshKit) -> void:
	_rund(k, Vector3(-0.976, 0, -0.036),
		Vector3(0.976, 0, -0.036), 0.024, GELB, 16, 0.002)
	for x: float in [-0.93, 0.0, 0.93]:
		_kasten(k, Vector3(x, 0, 0.049),
			Vector3(0.115, 0.16, 0.022), STAHL, 0.009)
		_rund(k, Vector3(x, 0, 0.043),
			Vector3(x, 0, -0.036), 0.022, DUNKEL, 12)
		_rund(k, Vector3(x - 0.034, 0, -0.036),
			Vector3(x + 0.034, 0, -0.036), 0.029, STAHL, 12)
		for s: float in [-1.0, 1.0]:
			_niet(k, Vector3(x, s * 0.054, 0.036),
				Vector3.FORWARD, 0.013)
	for s: float in [-1.0, 1.0]:
		_rund(k, Vector3(s * 0.973, 0, -0.036),
			Vector3(s, 0, -0.036), 0.027, GUMMI, 12)
		for i: int in range(3):
			var x := s * (0.12 + 0.039 * i)
			_rund(k, Vector3(x - 0.008, 0, -0.036),
				Vector3(x + 0.008, 0, -0.036), 0.025, DUNKEL, 12, 0.0)


static func _haltebuegel(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.157, 0, 0.057),
			Vector3(0.086, 0.14, 0.026), STAHL, 0.008)
		for t: float in [-1.0, 1.0]:
			_niet(k, Vector3(s * 0.157, t * 0.046, 0.042),
				Vector3.FORWARD, 0.011)

	k.mat(ORANGE, 0.45, 0.53)
	k.tube(PackedVector3Array([
		Vector3(-0.157, 0, 0.05),
		Vector3(-0.157, 0, -0.019),
		Vector3(-0.148, 0, -0.039),
		Vector3(-0.127, 0, -0.05),
		Vector3(0.127, 0, -0.05),
		Vector3(0.148, 0, -0.039),
		Vector3(0.157, 0, -0.019),
		Vector3(0.157, 0, 0.05),
	]), 0.020, 12)
	_rund(k, Vector3(-0.102, 0, -0.05),
		Vector3(0.102, 0, -0.05), 0.022, GUMMI, 12)
	for i: int in range(7):
		var x := (i - 3) * 0.025
		_rund(k, Vector3(x - 0.003, 0, -0.05),
			Vector3(x + 0.003, 0, -0.05), 0.0235, DUNKEL, 10, 0.0)


static func _karabiner(k: MeshKit) -> void:
	k.mat(BLANK, 0.79, 0.36)
	k.tube(PackedVector3Array([
		Vector3(0.043, 0, 0.044),
		Vector3(0.047, 0, 0.066),
		Vector3(0.038, 0, 0.090),
		Vector3(0.017, 0, 0.103),
		Vector3(-0.014, 0, 0.104),
		Vector3(-0.037, 0, 0.091),
		Vector3(-0.047, 0, 0.061),
		Vector3(-0.031, 0, -0.064),
		Vector3(-0.019, 0, -0.087),
		Vector3(0.004, 0, -0.095),
		Vector3(0.024, 0, -0.086),
		Vector3(0.035, 0, -0.059),
	]), 0.010, 8)
	_rund(k, Vector3(0.035, 0, -0.062),
		Vector3(0.043, 0, 0.047), 0.009, DUNKEL, 8)
	_rund(k, Vector3(0.037, 0, -0.027),
		Vector3(0.041, 0, 0.023), 0.014, ORANGE, 10)
	_niet(k, Vector3(0.035, -0.009, -0.058),
		Vector3.DOWN, 0.011)


static func _leine(k: MeshKit) -> void:
	_rund(k, Vector3(0, 0, -1.287),
		Vector3(0, 0, 1.287), 0.010, GELB, 10, 0.0)
	for s: float in [-1.0, 1.0]:
		var drehung := 0.0 if s > 0.0 else 180.0
		var verdrehung := 0.0 if s > 0.0 else 90.0
		k.push(Vector3(0, 0, 1.386 * s),
			Vector3(0, drehung, verdrehung))
		_karabiner(k)
		k.pop()

		_rund(k, Vector3(0, 0, s * 1.222),
			Vector3(0, 0, s * 1.295), 0.018, STAHL, 12)
		for i: int in range(3):
			var z := 1.232 + 0.023 * i
			_rund(k, Vector3(0, 0, s * z),
				Vector3(0, 0, s * (z + 0.008)), 0.019, BLANK, 10, 0.0)
		k.mat(GELB, 0.04, 0.75)
		k.tube(PackedVector3Array([
			Vector3(0, 0, s * 1.27),
			Vector3(-0.017, 0, s * 1.301),
			Vector3(-0.012, 0, s * 1.324),
			Vector3(0.012, 0, s * 1.324),
			Vector3(0.017, 0, s * 1.301),
			Vector3(0, 0, s * 1.27),
		]), 0.007, 8)


# ------------------------------------------------------------------
# Bruecke
# ------------------------------------------------------------------

static func _bogenpunkt(i: int) -> Vector3:
	var x := -2.5 + float(i) * 5.0 / 16.0
	return Vector3(x, 0.225 - 0.44 * x * x / 6.25, 0)


static func _brueckenbogen(k: MeshKit) -> void:
	var kontur := PackedVector2Array()
	for i: int in range(17):
		var p := _bogenpunkt(i)
		kontur.append(Vector2(p.x, p.y - 0.113))
	for i: int in range(16, -1, -1):
		var p := _bogenpunkt(i)
		kontur.append(Vector2(p.x, p.y + 0.113))
	k.mat(STAHL, 0.58, 0.53)
	k.extrude(kontur, 0.34, 0.006)

	for i: int in range(16):
		var a := _bogenpunkt(i)
		var b := _bogenpunkt(i + 1)
		var mitte := (a + b) * 0.5
		var winkel := rad_to_deg(atan2(b.y - a.y, b.x - a.x))
		var laenge := a.distance_to(b)
		k.push(mitte, Vector3(0, 0, winkel))
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(0, 0.105 * s, 0),
				Vector3(laenge + 0.003, 0.033, 0.50), DUNKEL, 0.002)
		_kasten(k, Vector3(0, -0.008, -0.19),
			Vector3(laenge, 0.105, 0.055), HELL, 0.003)
		_kasten(k, Vector3(0, -0.011, -0.22),
			Vector3(laenge, 0.068, 0.014), DUNKEL, 0.001)

		if i >= 2 and i <= 13:
			_kasten(k, Vector3(0, -0.134, 0),
				Vector3(laenge - 0.004, 0.035, 0.19), GUMMI, 0.003)
			k.mat(LICHT, 0.05, 0.32, 1.15)
			k.box(Vector3(laenge - 0.018, 0.021, 0.145),
				0.004, Vector3(0, -0.157, 0))
		if i % 2 == 0:
			_kasten(k, Vector3(0, 0, -0.226),
				Vector3(0.041, 0.155, 0.027), STAHL, 0.003)
			_niet(k, Vector3(0, 0.055, -0.242), Vector3.FORWARD, 0.012)
		k.pop()

	for j: int in range(2):
		var kabel := PackedVector3Array()
		for i: int in range(17):
			kabel.append(_bogenpunkt(i) + Vector3(0, -0.028 + j * 0.033, -0.231))
		k.mat(GELB if j == 0 else ORANGE, 0.13, 0.62)
		k.tube(kabel, 0.011, 8)

	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 2.432, -0.212, 0),
			Vector3(0.136, 0.282, 0.485), STAHL, 0.009)
		for t: float in [-1.0, 1.0]:
			_niet(k, Vector3(s * 2.437, -0.212 + t * 0.079, -0.244),
				Vector3.FORWARD, 0.022)


static func _brueckenpult(k: MeshKit) -> void:
	_kasten(k, Vector3(0, -0.438, 0.055),
		Vector3(2.29, 0.124, 0.65), DUNKEL, 0.018)
	_kasten(k, Vector3(0, -0.126, 0.074),
		Vector3(2.19, 0.56, 0.58), HUELLE, 0.022)

	for i: int in range(3):
		var x := (i - 1) * 0.716
		_kasten(k, Vector3(x, -0.122, -0.226),
			Vector3(0.685, 0.465, 0.027), STAHL, 0.008)
		_kasten(k, Vector3(x, -0.118, -0.244),
			Vector3(0.645, 0.427, 0.015), HUELLE, 0.005)
		_kasten(k, Vector3(x, 0.027, -0.263),
			Vector3(0.187, 0.041, 0.031), DUNKEL, 0.005)
		for j: int in range(5):
			_kasten(k, Vector3(x, -0.243 + j * 0.027, -0.256),
				Vector3(0.352, 0.011, 0.012), DUNKEL, 0.001)
		for s: float in [-1.0, 1.0]:
			for t: float in [-1.0, 1.0]:
				_niet(k, Vector3(x + s * 0.286, -0.121 + t * 0.177, -0.257),
					Vector3.FORWARD, 0.012)

	_kasten(k, Vector3(0, 0.175, 0),
		Vector3(2.4, 0.132, 0.8), DUNKEL, 0.024)
	_kasten(k, Vector3(0, 0.239, 0),
		Vector3(2.34, 0.037, 0.752), STAHL, 0.009)
	_kasten(k, Vector3(0, 0.31, 0.319),
		Vector3(2.275, 0.144, 0.103), HUELLE, 0.012)

	for i: int in range(3):
		var x := -0.831 + i * 0.545
		_kasten(k, Vector3(x, 0.263, 0.112),
			Vector3(0.494, 0.026, 0.235), DUNKEL, 0.008)
		_kasten(k, Vector3(x, 0.279, 0.112),
			Vector3(0.445, 0.009, 0.19), Color("254342"), 0.003)
		for j: int in range(5):
			var l := 0.077 + float((j * 7 + i * 3) % 9) * 0.03
			_kasten(k, Vector3(x - 0.19 + l * 0.5, 0.285, 0.047 + j * 0.031),
				Vector3(l, 0.003, 0.007), Color("83b9a2"), 0.0)

	for i: int in range(11):
		for j: int in range(3):
			var x := -1.034 + i * 0.086
			var z := -0.28 + j * 0.079
			var c := EMAIL
			if i == 10:
				c = ROT
			elif j == 2 and i % 3 == 0:
				c = GELB
			elif j == 0 and i < 3:
				c = GRUEN
			_kasten(k, Vector3(x, 0.269, z),
				Vector3(0.069, 0.023, 0.061), GUMMI, 0.003)
			_kasten(k, Vector3(x, 0.287, z),
				Vector3(0.056, 0.02, 0.048), c, 0.004)

	for i: int in range(3):
		var x := 0.068 + i * 0.182
		_kasten(k, Vector3(x, 0.267, -0.169),
			Vector3(0.139, 0.02, 0.286), DUNKEL, 0.005)
		_kasten(k, Vector3(x, 0.279, -0.169),
			Vector3(0.032, 0.008, 0.243), GUMMI, 0.003)
		var spitze := Vector3(x, 0.461, -0.238 + i * 0.065)
		_rund(k, Vector3(x, 0.276, -0.17), spitze, 0.012, BLANK, 10)
		_rund(k, spitze - Vector3(0.047, 0, 0),
			spitze + Vector3(0.047, 0, 0), 0.033,
			ORANGE if i == 2 else GUMMI, 12, 0.004)

	# Offener Becherhalter mit Gummiboden und Stahlring.
	var becher := Vector3(0.87, 0.264, -0.104)
	_rund(k, becher, becher + Vector3(0, 0.009, 0), 0.121, GUMMI, 24)
	k.push(becher + Vector3(0, 0.018, 0))
	k.mat(BLANK, 0.72, 0.36)
	k.torus(0.111, 0.012, 24, 8)
	k.pop()
	for s: float in [-1.0, 1.0]:
		_rund(k, becher + Vector3(s * 0.113, 0, 0),
			becher + Vector3(s * 0.113, 0.07, 0), 0.009, STAHL, 8)
	k.push(becher + Vector3(0, 0.07, 0))
	k.mat(STAHL, 0.6, 0.47)
	k.torus(0.111, 0.009, 24, 6)
	k.pop()


# ------------------------------------------------------------------
# Schilder
# ------------------------------------------------------------------

static func _schild(k: MeshKit, w: float, h: float, grund: Color,
		rand: Color) -> void:
	k.mat(grund, 0.22, 0.43)
	k.extrude(MeshKit.round_rect(w, h, 0.025, 5), 0.022, 0.002)
	_rahmen(k, Vector3(0, 0, -0.012), Vector2(w - 0.019, h - 0.019),
		Vector2(w - 0.035, h - 0.035), 0.019, 0.012, 0.003, rand)
	for s: float in [-1.0, 1.0]:
		for t: float in [-1.0, 1.0]:
			_niet(k, Vector3(s * (w * 0.5 - 0.034),
				t * (h * 0.5 - 0.034), -0.013), Vector3.FORWARD, 0.009)


static func _akkuwarnung(k: MeshKit) -> void:
	_schild(k, 0.6, 0.45, Color("e5c16c"), SCHRIFT)
	_text(k, "25 KW", Vector3(0, 0.063, -0.015), 0.122, ROT, -2.0)
	_text(k, "MEHR NICHT", Vector3(0, -0.087, -0.015), 0.051, SCHRIFT, 1.5)
	k.mat(ROT, 0.02, 0.78)
	k.tube(PackedVector3Array([
		Vector3(-0.195, -0.14, -0.015),
		Vector3(-0.086, -0.149, -0.015),
		Vector3(0.016, -0.143, -0.015),
		Vector3(0.181, -0.153, -0.015),
	]), 0.004, 6)


static func _sparschild(k: MeshKit) -> void:
	_schild(k, 0.6, 0.45, EMAIL, BUG)
	_text(k, "ERST DENKEN", Vector3(0, 0.116, -0.015), 0.049, SCHRIFT)
	_text(k, "DANN DUSCHEN", Vector3(0, 0.039, -0.015), 0.046, BUG)

	k.mat(BUG, 0.08, 0.63)
	k.tube(PackedVector3Array([
		Vector3(0.101, -0.163, -0.015),
		Vector3(0.101, -0.053, -0.015),
		Vector3(0.091, -0.036, -0.015),
		Vector3(0.067, -0.026, -0.015),
		Vector3(0.009, -0.026, -0.015),
		Vector3(-0.008, -0.04, -0.015),
	]), 0.006, 7)
	_kasten(k, Vector3(-0.008, -0.052, -0.015),
		Vector3(0.103, 0.017, 0.005), BUG, 0.002)
	for i: int in range(5):
		for j: int in range(2):
			var x := -0.047 + i * 0.019
			var y := -0.077 - j * 0.042
			_stab(k, Vector3(x, y, -0.015),
				Vector3(x - 0.009, y - 0.023, -0.015),
				0.005, 0.005, HECK, 0.0)


static func _raum(k: MeshKit, nummer: int) -> void:
	var namen: Array[String] = [
		"LUFTSCHACHT", "PUMPEN", "FRACHT", "KRANKENSTATION",
		"KUEHLRAUM", "AUTOMATIK", "SCHLEUSE", "AUSLEGER",
	]
	var farbe := HECK
	if nummer >= 7:
		farbe = TURM
	elif nummer >= 4:
		farbe = BUG

	_schild(k, 0.9, 0.32, EMAIL, farbe)

	# Bei Ansicht von -Z liegt die Nummer links.
	k.push(Vector3(0.313, 0, -0.013))
	k.mat(farbe, 0.24, 0.4)
	k.extrude(MeshKit.round_rect(0.181, 0.233, 0.017, 4), 0.004, 0.001)
	k.pop()
	_text(k, str(nummer), Vector3(0.313, 0, -0.017), 0.152, EMAIL)
	_kasten(k, Vector3(0.197, 0, -0.014),
		Vector3(0.008, 0.224, 0.004), farbe, 0.001)

	var wort: String = namen[nummer - 1]
	var h := minf(0.082, 0.535 / (float(wort.length()) * 0.78))
	_text(k, wort, Vector3(-0.103, 0.007, -0.016), h, SCHRIFT)
	_kasten(k, Vector3(-0.104, -0.078, -0.014),
		Vector3(0.523, 0.008, 0.004), farbe, 0.001)


static func _wegpfeil(k: MeshKit) -> void:
	_schild(k, 0.7, 0.28, HECK, EMAIL)
	# Beim Blick auf die Vorderseite (-Z) weist -X nach rechts.
	k.push(Vector3(0, 0, -0.014))
	k.mat(EMAIL, 0.15, 0.42)
	k.extrude(PackedVector2Array([
		Vector2(-0.278, 0),
		Vector2(-0.111, -0.101),
		Vector2(-0.111, -0.039),
		Vector2(0.252, -0.039),
		Vector2(0.252, 0.039),
		Vector2(-0.111, 0.039),
		Vector2(-0.111, 0.101),
	]), 0.005, 0.001)
	k.pop()


# ------------------------------------------------------------------
# Zwischenraeume
# ------------------------------------------------------------------

static func _wandflicken(k: MeshKit) -> void:
	var rand := PackedVector2Array([
		Vector2(-0.583, -0.416),
		Vector2(-0.524, -0.478),
		Vector2(-0.213, -0.482),
		Vector2(0.136, -0.466),
		Vector2(0.535, -0.478),
		Vector2(0.58, -0.411),
		Vector2(0.577, 0.124),
		Vector2(0.559, 0.445),
		Vector2(0.468, 0.479),
		Vector2(-0.194, 0.471),
		Vector2(-0.516, 0.481),
		Vector2(-0.579, 0.403),
		Vector2(-0.568, 0.038),
	])
	k.mat(Color("929d97"), 0.61, 0.62)
	k.extrude(rand, 0.033, 0.004)

	# Unregelmaessige Raupe mit einzelnen aufgeworfenen Schweissperlen.
	var naht := PackedVector3Array()
	for i: int in range(rand.size()):
		var a: Vector2 = rand[i]
		var b: Vector2 = rand[(i + 1) % rand.size()]
		var n := maxi(1, int(ceil(a.distance_to(b) / 0.052)))
		for j: int in range(n):
			var p := a.lerp(b, float(j) / float(n))
			var hub := sin(float(i * 19 + j * 7)) * 0.003
			naht.append(Vector3(p.x, p.y, -0.014 + hub))
			if j % 3 == 0:
				k.push(Vector3(p.x, p.y, -0.019 + hub))
				k.mat(BLANK if (i + j) % 4 != 0 else ROST, 0.68, 0.51)
				k.ellipsoid(Vector3(0.017, 0.015, 0.009), 8, 4)
				k.pop()
	naht.append(naht[0])
	k.mat(Color("685f55"), 0.64, 0.66)
	k.tube(naht, 0.013, 8)

	# Alte, nur teilweise ueberdeckte Reparaturmarke.
	for i: int in range(3):
		k.push(Vector3(-0.41 + 0.055 * i, 0.344, -0.018),
			Vector3(0, 0, -22))
		_kasten(k, Vector3.ZERO,
			Vector3(0.027, 0.118, 0.003), ORANGE, 0.001)
		k.pop()


static func _spantrahmen(k: MeshKit) -> void:
	_rahmen(k, Vector3.ZERO, Vector2(2.0, 2.2),
		Vector2(1.08, 1.46), 0.044, 0.177, 0.086, STAHL)
	_rahmen(k, Vector3.ZERO, Vector2(1.26, 1.64),
		Vector2(1.012, 1.392), 0.247, 0.142, 0.182, DUNKEL)

	for s: float in [-1.0, 1.0]:
		_rahmen(k, Vector3(0, 0, s * 0.097),
			Vector2(1.167, 1.547), Vector2(0.98, 1.36),
			0.211, 0.12, 0.056, HELL)
		_rahmen(k, Vector3(0, 0, s * 0.119),
			Vector2(1.085, 1.465), Vector2(0.98, 1.36),
			0.171, 0.12, 0.012, BLANK)

		_kasten(k, Vector3(s * 0.945, 0, 0),
			Vector3(0.11, 2.16, 0.201), DUNKEL, 0.006)
		_kasten(k, Vector3(0, s * 1.044, 0),
			Vector3(1.81, 0.112, 0.201), DUNKEL, 0.006)

		for t: float in [-1.0, 1.0]:
			_stab(k, Vector3(s * 0.58, t * 0.725, 0),
				Vector3(s * 0.932, t * 1.015, 0), 0.074, 0.15, STAHL)
			for z: float in [-0.055, 0.055]:
				_niet(k, Vector3(s * 0.812, t * 0.773, z),
					Vector3.BACK * signf(z), 0.026)

		for i: int in range(6):
			var y := -0.65 + i * 0.26
			_kasten(k, Vector3(s * 0.768, y, -0.047),
				Vector3(0.169, 0.101, 0.018), HELL, 0.004)
			_niet(k, Vector3(s * 0.768, y, -0.061),
				Vector3.FORWARD, 0.021)
			_niet(k, Vector3(s * 0.768, y, 0.047),
				Vector3.BACK, 0.021)

		for i: int in range(4):
			var x := -0.378 + i * 0.252
			_kasten(k, Vector3(x, s * 0.89, -0.052),
				Vector3(0.148, 0.086, 0.021), STAHL, 0.003)
			_niet(k, Vector3(x, s * 0.89, -0.066),
				Vector3.FORWARD, 0.018)

	# Gelbe Anfasskanten am eigentlichen Durchstieg.
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.535, 0, -0.121),
			Vector3(0.045, 0.374, 0.008), GELB, 0.003)


static func _kriechrost(k: MeshKit) -> void:
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.472, 0, 0),
			Vector3(0.056, 0.06, 2.0), STAHL, 0.003)
		_kasten(k, Vector3(0, 0, s * 0.974),
			Vector3(0.896, 0.056, 0.052), STAHL, 0.002)

	for i: int in range(13):
		var x := -0.42 + i * 0.07
		_kasten(k, Vector3(x, -0.004, 0),
			Vector3(0.014, 0.048, 1.904), DUNKEL, 0.001)

	for i: int in range(39):
		var z := -0.931 + i * 0.049
		_kasten(k, Vector3(0, 0.021, z),
			Vector3(0.894, 0.015, 0.015),
			HELL if i % 7 == 0 else STAHL, 0.001)

	for s: float in [-1.0, 1.0]:
		for z: float in [-0.89, -0.45, 0.0, 0.45, 0.89]:
			_niet(k, Vector3(s * 0.472, 0.027, z), Vector3.UP, 0.014)
		for z: float in [-0.742, 0.742]:
			_kasten(k, Vector3(s * 0.472, 0.028, z),
				Vector3(0.048, 0.004, 0.148), GELB, 0.001)


static func _kabelrinne(k: MeshKit) -> void:
	_kasten(k, Vector3(0, -0.061, 0),
		Vector3(0.35, 0.018, 2.0), STAHL, 0.002)
	for s: float in [-1.0, 1.0]:
		_kasten(k, Vector3(s * 0.168, -0.003, 0),
			Vector3(0.014, 0.12, 2.0), STAHL, 0.002)
		_kasten(k, Vector3(s * 0.157, 0.061, 0),
			Vector3(0.036, 0.018, 2.0), HELL, 0.003)

	# Beide Enden jedes Kabels sind parallel zu Z und haben identische
	# Querschnittskoordinaten fuer anschliessende Rinnen.
	for i: int in range(5):
		var x := -0.115 + i * 0.0575
		var r := 0.022 if i % 2 == 0 else 0.018
		var y := -0.049 + r
		var kabel := PackedVector3Array()
		for j: int in range(17):
			var z := -1.0 + j * 0.125
			var f := 0.0
			if j > 1 and j < 15:
				f = sin(PI * float(j - 1) / 14.0)
			kabel.append(Vector3(
				x + 0.005 * sin(j * 0.74 + i) * f,
				y + 0.007 * (1.0 + sin(j * 0.83 + i)) * f,
				z
			))
		k.mat(GELB if i != 3 else Color("cca044"), 0.12, 0.66)
		k.tube(kabel, r, 10)

	for z: float in [-0.82, -0.28, 0.28, 0.82]:
		_kasten(k, Vector3(0, 0.014, z),
			Vector3(0.318, 0.012, 0.027), DUNKEL, 0.002)
		for s: float in [-1.0, 1.0]:
			_kasten(k, Vector3(s * 0.148, -0.015, z),
				Vector3(0.013, 0.063, 0.027), DUNKEL, 0.002)
			_niet(k, Vector3(s * 0.146, 0.021, z), Vector3.UP, 0.009)

	for s: float in [-1.0, 1.0]:
		for i: int in range(10):
			_kasten(k, Vector3(s * 0.174, -0.004, -0.9 + i * 0.2),
				Vector3(0.003, 0.024, 0.084), DUNKEL, 0.001)


# ------------------------------------------------------------------
# Kleine Fundstuecke
# ------------------------------------------------------------------

static func _notizzettel(k: MeshKit) -> void:
	k.mat(Color("eee4b9"), 0.0, 0.91)
	k.extrude(PackedVector2Array([
		Vector2(-0.108, -0.128),
		Vector2(-0.061, -0.132),
		Vector2(0.016, -0.128),
		Vector2(0.076, -0.13),
		Vector2(0.107, -0.101),
		Vector2(0.109, 0.119),
		Vector2(-0.109, 0.124),
	]), 0.002, 0.0003)

	# Umgeknickte, unbeschriftete untere Ecke.
	k.push(Vector3(0, 0, -0.002), Vector3(0, 0, 0))
	k.mat(Color("d5c899"), 0.0, 0.91)
	k.extrude(PackedVector2Array([
		Vector2(0.076, -0.13),
		Vector2(0.107, -0.101),
		Vector2(0.077, -0.102),
	]), 0.001, 0.0002)
	k.pop()

	for s: float in [-1.0, 1.0]:
		k.push(Vector3(s * 0.056, 0.118, -0.002),
			Vector3(0, 0, s * 9.0))
		k.mat(Color("c6b88a"), 0.02, 0.77)
		k.extrude(PackedVector2Array([
			Vector2(-0.038, -0.017),
			Vector2(-0.026, -0.019),
			Vector2(-0.011, -0.016),
			Vector2(0.003, -0.019),
			Vector2(0.023, -0.016),
			Vector2(0.038, -0.018),
			Vector2(0.038, 0.018),
			Vector2(-0.038, 0.018),
		]), 0.002, 0.0002)
		for i: int in range(4):
			_kasten(k, Vector3(-0.026 + i * 0.017, 0, -0.0012),
				Vector3(0.001, 0.028, 0.0005), Color("d9cea5"), 0.0)
		k.pop()


static func _schraubenglas(k: MeshKit) -> void:
	# Offenes, dickwandiges Glas. Die Schrauben sind von oben sichtbar.
	k.mat(Color("a2bdb4"), 0.12, 0.25)
	k.lathe(PackedVector2Array([
		Vector2(0.0, -0.09),
		Vector2(0.048, -0.09),
		Vector2(0.056, -0.086),
		Vector2(0.060, -0.076),
		Vector2(0.060, 0.042),
		Vector2(0.057, 0.054),
		Vector2(0.048, 0.065),
		Vector2(0.048, 0.081),
		Vector2(0.052, 0.083),
		Vector2(0.052, 0.089),
		Vector2(0.045, 0.09),
		Vector2(0.043, 0.085),
		Vector2(0.043, 0.063),
		Vector2(0.053, 0.045),
		Vector2(0.055, -0.074),
		Vector2(0.048, -0.081),
		Vector2(0.0, -0.081),
	]), 24, 32.0)

	for i: int in range(2):
		k.push(Vector3(0, 0.068 + i * 0.007, 0))
		k.mat(Color("c2d2c7"), 0.15, 0.29)
		k.torus(0.048, 0.002, 20, 5)
		k.pop()

	# Mechanischer Kleinteilevorrat mit verschiedenen Kopfmaterialien.
	_rund(k, Vector3(0, -0.073, 0),
		Vector3(0, 0.015, 0), 0.051, DUNKEL, 16, 0.0)

	for i: int in range(9):
		var a := float(i) * 2.39996
		var r := 0.031 * sqrt(float(i) / 8.0)
		var p := Vector3(cos(a) * r, 0.028 + 0.004 * (i % 3), sin(a) * r)
		k.push(p, Vector3(18.0 + i * 7.0, i * 39.0, -23.0 + i * 5.0))
		_rund(k, Vector3(0, -0.017, 0), Vector3(0, 0.013, 0),
			0.004, STAHL, 6, 0.0)
		_rund(k, Vector3(0, 0.012, 0), Vector3(0, 0.019, 0),
			0.008, BLANK if i % 3 != 0 else ROST, 6, 0.0)
		_kasten(k, Vector3(0, 0.0193, 0),
			Vector3(0.011, 0.0007, 0.0016), GUMMI, 0.0)
		k.pop()

	# Abgeriebener Papierstreifen auf der Vorderseite.
	k.mat(Color("ded4af"), 0.02, 0.83)
	for i: int in range(7):
		var a := deg_to_rad(-36.0 + i * 12.0)
		k.push(Vector3(sin(a) * 0.0603, -0.024, -cos(a) * 0.0603),
			Vector3(0, -rad_to_deg(a), 0))
		k.box(Vector3(0.0128, 0.041, 0.001), 0.0002)
		k.pop()
