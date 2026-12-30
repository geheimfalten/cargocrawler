extends RefCounted

# Klebeschleimdose
# Tropfenkopf und offene Sichtkartusche

const DOSE := "ut_schleimdose"

const MM := 0.001
const MUENDUNG := Vector3(0, 151, -107)

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

const SCHLEIM := Color("7ddc2f")
const PETROL := Color("214148")
const GUMMI := Color("17292d")
const EMAILLE := Color("e2e4cf")
const ORANGE := Color("ef762c")
const STAHL := Color("53666b")
const ALU := Color("afbfbc")
const MESSING := Color("cda252")


static func ids() -> PackedStringArray:
	return PackedStringArray([DOSE])


static func duese() -> Vector3:
	return MUENDUNG * MM


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()

	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * MM)

	match id:
		DOSE:
			_griff(k)
			_kartusche(k)
			_klebstoff(k)
			_spruehkopf(k)
			_auslass(k)
			_tropfen(k)

		_:
			push_error("Unbekanntes Schleimmodell " + id)

	k.pop()

	assert(k.tri_count() <= 5000)

	var b := k.aabb()
	assert(b.size.x <= 0.10001)
	assert(b.size.y <= 0.24001)
	assert(b.size.z <= 0.20001)

	return k


# ---------------------------------------------------------------------------
# Werkstoffe
# ---------------------------------------------------------------------------

static func _mat(k: MeshKit, c: Color) -> void:
	if c == SCHLEIM:
		k.mat(c, 0.015, 0.105, 0.43)
	elif c == GUMMI:
		k.mat(c, 0.025, 0.83)
	elif c in [STAHL, ALU, MESSING]:
		k.mat(c, 0.81, 0.31)
	elif c == PETROL:
		k.mat(c, 0.43, 0.42)
	else:
		k.mat(c, 0.18, 0.46)


static func _rad(
	k: MeshKit,
	p: Vector3,
	d: Vector3,
	r: float,
	h: float,
	c: Color,
	n: int = 8,
	fase: float = 1.5
) -> void:
	_mat(k, c)
	k.push_dir(p, d)
	k.cyl(r, h, n, fase)
	k.pop()


static func _drehteil(
	k: MeshKit,
	profil: PackedVector2Array,
	c: Color,
	n: int = 20,
	glatt: float = 36.0
) -> void:
	_mat(k, c)
	k.lathe(profil, n, glatt)


# ---------------------------------------------------------------------------
# Griff und Standring
# ---------------------------------------------------------------------------

static func _griff(k: MeshKit) -> void:
	# Orangefarbener Bodenverschluss

	_drehteil(k, PackedVector2Array([
		Vector2(0, -62),
		Vector2(32, -62),
		Vector2(37, -57),
		Vector2(37, -46),
		Vector2(0, -46)
	]), ORANGE)

	# Hohle Griffhuelse
	# Drei Griffmulden

	_drehteil(k, PackedVector2Array([
		Vector2(22, -51),
		Vector2(31, -51),
		Vector2(31, -39),
		Vector2(29, -33),
		Vector2(29, -25),
		Vector2(32, -19),
		Vector2(32, -14),
		Vector2(29, -8),
		Vector2(29, 8),
		Vector2(32, 14),
		Vector2(32, 19),
		Vector2(29, 25),
		Vector2(29, 33),
		Vector2(31, 39),
		Vector2(31, 51),
		Vector2(22, 51),
		Vector2(22, -51)
	]), GUMMI, 20, 48.0)

	# Unterer Kartuschensitz

	_drehteil(k, PackedVector2Array([
		Vector2(0, 46),
		Vector2(38, 46),
		Vector2(38, 61),
		Vector2(0, 61)
	]), PETROL)


# ---------------------------------------------------------------------------
# Sichtkartusche
# ---------------------------------------------------------------------------

static func _kartusche(k: MeshKit) -> void:
	# Vier geschwungene Schutzstege

	var steg := PackedVector2Array([
		Vector2(31, 56),
		Vector2(42, 56),
		Vector2(42, 70),
		Vector2(37, 78),
		Vector2(37, 102),
		Vector2(42, 110),
		Vector2(42, 124),
		Vector2(31, 124)
	])

	for i: int in 4:
		var winkel := 45.0 + float(i) * 90.0

		_mat(k, EMAILLE)
		k.push(Vector3.ZERO, Vector3(0, winkel, 0))
		k.extrude(steg, 12.0, 1.5, 24.0)
		k.pop()

	# Kartuschenschulter

	_drehteil(k, PackedVector2Array([
		Vector2(0, 119),
		Vector2(38, 119),
		Vector2(38, 131),
		Vector2(29, 136),
		Vector2(22, 141),
		Vector2(0, 141)
	]), PETROL, 20, 32.0)

	# Seitliche Verschlussbolzen

	for s: float in [-1.0, 1.0]:
		for y: float in [53.5, 125.0]:
			_rad(
				k,
				Vector3(s * 38.0, y, 0),
				X * s,
				5.0, 12.0,
				MESSING, 8, 1.0
			)


# ---------------------------------------------------------------------------
# Sichtbarer Klebeschleim
# ---------------------------------------------------------------------------

static func _klebstoff(k: MeshKit) -> void:
	# Seitlich verzogener Schleimfaden

	var schraeg := Basis(
		X,
		Vector3(0.20, 1.0, -0.05),
		Z
	)

	var lage := Transform3D(
		schraeg,
		Vector3(-14.0, 0, 3.5)
	)

	k.push_x(lage)

	_drehteil(k, PackedVector2Array([
		Vector2(0, 56),
		Vector2(22, 56),
		Vector2(24, 63),
		Vector2(26, 70),
		Vector2(24, 80),
		Vector2(19, 88),
		Vector2(10, 94),
		Vector2(5, 103),
		Vector2(5, 110),
		Vector2(8, 116),
		Vector2(15, 124),
		Vector2(0, 124)
	]), SCHLEIM, 20, 68.0)

	k.pop()

	# Haengender Resttropfen

	k.push(Vector3(-17, 0, 2))

	_drehteil(k, PackedVector2Array([
		Vector2(0, 100),
		Vector2(4, 101),
		Vector2(6, 105),
		Vector2(5, 110),
		Vector2(3, 115),
		Vector2(8, 124),
		Vector2(0, 124)
	]), SCHLEIM, 12, 72.0)

	k.pop()


# ---------------------------------------------------------------------------
# Spruehkopf und Daumentaste
# ---------------------------------------------------------------------------

static func _spruehkopf(k: MeshKit) -> void:
	# Ventilgehaeuse

	_mat(k, EMAILLE)
	k.box(
		Vector3(40, 30, 72),
		4.0,
		Vector3(0, 151, -8)
	)

	# Breite Wipptaste

	var taste := PackedVector2Array([
		Vector2(-18, 161),
		Vector2(22, 161),
		Vector2(34, 166),
		Vector2(40, 176),
		Vector2(-11, 176),
		Vector2(-18, 172)
	])

	_mat(k, ORANGE)
	k.push(Vector3.ZERO, Vector3(0, -90, 0))
	k.extrude(taste, 28.0, 1.5, 28.0)
	k.pop()

	# Achskappen

	for s: float in [-1.0, 1.0]:
		_rad(
			k,
			Vector3(s * 21.0, 151, 7),
			X * s,
			8.0, 12.0,
			STAHL, 8, 1.5
		)


# ---------------------------------------------------------------------------
# Hohle Klebstoffduese
# ---------------------------------------------------------------------------

static func _auslass(k: MeshKit) -> void:
	var ende := -MUENDUNG.z

	k.push_dir(
		Vector3(MUENDUNG.x, MUENDUNG.y, 0),
		V
	)

	# Durchgehende Bohrung
	# Verdickte Abrisslippe

	_drehteil(k, PackedVector2Array([
		Vector2(6, 39),
		Vector2(11.5, 39),
		Vector2(16, 47),
		Vector2(16, 69),
		Vector2(12, 76),
		Vector2(12, 83),
		Vector2(16, 89),
		Vector2(16, ende - 4.0),
		Vector2(12, ende),
		Vector2(6, ende),
		Vector2(6, 39)
	]), ALU, 20, 32.0)

	# Zwoelfkantverschluss

	_drehteil(k, PackedVector2Array([
		Vector2(11, 51),
		Vector2(21, 51),
		Vector2(21, 64),
		Vector2(11, 64),
		Vector2(11, 51)
	]), ORANGE, 12, 12.0)

	k.pop()


# ---------------------------------------------------------------------------
# Klebstoffrest an der Unterkante
# ---------------------------------------------------------------------------

static func _tropfen(k: MeshKit) -> void:
	k.push(
		MUENDUNG + Vector3(0, 0, 13)
	)

	_drehteil(k, PackedVector2Array([
		Vector2(0, -46),
		Vector2(4, -45),
		Vector2(7, -41),
		Vector2(7, -37),
		Vector2(4, -31),
		Vector2(3, -22),
		Vector2(6, -16),
		Vector2(8, -11),
		Vector2(0, -11)
	]), SCHLEIM, 12, 72.0)

	k.pop()
