extends RefCounted
## Einstecken und Herausholen als reine Rechnung im Brustraum (-Z Kopf, +Y Ruecken), geschrieben von Codex, Auftraege stopfgeste.txt und
## stopfgeste2.txt. tragesack.gd startet sie und legt sie auf Pfote, Teil und Deckel. Nachrechnen: tools/gestenpruef.gd, ansehen: tools/gestenfilm.gd

const SCHRITTE := 40

var _glatt := PackedFloat64Array()   ## Zeit je Abschnitt
var _frei := 0.0
var _gesamt := 0.0

var _figur: String
var _raus: bool
var _marder: bool
var _mokka: bool
var _s: Vector3
var _ober: float
var _unter: float
var _arm: float
var _hals: Vector3
var _kopf: Vector3
var _kopf_r: float
var _brust: AABB
var _halt: Vector3
var _last: float
var _start: Transform3D
var _mass: Vector3
var _griff: Vector3
var _griff_b: Basis
var _hoehe: float
var _zeit: float
var _zehen: float
var _hub: float
var _winkel: float
var _reichweite: float
var _griff_lokal: Transform3D
var _flach: Basis
var _breite: float
var _dicke: float
var _laenge: float


func beginnen(d: Dictionary) -> void:
	_figur = d["figur"]
	_raus = d["raus"]
	_marder = _figur == "marder"
	_mokka = _figur == "mokka"
	_s = d["schulter"]
	_ober = d["ober"]
	_unter = d["unter"]
	_arm = _ober + _unter
	_hals = d["hals"]
	_kopf = d["kopf"]
	_kopf_r = d["kopf_r"]
	_brust = d["brust"]
	_halt = d["halt"]
	_last = clampf(float(d["last"]), 0.0, 1.0)
	_start = d["teil"]
	_start.basis = _start.basis.orthonormalized()
	_mass = d["teil_mass"]
	_mass = _mass.abs()
	_griff = d["griff"]
	_griff_b = d["griff_b"]
	_griff_b = _griff_b.orthonormalized()
	_hoehe = d["hoehe"]

	_zehen = 0.09 if _marder else 0.08
	_hub = 0.039 if _marder else 0.024
	_winkel = 2.82 if _mokka else 2.67
	_reichweite = 0.990 if _mokka else 0.965

	_zeit = lerpf(1.15, 1.85, _last)
	if _raus:
		_zeit *= 0.985

	var anfang: Transform3D = _start
	if _raus:
		anfang.origin = _halt

	_griff_lokal = anfang.affine_inverse() * Transform3D(_griff_b, _griff)

	if _raus:
		var abstand: float = _griff_lokal.origin.length()
		if abstand > _zehen * 1.8 + _mass.length() * 0.55:
			_griff_lokal.origin = Vector3.ZERO

	_flach = _ausrichtung()
	var ausdehnung: Vector3 = _ausdehnung(_flach, _mass)
	_breite = ausdehnung.x
	_dicke = ausdehnung.y
	_laenge = ausdehnung.z


func dauer() -> float:
	return _zeit


func _weich(x: float) -> float:
	var u: float = clampf(x, 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)


func _phase(t: float, a: float, b: float) -> float:
	return clampf((t - a) / maxf(b - a, 0.000001), 0.0, 1.0)


func _von_bis(t: float, a: float, b: float) -> float:
	return _weich(_phase(t, a, b))


func _glocke(t: float, a: float, b: float) -> float:
	var u: float = _phase(t, a, b)
	var v: float = 4.0 * u * (1.0 - u)
	return v * v


func _fahrt(x: float, rampe: float = 0.18) -> float:
	var u: float = clampf(x, 0.0, 1.0)
	var r: float = clampf(rampe, 0.01, 0.49)
	var norm: float = 1.0 / (1.0 - r)
	if u < r:
		return norm * u * u / (2.0 * r)
	if u > 1.0 - r:
		var rest: float = 1.0 - u
		return 1.0 - norm * rest * rest / (2.0 * r)
	return norm * (u - 0.5 * r)


func _drehen(a: Basis, b: Basis, u: float) -> Basis:
	if u <= 0.0:
		return a
	if u >= 1.0:
		return b
	var qa: Quaternion = a.get_rotation_quaternion()
	var qb: Quaternion = b.get_rotation_quaternion()
	return Basis(qa.slerp(qb, u).normalized()).orthonormalized()


func _drehwinkel(a: Basis, b: Basis) -> float:
	var qa: Quaternion = a.get_rotation_quaternion()
	var qb: Quaternion = b.get_rotation_quaternion()
	return 2.0 * acos(clampf(absf(qa.dot(qb)), 0.0, 1.0))


func _ausdehnung(b: Basis, m: Vector3) -> Vector3:
	return b.x.abs() * m.x + b.y.abs() * m.y + b.z.abs() * m.z


func _ausrichtung() -> Basis:
	var achsen: Array[Vector3] = [
		Vector3.RIGHT,
		Vector3.UP,
		Vector3.BACK
	]
	var beste: Basis = Basis.IDENTITY
	var kosten: float = INF

	for i in range(3):
		for j in range(3):
			if i == j:
				continue
			for sx in [-1.0, 1.0]:
				for sy in [-1.0, 1.0]:
					var x: Vector3 = achsen[i] * float(sx)
					var y: Vector3 = achsen[j] * float(sy)
					var z: Vector3 = x.cross(y)
					var b: Basis = Basis(x, y, z)
					var m: Vector3 = _ausdehnung(b, _mass)
					var g: Vector3 = b * _griff_lokal.origin
					var winkel: float = _drehwinkel(_start.basis, b)
					var wert: float = m.y * 100.0 - m.z * 12.0
					wert += maxf(g.x, 0.0) * 2.0
					wert += maxf(g.z, 0.0) * 3.0
					wert += absf(g.y) * 0.8
					wert += winkel * 0.020
					if wert < kosten:
						kosten = wert
						beste = b

	return beste


func _hermite(
	a: Vector3,
	b: Vector3,
	ma: Vector3,
	mb: Vector3,
	u: float
) -> Vector3:
	var x: float = clampf(u, 0.0, 1.0)
	var x2: float = x * x
	var x3: float = x2 * x
	return (
		a * (2.0 * x3 - 3.0 * x2 + 1.0)
		+ ma * (x3 - 2.0 * x2 + x)
		+ b * (-2.0 * x3 + 3.0 * x2)
		+ mb * (x3 - x2)
	)


func _tangente(a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var links: float = a.distance_to(b)
	var rechts: float = b.distance_to(c)
	if links < 0.00001 or rechts < 0.00001:
		return Vector3.ZERO
	var richtung: Vector3 = (b - a) / links + (c - b) / rechts
	if richtung.length_squared() < 0.000001:
		return Vector3.ZERO
	return richtung.normalized() * minf(links, rechts) * 0.88


func _kurve(p: Array[Vector3], u: float) -> Vector3:
	var n: int = p.size()
	if u <= 0.0:
		return p[0]
	if u >= 1.0:
		return p[n - 1]

	var gesamt: float = 0.0
	for i in range(n - 1):
		gesamt += p[i].distance_to(p[i + 1])

	var ziel: float = gesamt * u
	var vorher: float = 0.0

	for i in range(n - 1):
		var laenge: float = p[i].distance_to(p[i + 1])
		if ziel <= vorher + laenge or i == n - 2:
			var x: float = (ziel - vorher) / maxf(laenge, 0.000001)
			var ma: Vector3 = (p[i + 1] - p[i]) * 0.85
			var mb: Vector3 = ma

			if i > 0:
				ma = _tangente(p[i - 1], p[i], p[i + 1])
			if i < n - 2:
				mb = _tangente(p[i], p[i + 1], p[i + 2])

			return _hermite(p[i], p[i + 1], ma, mb, x)

		vorher += laenge

	return p[n - 1]


func _pfotenbasis(zehen: Vector3, sohle: Vector3) -> Basis:
	var z: Vector3 = -zehen.normalized()
	var y: Vector3 = -sohle.normalized()
	var x: Vector3 = y.cross(z)
	if x.length_squared() < 0.00001:
		x = Vector3.UP.cross(z)
	if x.length_squared() < 0.00001:
		x = Vector3.RIGHT.cross(z)
	x = x.normalized()
	y = z.cross(x).normalized()
	return Basis(x, y, z).orthonormalized()


func _weich_begrenzen(
	x: float,
	unten: float,
	oben: float,
	rand: float
) -> float:
	var r: float = minf(rand, (oben - unten) * 0.45)
	if x < unten + r:
		var a: float = clampf((x - unten + r) / (2.0 * r), 0.0, 1.0)
		return unten + r * a * a
	if x > oben - r:
		var b: float = clampf((oben + r - x) / (2.0 * r), 0.0, 1.0)
		return oben - r * b * b
	return x


func _armraum(p: Vector3, schulter: Vector3) -> Vector3:
	var delta: Vector3 = p - schulter
	var l: float = delta.length()
	if l < 0.000001:
		return schulter + Vector3.LEFT * _arm * 0.35
	var sicher: float = _weich_begrenzen(
		l, _arm * 0.346, _arm * _reichweite, _arm * 0.015
	)
	return schulter + delta * (sicher / l)


func _kopf_frei(p: Vector3) -> Vector3:
	var delta: Vector3 = p - _kopf
	var r: float = _kopf_r + 0.024
	var l: float = delta.length()
	if l >= r + 0.010:
		return p
	if l < 0.000001:
		return _kopf + Vector3.LEFT * r
	var ziel: float = _weich_begrenzen(l, r, r + 1.0, 0.010)
	return _kopf + delta * (ziel / l)


func _sack_frei(
	p: Vector3,
	sack: Transform3D,
	m: Vector3,
	tiefe: float,
	seite: float
) -> Vector3:
	var q: Vector3 = sack.affine_inverse() * p
	var boden: float = -_hoehe * 0.5
	var vorne: float = -m.z * 0.5
	var links: float = -m.x * 0.5
	var oben: float = boden + m.y
	var rand: float = 0.004

	if (
		q.x > links - rand
		and q.x < -links + rand
		and q.y > boden - rand
		and q.y < oben + rand
		and q.z > vorne + tiefe - rand
		and q.z < -vorne + rand
	):
		if seite > 0.5 and q.z > vorne + tiefe + 0.025:
			q.x = links - rand
		else:
			q.z = vorne + tiefe - rand

	return sack * q


func _sicher(
	p: Vector3,
	schulter: Vector3,
	sack: Transform3D,
	m: Vector3,
	tiefe: float,
	seite: float
) -> Vector3:
	var q: Vector3 = p

	for i in range(4):
		q = _armraum(q, schulter)
		q = _kopf_frei(q)
		q = _sack_frei(q, sack, m, tiefe, seite)

		var radius: float = _brust.size.x * 0.31 + 0.008
		var achse: Vector3 = Vector3(
			0.0, 0.0, clampf(q.z, _brust.position.z, _brust.end.z)
		)
		var differenz: Vector3 = q - achse
		if differenz.length_squared() < radius * radius:
			if differenz.length_squared() < 0.000001:
				differenz = Vector3.LEFT
			q = achse + differenz.normalized() * radius

	return _armraum(q, schulter)


func _segment_abstand(a: Vector3, b: Vector3, p: Vector3) -> float:
	var ab: Vector3 = b - a
	var u: float = clampf(
		(p - a).dot(ab) / maxf(ab.length_squared(), 0.0000001),
		0.0,
		1.0
	)
	return (a + ab * u).distance_to(p)


func _brust_abstand(a: Vector3, b: Vector3) -> float:
	var v: Vector3 = b - a
	var nenner: float = v.x * v.x + v.y * v.y
	var u: float = clampf(
		-(a.x * v.x + a.y * v.y) / maxf(nenner, 0.0000001),
		0.0,
		1.0
	)
	var q: Vector3 = a + v * u
	var z0: float = _brust.position.z
	var z1: float = _brust.end.z

	if q.z >= z0 and q.z <= z1:
		return Vector2(q.x, q.y).length()

	return minf(
		_segment_abstand(a, b, Vector3(0.0, 0.0, z0)),
		_segment_abstand(a, b, Vector3(0.0, 0.0, z1))
	)


func _pol_transport(achse: Vector3, winkel: float) -> Vector3:
	# Stetiger Transport aus der seitlichen Grundstellung.
	var v: Vector3 = Vector3(0.0, sin(winkel), cos(winkel))
	var basis: Vector3 = Vector3.LEFT
	var nenner: float = maxf(1.0 + basis.dot(achse), 0.00001)
	var pol: Vector3 = v - (basis + achse) * (v.dot(achse) / nenner)
	return pol.normalized()


func _ellbogen(
	schulter: Vector3,
	pfote: Vector3,
	heben: float,
	schieben: float
) -> Vector3:
	var v: Vector3 = pfote - schulter
	var l: float = maxf(v.length(), 0.000001)
	var achse: Vector3 = v / l
	var entlang: float = (
		_ober * _ober - _unter * _unter + l * l
	) / (2.0 * l)
	var hoehe: float = sqrt(maxf(_ober * _ober - entlang * entlang, 0.0))
	var mitte: Vector3 = schulter + achse * entlang

	# Eine einzige durchgehende Familie von Ellbogenlagen.
	var winkel: float = lerpf(-0.15, -1.02, heben)
	winkel = lerpf(winkel, -1.39, schieben)

	if _mokka:
		winkel = lerpf(winkel, -2.29, schieben)
	elif _marder:
		winkel += 0.10 * heben * (1.0 - schieben)

	var radius: float = _brust.size.x * 0.31 + 0.012
	var summe: float = 0.0
	var gewicht: float = 0.0

	# Weiche Sicherheitskorrektur ohne Wechsel des Loesungsastes.
	for i in range(-8, 9):
		var abweichung: float = float(i) * 0.115
		var pol: Vector3 = _pol_transport(achse, winkel + abweichung)
		var e: Vector3 = mitte + pol * hoehe
		var frei_brust: float = _brust_abstand(e, pfote) - radius
		var frei_kopf: float = _segment_abstand(e, pfote, _kopf) - _kopf_r - 0.012
		var frei: float = minf(frei_brust, frei_kopf)

		if _marder:
			var tank: Vector3 = Vector3(-0.07, 0.20, -0.14)
			frei = minf(frei, _segment_abstand(e, pfote, tank) - 0.048)

		var luft: float = _von_bis(frei, -0.018, 0.022)
		var aussen: float = _von_bis(_s.x - e.x, -0.035, 0.045)
		var w: float = exp(-abweichung * abweichung * 7.0)
		w *= 0.0001 + luft * luft * (0.25 + 0.75 * aussen)
		summe += abweichung * w
		gewicht += w

	winkel += summe / maxf(gewicht, 0.000001)
	return _pol_transport(achse, winkel)


func _ellbogenpunkt(
	schulter: Vector3,
	pfote: Vector3,
	pol: Vector3
) -> Vector3:
	var v: Vector3 = pfote - schulter
	var l: float = maxf(v.length(), 0.000001)
	var achse: Vector3 = v / l
	var entlang: float = (
		_ober * _ober - _unter * _unter + l * l
	) / (2.0 * l)
	var hoehe: float = sqrt(maxf(_ober * _ober - entlang * entlang, 0.0))
	var quer: Vector3 = pol - achse * pol.dot(achse)
	return schulter + achse * entlang + quer.normalized() * hoehe


func _schub(u: float) -> float:
	var einfach: float = _fahrt(u, 0.22)
	var doppelt: float = 0.0

	if u < 0.46:
		doppelt = 0.52 * _fahrt(u / 0.46, 0.20)
	elif u < 0.54:
		doppelt = 0.52 - 0.006 * _glocke(u, 0.46, 0.54)
	else:
		doppelt = 0.52 + 0.48 * _fahrt((u - 0.54) / 0.46, 0.20)

	return lerpf(einfach, doppelt, _von_bis(_last, 0.42, 0.85))


func _deckel_auf(t: float, anfang: float, ende: float) -> float:
	var u: float = _phase(t, anfang, ende)
	var wert: float = _winkel * _fahrt(u, 0.23)
	wert += 0.075 * _glocke(u, 0.67, 1.0)
	return wert


func _deckel_zu(t: float, anfang: float, ende: float) -> float:
	var u: float = _phase(t, anfang, ende)
	var wert: float = _winkel * (1.0 - _weich(pow(u, 1.35)))
	wert += 0.115 * _glocke(t, ende, ende + 0.038)
	wert += 0.028 * _glocke(t, ende + 0.038, ende + 0.066)
	return wert


func _schulterpose(t: float) -> Vector3:
	var u: float = clampf(t + 0.03 / _zeit, 0.0, 1.0)
	var sinken: float = 0.0
	var heben: float = 0.0
	var erreichen: float = 0.0
	var nachgeben: float = 0.0

	if _raus:
		heben = _von_bis(u, 0.015, 0.28) * (1.0 - _von_bis(u, 0.63, 0.97))
		erreichen = _von_bis(u, 0.20, 0.38) * (1.0 - _von_bis(u, 0.47, 0.73))
		nachgeben = _glocke(u, 0.40, 0.56)
		sinken = _glocke(u, 0.83, 1.0) * 0.35
	else:
		sinken = _glocke(u, 0.0, 0.14)
		heben = _von_bis(u, 0.045, 0.32) * (1.0 - _von_bis(u, 0.69, 0.98))
		erreichen = _von_bis(u, 0.26, 0.47) * (1.0 - _von_bis(u, 0.54, 0.74))
		nachgeben = _glocke(u, 0.44, 0.59)

	var versatz: Vector3 = Vector3(-0.21, 0.79, -0.37) * heben
	versatz += Vector3(-0.09, -0.45, 0.20) * sinken
	versatz += Vector3(0.12, -0.08, 0.39) * erreichen
	versatz += Vector3(0.0, -0.15, 0.12) * nachgeben * (0.5 + _last * 0.5)

	if _mokka:
		versatz += Vector3(-0.08, 0.05, 0.79) * erreichen

	var ein: float = _von_bis(t, 0.0, 0.050)
	var aus: float = 1.0 - _von_bis(t, 0.93, 1.0)
	return versatz.limit_length(1.0) * _hub * ein * aus


func _aussenbogen(
	start: Vector3,
	ziel: Vector3,
	u: float,
	rueckweg: bool
) -> Vector3:
	var richtung: float = 1.0 if rueckweg else 0.0
	var links: float = minf(_brust.position.x, _s.x)
	var aussen: float = minf(
		_s.x - _arm * 0.413,
		links - _arm * 0.145
	)
	var kopfseite: float = minf(
		aussen,
		_kopf.x - _kopf_r - 0.043
	)
	var frei: Vector3 = Vector3(
		kopfseite,
		_s.y - _arm * lerpf(0.15, 0.095, richtung),
		lerpf(start.z, _s.z, 0.51)
	)
	var fuehren: Vector3 = Vector3(
		aussen - _arm * 0.025,
		_s.y + _arm * 0.17,
		_s.z - _arm * 0.13
	)
	var heben: Vector3 = Vector3(
		lerpf(aussen, ziel.x, 0.27),
		lerpf(_s.y, ziel.y, 0.84),
		lerpf(_s.z, ziel.z, 0.50)
	)

	if _marder:
		fuehren.z -= _arm * 0.055
		heben.x = minf(heben.x, _brust.position.x - _arm * 0.095)
		heben.y += _arm * 0.025
	elif _mokka:
		frei.x = minf(frei.x, _brust.position.x - _arm * 0.14)
		fuehren.x = minf(fuehren.x, _brust.position.x - _arm * 0.155)
		heben.x = _brust.position.x - _arm * 0.105
		heben.y = lerpf(_s.y, ziel.y, 0.88)
		heben.z = lerpf(_s.z, ziel.z, 0.55)
	else:
		frei.z -= _arm * 0.035
		heben.x = minf(heben.x, _brust.position.x - _arm * 0.115)

	var punkte: Array[Vector3] = [start, frei, fuehren, heben, ziel]
	return _kurve(punkte, _fahrt(u, 0.17))


func _geometrie(sack: Transform3D, sack_mass: Vector3) -> Dictionary:
	var tasche: Transform3D = sack
	tasche.basis = tasche.basis.orthonormalized()
	var sb: Basis = tasche.basis
	var m: Vector3 = sack_mass.abs()

	var boden: float = -_hoehe * 0.5
	var vorne: float = -m.z * 0.5
	var scharnier: float = boden + m.y
	var links: float = -m.x * 0.5
	var fach_y: float = boden + m.y * 0.48

	if _dicke + 0.012 < m.y:
		fach_y = clampf(
			fach_y,
			boden + _dicke * 0.5 + 0.005,
			scharnier - _dicke * 0.5 - 0.007
		)

	var fach_x: float = -maxf(0.0, (m.x - _breite) * 0.31)
	if _mokka:
		fach_x = -maxf(0.0, (m.x - _breite) * 0.46)

	var fach: Vector3 = Vector3(fach_x, fach_y, vorne)
	var offen: Vector3 = tasche * fach
	var flach: Basis = (sb * _flach).orthonormalized()
	var griff_versatz: Vector3 = flach * _griff_lokal.origin
	var griff_flach: Basis = (flach * _griff_lokal.basis).orthonormalized()

	var grenze: float = -0.010 if _laenge > m.z else 0.0
	var innen_z: float = vorne + _laenge * 0.5 + grenze + 0.003
	var innen: Vector3 = tasche * Vector3(fach_x, fach_y, innen_z)

	var luft: float = 0.018 + 0.012 * _last
	var ansetzen_lokal: Vector3 = Vector3(
		fach_x,
		fach_y,
		vorne - _laenge * 0.5 - luft
	)

	if _marder:
		ansetzen_lokal.x -= 0.032

	if _mokka:
		ansetzen_lokal.x = minf(
			fach_x,
			links - _breite * 0.24 - 0.012
		)
		ansetzen_lokal.z += minf(_laenge * 0.28, 0.055)

	var ansetzen_teil: Vector3 = tasche * ansetzen_lokal
	var ansetzen: Vector3 = ansetzen_teil + griff_versatz

	var kontakt_x: float = links * 0.73
	if _marder:
		kontakt_x = links * 0.92
	if _mokka:
		kontakt_x = links - 0.016

	var kontakt_y: float = boden + m.y * 0.45
	var kontakt_z: float = vorne - _zehen * 0.57
	if _mokka:
		kontakt_z = vorne - _zehen * 0.38

	var kontakt: Vector3 = tasche * Vector3(
		kontakt_x, kontakt_y, kontakt_z
	)
	var greifen: Vector3 = tasche * Vector3(
		kontakt_x,
		kontakt_y,
		vorne + (0.010 if _mokka else 0.030)
	)

	var frei_lokal: Vector3 = Vector3(
		links - _arm * 0.117,
		boden + m.y * 0.40,
		vorne - _arm * 0.135
	)

	if _mokka:
		frei_lokal.x = minf(frei_lokal.x, _brust.position.x - 0.022)
		frei_lokal.z = vorne - _arm * 0.105

	var frei: Vector3 = tasche * frei_lokal
	var klaps: Vector3 = tasche * Vector3(
		kontakt_x,
		boden + m.y * 0.49,
		vorne - 0.022
	)
	var holen: Vector3 = tasche * Vector3(
		lerpf(kontakt_x, links, 0.74) - _arm * 0.028,
		boden + m.y * 0.49,
		vorne - 0.022 - _arm * 0.067
	)

	var drueck_b: Basis = (
		sb * _pfotenbasis(Vector3(0.18, 0.0, 1.0), Vector3.DOWN)
	).orthonormalized()
	var klaps_b: Basis = (
		sb * _pfotenbasis(Vector3(0.70, -0.71, 0.0), Vector3.BACK)
	).orthonormalized()

	# Die Sohle darf sich um ihre Normale drehen.
	var klaps_alt: Basis = (
		sb * _pfotenbasis(Vector3(-0.70, -0.71, 0.0), Vector3.BACK)
	).orthonormalized()

	var kosten_a: float = (
		_drehwinkel(griff_flach, klaps_b)
		+ _drehwinkel(klaps_b, _griff_b)
	)
	var kosten_b: float = (
		_drehwinkel(griff_flach, klaps_alt)
		+ _drehwinkel(klaps_alt, _griff_b)
	)
	if kosten_b < kosten_a:
		klaps_b = klaps_alt

	var antizipation: Vector3 = _griff + Vector3(
		-_arm * 0.022,
		-_arm * (0.035 + 0.020 * _last),
		_arm * (0.034 + 0.015 * _last)
	)

	var ruhe: Vector3 = _halt + (_griff - _start.origin)
	if _raus:
		ruhe = _halt + _start.basis * _griff_lokal.origin

	return {
		"sack": tasche,
		"m": m,
		"sb": sb,
		"vorne": vorne,
		"fach_x": fach_x,
		"fach_y": fach_y,
		"offen": offen,
		"flach": flach,
		"griff_versatz": griff_versatz,
		"griff_flach": griff_flach,
		"grenze": grenze,
		"innen_z": innen_z,
		"innen": innen,
		"ansetzen_lokal": ansetzen_lokal,
		"ansetzen": ansetzen,
		"kontakt_x": kontakt_x,
		"kontakt_y": kontakt_y,
		"kontakt": kontakt,
		"greifen": greifen,
		"frei": frei,
		"klaps": klaps,
		"holen": holen,
		"drueck_b": drueck_b,
		"klaps_b": klaps_b,
		"antizipation": antizipation,
		"ruhe": ruhe
	}


func _pose(t: float, geo: Dictionary) -> Dictionary:
	var tasche: Transform3D = geo["sack"]
	var m: Vector3 = geo["m"]
	var sb: Basis = geo["sb"]
	var vorne: float = geo["vorne"]
	var fach_x: float = geo["fach_x"]
	var fach_y: float = geo["fach_y"]
	var offen: Vector3 = geo["offen"]
	var flach: Basis = geo["flach"]
	var griff_versatz: Vector3 = geo["griff_versatz"]
	var griff_flach: Basis = geo["griff_flach"]
	var grenze: float = geo["grenze"]
	var innen_z: float = geo["innen_z"]
	var innen: Vector3 = geo["innen"]
	var ansetzen_lokal: Vector3 = geo["ansetzen_lokal"]
	var ansetzen: Vector3 = geo["ansetzen"]
	var kontakt_x: float = geo["kontakt_x"]
	var kontakt_y: float = geo["kontakt_y"]
	var kontakt: Vector3 = geo["kontakt"]
	var greifen: Vector3 = geo["greifen"]
	var frei: Vector3 = geo["frei"]
	var klaps: Vector3 = geo["klaps"]
	var holen: Vector3 = geo["holen"]
	var drueck_b: Basis = geo["drueck_b"]
	var klaps_b: Basis = geo["klaps_b"]
	var antizipation: Vector3 = geo["antizipation"]
	var ruhe: Vector3 = geo["ruhe"]

	var schulter: Vector3 = _schulterpose(t)
	var gelenk: Vector3 = _s + schulter
	var pfote: Vector3 = _griff
	var pfote_b: Basis = _griff_b
	var teil: Transform3D = _start
	var greift: bool = not _raus
	var drin: bool = _raus
	var deckel: float = 0.0
	var druck: float = 0.0
	var w: float = 1.0
	var heben: float = 0.0
	var schieben: float = 0.0
	var tiefe: float = 0.0
	var seite: float = 0.0
	var starr: float = 0.0
	var blick: Vector3 = _start.origin
	var blick_w: float = 0.0
	var schwer: float = _von_bis(_last, 0.42, 0.85)

	if not _raus:
		var a: float = 0.065
		var b: float = 0.350
		var c: float = 0.395
		var e: float = 0.555
		var f: float = 0.620
		var g: float = 0.670
		var h: float = 0.725 + 0.014 * schwer

		var ausrichten: float = _von_bis(t, a, c)
		var korrektur: float = _glocke(t, b - 0.072, c)
		var korr_b: Basis = Basis(sb.y, -0.075 * korrektur)
		var vor_b: Basis = (
			Basis(Vector3.RIGHT, -0.060) * _start.basis
		).orthonormalized()
		var trag_b: Basis = _drehen(vor_b, flach, ausrichten)
		trag_b = (korr_b * trag_b).orthonormalized()

		heben = (
			_von_bis(t + 0.022, a, b)
			* (1.0 - _von_bis(t, h, 0.985))
		)
		schieben = (
			_von_bis(t, b - 0.105, c)
			* (1.0 - _von_bis(t, e, h + 0.040))
		)
		seite = 1.0 - _von_bis(t, b - 0.060, c)
		seite = maxf(seite, _von_bis(t, e, f))

		if t < a:
			var u: float = _von_bis(t, 0.0, a)
			pfote = _griff.lerp(antizipation, u)
			trag_b = _drehen(_start.basis, vor_b, u)
			pfote_b = (trag_b * _griff_lokal.basis).orthonormalized()
			teil.basis = trag_b
			starr = 1.0

		elif t < b:
			var u: float = _phase(t, a, b)
			var ziel: Vector3 = ansetzen + sb * Vector3(
				-0.010, 0.005, -0.006
			)
			pfote = _aussenbogen(antizipation, ziel, u, false)
			pfote_b = (trag_b * _griff_lokal.basis).orthonormalized()
			teil.basis = trag_b
			starr = 1.0

		elif t < c:
			var u: float = _von_bis(t, b, c)
			pfote = ansetzen + sb * Vector3(
				-0.010, 0.005, -0.006
			) * (1.0 - u)
			pfote += sb * Vector3.LEFT * 0.002 * _glocke(t, b, c)
			pfote_b = (trag_b * _griff_lokal.basis).orthonormalized()
			teil.basis = trag_b
			starr = 1.0

		elif t < e:
			var u: float = _phase(t, c, e)
			var vortrieb: float = _schub(u)
			var wechsel: float = _von_bis(u, 0.075, 0.83)

			if _mokka:
				wechsel = _von_bis(u, 0.035, 0.72)

			var teil_lokal: Vector3 = ansetzen_lokal.lerp(
				Vector3(fach_x, fach_y, innen_z), vortrieb
			)

			if _mokka:
				teil_lokal.x = lerpf(
					ansetzen_lokal.x,
					fach_x,
					_von_bis(vortrieb, 0.02, 0.76)
				)
			elif _marder:
				teil_lokal.x = lerpf(
					ansetzen_lokal.x,
					fach_x,
					_von_bis(vortrieb, 0.0, 0.58)
				)

			teil = Transform3D(flach, tasche * teil_lokal)
			var tragen: Vector3 = teil.origin + griff_versatz
			var schubpunkt: Vector3 = tasche * Vector3(
				lerpf(ansetzen_lokal.x, kontakt_x, vortrieb),
				kontakt_y,
				teil_lokal.z - _laenge * 0.5 - _zehen * 0.57
			)

			if _mokka:
				schubpunkt = schubpunkt.lerp(kontakt, vortrieb)

			pfote = tragen.lerp(schubpunkt, wechsel)
			pfote = pfote.lerp(kontakt, _von_bis(u, 0.62, 1.0))

			# Erst loslassen, dann den Griff veraendern.
			greift = u < (0.025 if _mokka else 0.055)
			starr = 1.0 - wechsel
			tiefe = 0.040 * _von_bis(u, 0.18, 0.80)

			var kraft: float = _glocke(u, 0.055, 1.0)
			var kraft_zwei: float = (
				0.72 * _glocke(u, 0.01, 0.49)
				+ _glocke(u, 0.49, 1.0)
			)
			druck = lerpf(kraft, kraft_zwei, schwer) * (0.42 + 0.58 * _last)
			druck += 0.17 * _von_bis(u, 0.78, 1.0)
			drin = teil_lokal.z - _laenge * 0.5 >= vorne + grenze

		else:
			teil = Transform3D(flach, innen)
			drin = true
			greift = false

			if t < f:
				var u: float = _phase(t, e, f)
				var fort: Vector3 = kontakt + sb * Vector3(
					-_arm * 0.035, -0.003, -_arm * 0.060
				)
				var punkte: Array[Vector3] = [kontakt, fort, frei]
				pfote = _kurve(punkte, _fahrt(u, 0.20))
				druck = 0.17 * (1.0 - _von_bis(u, 0.0, 0.55))
				tiefe = 0.040 * (1.0 - _von_bis(u, 0.0, 0.35))

			elif t < g:
				var u: float = _von_bis(t, f, g)
				pfote = frei.lerp(holen, u)
				pfote += sb * Vector3.LEFT * _arm * 0.012 * _glocke(t, f, g)

			elif t < h:
				var u: float = _phase(t, g, h)
				var einfach: float = _glocke(u, 0.0, 1.0)
				var doppelt: float = (
					_glocke(u, 0.0, 0.55)
					+ 0.78 * _glocke(u, 0.48, 1.0)
				)
				var klopfen: float = lerpf(einfach, doppelt, schwer)
				pfote = holen.lerp(klaps, klopfen)
				druck = pow(klopfen, 3.0) * (0.50 + 0.45 * _last)

			else:
				var u: float = _phase(t, h, 1.0)
				pfote = _aussenbogen(ruhe, holen, 1.0 - u, true)

		# Drehung ueber Schub und Rueckzug verteilen.
		if t >= c:
			var start_drehung: float = c + 0.012
			var drehung: float = _fahrt(
				_phase(t, start_drehung, g), 0.16
			)
			var zwischen: Basis = _drehen(griff_flach, klaps_b, drehung)
			var naehe: float = _glocke(t, start_drehung, g)
			var lenkung: float = 0.18 * naehe
			pfote_b = _drehen(zwischen, drueck_b, lenkung)

			if t >= g:
				pfote_b = klaps_b
			if t >= h:
				pfote_b = _drehen(
					klaps_b,
					_griff_b,
					_fahrt(_phase(t, h, 1.0), 0.18)
				)

		if t < f:
			deckel = _deckel_auf(t, 0.008, 0.190)
		else:
			deckel = _deckel_zu(t, f, g)

		if t >= g and t < h:
			var u: float = _phase(t, g, h)
			var feder: float = _glocke(u, 0.51, 0.95)
			var feder_zwei: float = (
				_glocke(u, 0.28, 0.51)
				+ 0.75 * _glocke(u, 0.75, 1.0)
			)
			deckel += 0.085 * lerpf(feder, feder_zwei, schwer)

		w = 1.0 - _von_bis(t, h + 0.045, 1.0)

		var kopfzeit: float = t + 0.06 / _zeit
		var folgen: float = _von_bis(kopfzeit, a, b)
		var wegsehen: float = _von_bis(kopfzeit, f, 0.985)
		var schulterblick: Vector3 = _hals + Vector3(
			-_arm * 0.57, _arm * 0.31, _arm * 0.16
		)
		blick = _start.origin.lerp(schulterblick, folgen)
		blick = blick.lerp(offen, 0.37 * _von_bis(kopfzeit, b, e))
		blick = blick.lerp(_kopf + Vector3.FORWARD * _arm, wegsehen)
		blick_w = (
			_von_bis(t, 0.0, 0.095)
			* (1.0 - _von_bis(t, 0.705, 1.0))
			* 0.86
		)

	else:
		var a: float = 0.045
		var b: float = 0.305
		var c: float = 0.385
		var e: float = 0.445
		var f: float = 0.625
		var g: float = 0.950

		heben = (
			_von_bis(t, 0.0, b)
			* (1.0 - _von_bis(t, f, 1.0))
		)
		schieben = (
			_von_bis(t, 0.155, c)
			* (1.0 - _von_bis(t, e, f + 0.070))
		)
		seite = 1.0 - _von_bis(t, b - 0.06, c)
		seite = maxf(seite, _von_bis(t, f, f + 0.08))

		var vorgriff: Vector3 = kontakt + sb * Vector3(
			-_arm * 0.060, 0.002, -_arm * 0.065
		)
		var leer_start: Vector3 = _griff + Vector3(
			-_arm * 0.027, -_arm * 0.020, _arm * 0.016
		)

		teil = Transform3D(flach, innen)
		drin = true
		greift = false

		# Schon im Anflug in die spaetere Griffhaltung drehen.
		var eindrehen: float = _fahrt(_phase(t, 0.005, c + 0.018), 0.20)
		pfote_b = _drehen(_griff_b, griff_flach, eindrehen)

		if t < a:
			var u: float = _von_bis(t, 0.0, a)
			pfote = _griff.lerp(leer_start, u)

		elif t < b:
			var u: float = _phase(t, a, b)
			pfote = _aussenbogen(leer_start, vorgriff, u, false)

		elif t < c:
			var u: float = _phase(t, b, c)
			pfote = vorgriff.lerp(greifen, _fahrt(u, 0.22))
			tiefe = 0.040 * _von_bis(u, 0.0, 0.65)
			druck = 0.23 * _von_bis(u, 0.25, 1.0)

		elif t < e:
			var u: float = _phase(t, c, e)
			var tasten: float = _glocke(u, 0.0, 1.0)
			pfote = greifen + sb * Vector3(
				-0.006 * tasten,
				-0.005 * tasten,
				0.003 * tasten
			)
			greift = u >= 0.52
			tiefe = 0.040
			druck = 0.23 + 0.17 * tasten

		elif t < f:
			var u: float = _phase(t, e, f)
			var ziehen: float = _fahrt(u, 0.19)
			var teil_lokal: Vector3 = Vector3(
				fach_x, fach_y, innen_z
			).lerp(ansetzen_lokal, ziehen)

			if _mokka:
				teil_lokal.x = lerpf(
					fach_x,
					ansetzen_lokal.x,
					_von_bis(ziehen, 0.24, 0.98)
				)
			elif _marder:
				teil_lokal.x = lerpf(
					fach_x,
					ansetzen_lokal.x,
					_von_bis(ziehen, 0.42, 1.0)
				)

			teil = Transform3D(flach, tasche * teil_lokal)
			var am_teil: Vector3 = teil.origin + griff_versatz
			var heraus: Vector3 = greifen.lerp(ansetzen, ziehen)
			var umfassen: float = _von_bis(u, 0.0, 0.66)
			pfote = heraus.lerp(am_teil, umfassen)
			pfote_b = griff_flach
			greift = true
			starr = umfassen
			tiefe = 0.040 * (1.0 - _von_bis(u, 0.0, 0.46))
			druck = 0.23 * (1.0 - _von_bis(u, 0.0, 0.40))
			drin = teil_lokal.z - _laenge * 0.5 >= vorne + grenze

		elif t < g:
			var u: float = _phase(t, f, g)
			var nachlauf: float = _fahrt(u, 0.20)
			var trag_b: Basis = _drehen(flach, _start.basis, nachlauf)
			var abfangen: Vector3 = ruhe + Vector3(
				-_arm * 0.014, -_arm * 0.018, -_arm * 0.014
			)
			pfote = _aussenbogen(abfangen, ansetzen, 1.0 - u, true)
			pfote_b = (trag_b * _griff_lokal.basis).orthonormalized()
			teil.basis = trag_b
			greift = true
			drin = false
			starr = 1.0

		else:
			var u: float = _von_bis(t, g, 1.0)
			var abfangen: Vector3 = ruhe + Vector3(
				-_arm * 0.014, -_arm * 0.018, -_arm * 0.014
			)
			pfote = abfangen.lerp(ruhe, u)
			pfote_b = (_start.basis * _griff_lokal.basis).orthonormalized()
			teil.basis = _start.basis
			greift = true
			drin = false
			starr = 1.0

		# Das unsichtbare Teil waehrend des Anflugs einordnen.
		if t < c:
			var einordnen: float = _fahrt(_phase(t, 0.0, c), 0.20)
			teil.origin = _start.origin.lerp(innen, einordnen)
			teil.basis = _drehen(_start.basis, flach, einordnen)

		if t < f + 0.050:
			deckel = _deckel_auf(t, 0.0, 0.175)
		else:
			deckel = _deckel_zu(t, f + 0.050, 0.845)

		var kopfzeit: float = t + 0.06 / _zeit
		var schulterblick: Vector3 = _hals + Vector3(
			-_arm * 0.57, _arm * 0.33, _arm * 0.17
		)
		blick = schulterblick.lerp(
			offen, 0.36 * _von_bis(kopfzeit, a, c)
		)
		blick = blick.lerp(_halt, _von_bis(kopfzeit, e, g))
		blick_w = (
			_von_bis(t, 0.0, 0.095)
			* (1.0 - 0.63 * _von_bis(t, 0.76, 1.0))
			* 0.87
		)
		w = 1.0

	var geplant: Vector3 = pfote
	pfote = _sicher(pfote, gelenk, tasche, m, tiefe, seite)

	if starr > 0.0:
		var fest: Vector3 = pfote - teil.basis * _griff_lokal.origin
		if starr >= 0.99999:
			teil.origin = fest
		else:
			teil.origin += (pfote - geplant) * starr

	if not _raus and t >= 0.395 and t < 0.555:
		var lokal: Transform3D = tasche.affine_inverse() * teil
		var box: Vector3 = _ausdehnung(lokal.basis, _mass)
		drin = lokal.origin.z - box.z * 0.5 >= vorne + grenze

	if _raus and t >= 0.445 and t < 0.625:
		var lokal: Transform3D = tasche.affine_inverse() * teil
		var box: Vector3 = _ausdehnung(lokal.basis, _mass)
		drin = lokal.origin.z - box.z * 0.5 >= vorne + grenze

	if t <= 0.0:
		pfote = _griff
		pfote_b = _griff_b
		teil = _start
		schulter = Vector3.ZERO
		gelenk = _s
		drin = _raus
		greift = not _raus
		deckel = 0.0
		druck = 0.0
		blick_w = 0.0

	if t >= 1.0:
		schulter = Vector3.ZERO
		gelenk = _s
		deckel = 0.0
		druck = 0.0

		if _raus:
			teil = Transform3D(_start.basis, _halt)
			pfote = teil * _griff_lokal.origin
			pfote_b = (teil.basis * _griff_lokal.basis).orthonormalized()
			greift = true
			drin = false
			w = 1.0
		else:
			greift = false
			drin = true
			w = 0.0
			blick_w = 0.0

	var ellbogen: Vector3 = _ellbogen(gelenk, pfote, heben, schieben)

	return {
		"pfote": pfote,
		"pfote_b": pfote_b.orthonormalized(),
		"greift": greift,
		"ellbogen": ellbogen,
		"schulter": schulter,
		"teil": Transform3D(teil.basis.orthonormalized(), teil.origin),
		"drin": drin,
		"deckel": maxf(deckel, 0.0),
		"blick": blick,
		"blick_w": clampf(blick_w, 0.0, 1.0),
		"druck": clampf(druck, 0.0, 1.0),
		"w": clampf(w, 0.0, 1.0)
	}


func _zeitbedarf(a: Dictionary, b: Dictionary, du: float) -> float:
	var pa: Vector3 = a["pfote"]
	var pb: Vector3 = b["pfote"]
	var ba: Basis = a["pfote_b"]
	var bb: Basis = b["pfote_b"]
	var ta: Transform3D = a["teil"]
	var tb: Transform3D = b["teil"]
	var sa: Vector3 = a["schulter"]
	var sb: Vector3 = b["schulter"]
	var pola: Vector3 = a["ellbogen"]
	var polb: Vector3 = b["ellbogen"]

	var ea: Vector3 = _ellbogenpunkt(_s + sa, pa, pola)
	var eb: Vector3 = _ellbogenpunkt(_s + sb, pb, polb)

	var handzeit: float = pa.distance_to(pb) / (_arm * 5.38)
	var teilzeit: float = ta.origin.distance_to(tb.origin) / (_arm * 5.38)
	var drehzeit: float = _drehwinkel(ba, bb) / 17.8
	var armzeit: float = ea.distance_to(eb) / (_arm * 7.05)

	var bedarf: float = maxf(handzeit, teilzeit)
	bedarf = maxf(bedarf, drehzeit)
	bedarf = maxf(bedarf, armzeit)

	# Kleine Pausen und die Deckelbewegung lesbar halten.
	return maxf(bedarf, du * _zeit * 0.30)


func _zeitplan(geo: Dictionary) -> void:
	# Gemeinsame Zeitachse fuer Pfote, Teil und Ellbogen. Einmal zu Beginn mit dem Sack, wie er da haengt:
	# in jedem Bild kostete das 13 ms, und die Zeit wuerde mit dem Sack mitschwanken.
	var schritte: int = SCHRITTE
	var du: float = 1.0 / float(schritte)
	var kosten: PackedFloat64Array = PackedFloat64Array()
	kosten.resize(schritte)

	var vorher: Dictionary = _pose(0.0, geo)

	for i in range(schritte):
		var u: float = float(i + 1) * du
		var aktuell: Dictionary = _pose(u, geo)
		kosten[i] = _zeitbedarf(vorher, aktuell, du)
		vorher = aktuell

	# Spitzen verbreitern, damit die Beschleunigung ruhig bleibt.
	var glatt: PackedFloat64Array = PackedFloat64Array()
	glatt.resize(schritte)
	var summe: float = 0.0

	for i in range(schritte):
		var k: float = kosten[i]
		var links: float = kosten[maxi(i - 1, 0)]
		var rechts: float = kosten[mini(i + 1, schritte - 1)]
		var links2: float = kosten[maxi(i - 2, 0)]
		var rechts2: float = kosten[mini(i + 2, schritte - 1)]

		var mittel: float = (
			0.46 * k
			+ 0.21 * (links + rechts)
			+ 0.06 * (links2 + rechts2)
		)
		glatt[i] = maxf(k, mittel)
		summe += glatt[i]

	_glatt = glatt
	_frei = maxf(_zeit - summe, 0.0)
	_gesamt = summe + _frei


func _zeitkurve(t: float) -> float:
	if t <= 0.0 or t >= 1.0:
		return t

	var schritte: int = SCHRITTE
	var du: float = 1.0 / float(schritte)
	var glatt: PackedFloat64Array = _glatt
	var frei: float = _frei
	var ziel: float = t * _gesamt
	var bisher: float = 0.0

	for i in range(schritte):
		var breite: float = glatt[i] + frei * du
		if ziel <= bisher + breite or i == schritte - 1:
			var x: float = clampf(
				(ziel - bisher) / maxf(breite, 0.0000001),
				0.0,
				1.0
			)

			var links: float = glatt[maxi(i - 1, 0)] + frei * du
			var rechts: float = glatt[mini(i + 1, schritte - 1)] + frei * du

			var m0: float = 2.0 * breite / maxf(links + breite, 0.0000001)
			var m1: float = 2.0 * breite / maxf(rechts + breite, 0.0000001)
			m0 = clampf(m0, 0.55, 1.18)
			m1 = clampf(m1, 0.55, 1.18)

			var x2: float = x * x
			var x3: float = x2 * x
			var lokal: float = (
				(-2.0 * x3 + 3.0 * x2)
				+ (x3 - 2.0 * x2 + x) * m0
				+ (x3 - x2) * m1
			)

			return clampf((float(i) + lokal) * du, 0.0, 1.0)

		bisher += breite

	return 1.0


func stand(t: float, sack: Transform3D, sack_mass: Vector3) -> Dictionary:
	t = clampf(t, 0.0, 1.0)
	var geo: Dictionary = _geometrie(sack, sack_mass)
	if _glatt.is_empty():
		_zeitplan(geo)
	var u: float = _zeitkurve(t)
	return _pose(u, geo)


## Handgelenk und Ellbogen ziehen eine Spur nach: nimmt die letzten kurzen Rucke beim Umgreifen
static func nachziehen(alt: Dictionary, neu: Dictionary, dt: float) -> void:
	if alt.is_empty():
		return
	var f: float = 1.0 - exp(-32.0 * dt)
	var b: Basis = alt["pfote_b"]
	neu["pfote_b"] = b.slerp(neu["pfote_b"], f).orthonormalized()
	var e: Vector3 = alt["ellbogen"]
	neu["ellbogen"] = e.lerp(neu["ellbogen"], f).normalized()
