extends RefCounted

## Nachtschwalbe
## Ziviler Flugfluegel mit zwei Suiten und einem durchgehenden Mittelgang.
## Alle Masse in Metern. Bug -Z, Steuerbord +X, oben +Y.

const H := 3.40
const UNTEN := 0.62
const OBEN := 2.62
const T := 0.46

const BUG := -13.65
const BUGHALB := 3.65
const SCHULTER := -7.85
const HALB := 5.46

const EIN_V := -7.63
const EIN_H := -5.86
const FLUEGEL_V := -5.60

const SUITE_V := -1.65
const SUITE_H := 4.25
const HECK := 9.35

const GANG := 1.05
const TRENN := 0.16
const SCHOTT := 0.18

const TUER_V := -1.29
const TUER_H := -0.07
const GLAS_V := 0.07
const GLAS_H := 3.07

const WEISS := Color("e5e5e0")
const ELFEN := Color("ddd9cc")
const PORZELLAN := Color("cacfd1")
const SILBER := Color("a6b0b6")
const TITAN := Color("697681")
const NACHT := Color("293745")
const KIEL := Color("192632")
const GLASRAND := Color("152631")
const GOLD := Color("bca16b")
const HOLZ := Color("9b7450")
const HOLZHELL := Color("c29c72")
const TEPPICH := Color("586c76")
const STOFF := Color("b6b9b1")
const WARM := Color("ffe6bc")
const KALT := Color("b5e3fa")
const ROT := Color("ee6358")
const GRUEN := Color("62e3bc")

const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const V := Vector3.FORWARD

var _weiss: ShaderMaterial
var _metall: ShaderMaterial
var _innen: ShaderMaterial
var _glas: StandardMaterial3D
var _stil: Neubau.Baustil

var _lampen_ids: Array[String] = []


func bauen(w: Neubau) -> void:
	w.plan.d["titel"] = "Nachtschwalbe"
	w.plan.d["offen"] = true

	_materialien()
	w.stil = _stil
	_weiss = w.glattmaterial(0.85, 0.01, 0.0)
	_metall = w.glattmaterial(0.75, 0.015, 0.0)
	_innen = w.glattmaterial(1.10, 0.0, 0.0)
	_raeume(w)
	_rumpf(w)
	_bug(w)
	_heck(w)
	_flugwerk(w)
	_antriebe(w)
	_leitwerke(w)
	_einstieg(w)
	_schotten(w)
	_cockpit(w)
	_lounge(w)
	_suiten(w)
	_technik(w)
	_aussentechnik(w)
	_licht(w)
	_bordnetz(w)

	w.start = Vector3(0, 1.42, -4.65)


func _materialien() -> void:
	_weiss = Look.variant(0.85, 0.025, 0.0)
	_metall = Look.variant(0.75, 0.035, 0.0)
	_innen = Look.variant(1.10, 0.012, 0.0)

	_glas = StandardMaterial3D.new()
	_glas.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glas.albedo_color = Color(0.23, 0.42, 0.51, 0.19)
	_glas.metallic = 0.12
	_glas.roughness = 0.11
	_glas.cull_mode = BaseMaterial3D.CULL_DISABLED

	_stil = Neubau.Baustil.new()
	_stil.bleche = [
		WEISS, WEISS, PORZELLAN, WEISS,
		ELFEN, WEISS, WEISS, PORZELLAN
	]
	_stil.innen = [
		ELFEN, Color("e8e4da"), Color("dcded8"),
		Color("e4e0d4")
	]
	_stil.boden = Color("a49b88")
	_stil.decke = Color("e5e3db")
	_stil.spant = TITAN
	_stil.kante = NACHT
	_stil.akzent = GOLD
	_stil.licht = WARM
	_stil.raster = Vector2(1.85, 1.05)
	_stil.innenraster = Vector2(1.30, 1.12)
	_stil.bodenraster = Vector2(1.20, 1.20)
	_stil.spantbreite = 0.135
	_stil.kante_breite = 0.09
	_stil.fase = 0.006
	_stil.innenfase = 0.004
	_stil.rost_jedes = 0
	_stil.lack = false
	_stil.tex_scale = 1.0
	_stil.grime = 0.0
	_stil.wear = 0.0
	_stil.glatt = true


func _box(a: Vector3, b: Vector3) -> AABB:
	return AABB(a, Vector3.ZERO).expand(b)


func _m(id: String) -> AABB:
	var mesh := load("res://assets/meshes/%s.res" % id) as Mesh
	return mesh.get_aabb()


func _teil(
	w: Neubau, id: String,
	a: Vector3, b: Vector3,
	c: Color, raum := "#haut",
	fase := 0.006
) -> void:
	var mat := _weiss if raum == "#haut" else _innen
	w.block(id, _box(a, b), c, raum, fase, false, id, mat)


func _modell(
	w: Neubau, id: String, modell: String,
	mitte: Vector3, rot: Basis, raum: String,
	scl := Vector3.ONE
) -> AABB:
	var lokal := _m(modell)
	var basis := rot * Basis.from_scale(scl)
	var ort := mitte - basis * lokal.get_center()
	var xf := Transform3D(rot, ort)

	w.modell_an(
		id, modell, xf, raum,
		_weiss if raum == "#haut" else _innen,
		scl
	)
	return Transform3D(basis, ort) * lokal


func _bodenmodell(
	w: Neubau, id: String, modell: String,
	x: float, z: float, winkel: float,
	raum: String, boden := 0.0
) -> AABB:
	var r := Basis(Y, deg_to_rad(winkel))
	var b := Transform3D(r, Vector3.ZERO) * _m(modell)
	return _modell(
		w, id, modell,
		Vector3(x, boden + b.size.y * 0.5, z),
		r, raum
	)


func _vier(
	a: Vector3, b: Vector3,
	c: Vector3, d: Vector3
) -> PackedVector3Array:
	return PackedVector3Array([a, b, c, d])


func _raeume(w: Neubau) -> void:
	w._cell(
		"cockpit",
		Vector3(-BUGHALB, 0, BUG),
		Vector3(BUGHALB, H, SCHULTER),
		"luxus"
	)
	w._cell(
		"lounge",
		Vector3(-HALB, 0, SCHULTER),
		Vector3(HALB, H, SUITE_V),
		"luxus"
	)
	w._cell(
		"gang",
		Vector3(-GANG, 0, SUITE_V),
		Vector3(GANG, H, SUITE_H),
		"luxus"
	)
	w._cell(
		"suite_bb",
		Vector3(-HALB, 0, SUITE_V + SCHOTT),
		Vector3(-GANG - TRENN, H, SUITE_H - SCHOTT),
		"luxus"
	)
	w._cell(
		"suite_sb",
		Vector3(GANG + TRENN, 0, SUITE_V + SCHOTT),
		Vector3(HALB, H, SUITE_H - SCHOTT),
		"luxus"
	)
	w._cell(
		"technik",
		Vector3(-HALB, 0, SUITE_H),
		Vector3(HALB, H, HECK),
		"luxus"
	)

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var x0 := minf(s * GANG, s * (GANG + TRENN))
		var x1 := maxf(s * GANG, s * (GANG + TRENN))
		w._cell(
			"tuer_" + suffix,
			Vector3(x0, 0, TUER_V),
			Vector3(x1, 2.40, TUER_H),
			"tuer"
		)

	w._cell(
		"einstieg",
		Vector3(HALB, UNTEN, EIN_V),
		Vector3(HALB + T, OBEN, EIN_H),
		"tuer", X
	)

	w._cell(
		"b_f_front",
		Vector3(-3.01, 0.83, BUG - 0.35),
		Vector3(3.01, 2.58, BUG),
		"tuer", V
	)

	var namen_raeume: Dictionary = {
		"cockpit": "Panoramacockpit",
		"lounge": "Lounge",
		"gang": "Mittelgang",
		"suite_bb": "Suite Backbord",
		"suite_sb": "Suite Steuerbord",
		"technik": "Lebenserhaltung"
	}

	var liste: Array = w.plan.d.raeume

	for id: String in namen_raeume:
		var b: AABB = w.rooms[id]
		liste.push_back([
			id, String(namen_raeume[id]),
			b.position.x, b.position.y, -b.end.z,
			b.end.x, b.end.y, -b.position.z,
			"luxus"
		])

	var e: AABB = w.rooms["einstieg"]
	var oeffnungen: Array = w.plan.d.oeffnungen
	oeffnungen.push_back([
		"einstieg",
		e.position.x, e.position.y, -e.end.z,
		e.end.x, e.end.y, -e.position.z,
		"steuerbord"
	])

	var tueren: Array = w.plan.d.tueren
	for seite: String in ["bb", "sb"]:
		var durchgang: AABB = w.rooms["tuer_" + seite]
		tueren.push_back([
			durchgang.position.x,
			durchgang.position.y,
			-durchgang.end.z,
			durchgang.end.x,
			durchgang.end.y,
			-durchgang.position.z
		])


func _ring(z: float, halb: float) -> Neubau.NbRing:
	var r := Neubau.NbRing.new(z, halb, H)
	r.unten = UNTEN
	r.oben = OBEN
	r.fuss = 1.06
	r.dach = 1.18
	return r


func _rumpf(w: Neubau) -> void:
	var stationen: Array[Vector2] = [
		Vector2(BUG, BUGHALB),
		Vector2(-11.80, 4.00),
		Vector2(-9.85, 4.78),
		Vector2(SCHULTER, HALB),
		Vector2(EIN_V, HALB),
		Vector2(EIN_H, HALB),
		Vector2(FLUEGEL_V, HALB),
		Vector2(-3.70, HALB),
		Vector2(SUITE_V, HALB),
		Vector2(0.30, HALB),
		Vector2(2.28, HALB),
		Vector2(SUITE_H, HALB),
		Vector2(5.98, HALB),
		Vector2(7.78, HALB),
		Vector2(HECK, HALB)
	]

	for i: int in range(stationen.size() - 1):
		var a := _ring(stationen[i].x, stationen[i].y)
		var b := _ring(stationen[i + 1].x, stationen[i + 1].y)
		var z := (a.z + b.z) * 0.5
		var raum := "cockpit"
		var bb := 0
		var sb := 0

		if z >= SCHULTER:
			raum = "lounge"
		if z >= SUITE_V:
			raum = "gang"
		if z >= SUITE_H:
			raum = "technik"

		if i == 1 or i == 2:
			bb = 1
			sb = 1

		if i == 4:
			bb = 1
			sb = 2

		w.rumpfabschnitt(
			"n_rumpf_%02d" % i,
			a, b, _stil, raum, bb, sb, i
		)


func _bug(w: Neubau) -> void:
	var r := _ring(BUG, BUGHALB)

	# Der Schnabel ist eine geschlossene, niedrige Keilverkleidung.
	# Seine obere Kante bildet zugleich die Fensterbank.
	var y0 := 0.0
	var y1 := UNTEN
	var y2 := 0.83
	var y3 := 2.58
	var y4 := OBEN
	var y5 := H

	_bugstreifen(w, "n_bug_kinn", r, y0, y1, 0.96, 0.63, TITAN)
	_bugstreifen(w, "n_bug_bank", r, y1, y2, 0.63, 0.35, NACHT)
	_bugstreifen(w, "n_bug_blende", r, y3, y4, 0.35, 0.32, NACHT)
	_bugstreifen(w, "n_bug_stirn", r, y4, y5, 0.32, 0.10, WEISS)

	# Die seitlichen Eckpfeiler fassen die Panoramascheiben ein.
	const RAND := 3.01
	const STEG := 0.060
	const TIEFE := 0.35

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		_teil(
			w, "n_bug_wange_" + suffix,
			Vector3(s * RAND, y2, BUG - TIEFE),
			Vector3(s * BUGHALB, y3, BUG),
			TITAN, "#haut", 0.008
		)

	var pfosten: Array[float] = [-1.80, -0.60, 0.60, 1.80]
	var links := -RAND

	for i: int in range(pfosten.size() + 1):
		var rechts := RAND
		if i < pfosten.size():
			rechts = pfosten[i] - STEG * 0.5

		var glasbox := _box(
			Vector3(links, y2, BUG - 0.205),
			Vector3(rechts, y3, BUG - 0.165)
		)
		w.block(
			"n_panorama_%d" % i,
			glasbox, Color.WHITE, "#haut",
			0.0, false, "n_panorama_%d" % i, _glas
		)

		if i < pfosten.size():
			_teil(
				w, "n_bug_gitter_%d" % i,
				Vector3(rechts, y2, BUG - TIEFE),
				Vector3(rechts + STEG, y3, BUG),
				GLASRAND, "#haut", 0.004
			)
			links = rechts + STEG

	# Oberes und unteres Gitterprofil auf der Innenseite.
	for j: int in 2:
		var y := 1.045 if j == 0 else 2.365
		var x0 := -RAND
		for i: int in range(pfosten.size() + 1):
			var x1 := RAND
			if i < pfosten.size():
				x1 = pfosten[i] - STEG * 0.5
			_teil(
				w, "n_fensterriegel_%d_%d" % [j, i],
				Vector3(x0, y - 0.016, BUG - 0.165),
				Vector3(x1, y + 0.016, BUG - 0.120),
				TITAN, "#haut", 0.003
			)
			x0 = x1 + STEG

	# Unterer Sensortraeger an der freien Bugkante.
	var sensor := _m("lx_st_sensorfenster")
	var sensor_y := sensor.size.y * 0.5
	var traeger_z := BUG - 0.96
	_teil(
		w, "n_sensor_sockel",
		Vector3(-1.16, -0.20, traeger_z - 0.16),
		Vector3(1.16, 0.0, BUG),
		NACHT
	)
	_modell(
		w, "sensor", "lx_st_sensorfenster",
		Vector3(0, -0.20 - sensor_y, traeger_z + 0.30),
		Basis.IDENTITY, "#haut"
	)


func _bugstreifen(
	w: Neubau, id: String, r: Neubau.NbRing,
	y0: float, y1: float,
	d0: float, d1: float, farbe: Color
) -> void:
	var a := r.halb(y0)
	var b := r.halb(y1)

	var vorn := _vier(
		Vector3(-a, y0, BUG - d0),
		Vector3(a, y0, BUG - d0),
		Vector3(b, y1, BUG - d1),
		Vector3(-b, y1, BUG - d1)
	)
	var hinten := _vier(
		Vector3(-a, y0, BUG),
		Vector3(a, y0, BUG),
		Vector3(b, y1, BUG),
		Vector3(-b, y1, BUG)
	)

	w.ringplatte(id, vorn, hinten, farbe, "#haut", _weiss)


func _heck(w: Neubau) -> void:
	var r := _ring(HECK, HALB)
	var ys: Array[float] = [0.0, UNTEN, OBEN, H]

	for i: int in 3:
		var y0 := ys[i]
		var y1 := ys[i + 1]
		var a := r.halb(y0)
		var b := r.halb(y1)

		var p := _vier(
			Vector3(-a, y0, HECK),
			Vector3(a, y0, HECK),
			Vector3(b, y1, HECK),
			Vector3(-b, y1, HECK)
		)
		var q := _vier(
			Vector3(-a, y0, HECK + T),
			Vector3(a, y0, HECK + T),
			Vector3(b, y1, HECK + T),
			Vector3(-b, y1, HECK + T)
		)
		w.ringplatte(
			"n_heckschott_%d" % i,
			p, q, TITAN if i == 1 else PORZELLAN,
			"technik", _innen, true
		)


func _fluegelprofil(
	s: float, x: float,
	z0: float, z1: float,
	y0: float, y1: float,
	u0: float, u1: float
) -> PackedVector3Array:
	var a := lerpf(z0, z1, u0)
	var b := lerpf(z0, z1, u1)

	return _vier(
		Vector3(s * x, y0, a),
		Vector3(s * x, y1, a),
		Vector3(s * x, y1, b),
		Vector3(s * x, y0, b)
	)


func _flugwerk(w: Neubau) -> void:
	# Jede Station beschreibt x, Vorderkante, Hinterkante,
	# Unterkante und Oberkante des tragenden Fluegelprofils.
	var stationen: Array[PackedFloat32Array] = [
		PackedFloat32Array([HALB + T, FLUEGEL_V, HECK, 0.68, 2.48]),
		PackedFloat32Array([7.24, -3.70, 10.04, 0.79, 2.34]),
		PackedFloat32Array([9.90, 0.18, 10.66, 0.92, 1.99]),
		PackedFloat32Array([12.42, 3.95, 10.01, 1.06, 1.69]),
		PackedFloat32Array([14.30, 7.13, 9.14, 1.18, 1.47])
	]
	var teilung: Array[float] = [
		0.0, 0.09, 0.36, 0.68, 0.91, 1.0
	]
	var farben: Array[Color] = [
		NACHT, PORZELLAN, WEISS, ELFEN, TITAN
	]

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"

		for i: int in range(stationen.size() - 1):
			var a := stationen[i]
			var b := stationen[i + 1]

			for j: int in range(teilung.size() - 1):
				var u0 := teilung[j]
				var u1 := teilung[j + 1]
				var p := _fluegelprofil(
					s, a[0], a[1], a[2], a[3], a[4], u0, u1
				)
				var q := _fluegelprofil(
					s, b[0], b[1], b[2], b[3], b[4], u0, u1
				)
				var farbe := farben[j]
				if i == 2 and j == 2:
					farbe = PORZELLAN
				if i == 3 and j == 3:
					farbe = NACHT
				w.ringplatte(
					"n_fluegel_%s_%d_%d" % [suffix, i, j],
					p, q, farbe, "#haut", _weiss
				)

		var ende := stationen[-1]
		var k := MeshKit.new()
		var licht := ROT if s < 0.0 else GRUEN
		var groesse := Vector3(0.064, 0.096, 0.54)
		var ort := Vector3(
			s * (ende[0] + groesse.x * 0.5),
			(ende[3] + ende[4]) * 0.5,
			lerpf(ende[1], ende[2], 0.66)
		)
		k.mat(licht, 0.08, 0.23, 1.8)
		k.box(groesse, 0.012)
		w.netzteil(
			"n_position_" + suffix, k, ort,
			Basis.IDENTITY, "#haut", _weiss
		)


func _antriebe(w: Neubau) -> void:
	var motor := _m("lx_st_triebwerk")
	var z0 := HECK + T
	var z1 := z0 + motor.size.z
	var innen := 1.95
	var aussen := innen + motor.size.x
	var sockel := 0.68
	var oben := sockel + motor.size.y

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var x := s * (innen + aussen) * 0.5

		# Das Aggregat sitzt zwischen durchgehenden Holmen.
		# Die Unterseite ist zugleich sein tragender Montageboden.
		_teil(
			w, "n_motorboden_" + suffix,
			Vector3(s * innen, 0.42, z0),
			Vector3(s * aussen, sockel, z1 - 0.24),
			TITAN
		)

		_modell(
			w, "triebwerk_" + suffix,
			"lx_st_triebwerk",
			Vector3(x, sockel + motor.size.y * 0.5, (z0 + z1) * 0.5),
			Basis.IDENTITY, "#haut"
		)

		# Die innere Wange bleibt ausserhalb des Sprungantriebs.
		_teil(
			w, "n_motorholm_innen_" + suffix,
			Vector3(s * (innen - 0.21), 0.42, z0),
			Vector3(s * (innen - 0.035), oben + 0.20, z1 - 0.34),
			NACHT
		)

		# Aussenwange verjuengt sich zur Austrittskante.
		var p := _vier(
			Vector3(s * (aussen + 0.035), 0.42, z0),
			Vector3(s * (HALB + T), 0.68, z0),
			Vector3(s * (HALB + T), 2.48, z0),
			Vector3(s * (aussen + 0.035), oben + 0.20, z0)
		)
		var q := _vier(
			Vector3(s * (aussen + 0.035), 0.60, z1 - 0.34),
			Vector3(s * (aussen + 0.28), 0.72, z1 - 0.34),
			Vector3(s * (aussen + 0.28), oben - 0.12, z1 - 0.34),
			Vector3(s * (aussen + 0.035), oben + 0.08, z1 - 0.34)
		)
		w.ringplatte(
			"n_motorschulter_" + suffix,
			p, q, PORZELLAN, "#haut", _weiss
		)

		# Oberer Mantel ueber dem Triebwerk mit Kuehlspalt.
		var dach0 := oben + 0.045
		var dach1 := oben + 0.20

		_teil(
			w, "n_motorhaube_" + suffix,
			Vector3(s * (innen - 0.035), dach0, z0),
			Vector3(s * (aussen + 0.035), dach1, z1 - 0.55),
			WEISS
		)

	# Mittlerer Sprungantrieb auf einer eigenen Konsole.
	var ftl := _m("lx_st_ftl")
	var traeger := ftl.size.x * 0.5 + 0.09

	_teil(
		w, "n_sprungkonsole",
		Vector3(-traeger, 0.20, z0),
		Vector3(traeger, 0.42, z0 + ftl.size.z),
		TITAN
	)

	_modell(
		w, "sprungantrieb", "lx_st_ftl",
		Vector3(0, 0.42 + ftl.size.y * 0.5, z0 + ftl.size.z * 0.5),
		Basis.IDENTITY, "#haut"
	)


func _leitwerke(w: Neubau) -> void:
	# Geometrisch geneigte Leitwerke aus gleichen Profilen.
	# Der untere Anschluss liegt plan auf dem Dach.
	var dach := H + T
	var wurzel := HALB - 1.18 - 0.64

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var x := s * wurzel
		var z0 := HECK - 3.74
		var z1 := HECK - 0.46

		_teil(
			w, "n_leitwerksschuh_" + suffix,
			Vector3(x - 0.27, dach, z0),
			Vector3(x + 0.27, dach + 0.14, z1),
			TITAN
		)

		var unten := dach + 0.14
		var oben := unten + 2.13
		var versatz := s * 1.54
		var mitte := x + versatz

		var a := _vier(
			Vector3(x - 0.15, unten, z0 + 0.08),
			Vector3(x + 0.15, unten, z0 + 0.08),
			Vector3(x + 0.15, unten, z1 - 0.08),
			Vector3(x - 0.15, unten, z1 - 0.08)
		)
		var b := _vier(
			Vector3(mitte - 0.065, oben, z0 + 1.91),
			Vector3(mitte + 0.065, oben, z0 + 1.91),
			Vector3(mitte + 0.065, oben, z1 + 0.28),
			Vector3(mitte - 0.065, oben, z1 + 0.28)
		)

		w.ringplatte(
			"n_vleitwerk_" + suffix, a, b,
			PORZELLAN, "#haut", _weiss
		)

		var c := _vier(
			Vector3(mitte - 0.065, oben + 0.085, z0 + 1.91),
			Vector3(mitte + 0.065, oben + 0.085, z0 + 1.91),
			Vector3(mitte + 0.065, oben + 0.085, z1 + 0.28),
			Vector3(mitte - 0.065, oben + 0.085, z1 + 0.28)
		)
		w.ringplatte(
			"n_leitwerkskante_" + suffix,
			b, c, NACHT, "#haut", _metall
		)


func _einstieg(w: Neubau) -> void:
	var z := (EIN_V + EIN_H) * 0.5
	var aussen := HALB + T
	var breite := EIN_H - EIN_V

	# Die untere Facette endet bei UNTEN.
	# Ihre waagerechte Stirnflaeche traegt die gesamte Schwelle.
	var dicke := 0.15
	var oberkante := UNTEN + dicke
	var halb := breite * 0.43

	_teil(
		w, "n_einstiegsschwelle",
		Vector3(HALB, UNTEN, z - halb),
		Vector3(aussen, oberkante, z + halb),
		TITAN
	)

	_teil(
		w, "n_einstiegssteg",
		Vector3(aussen, UNTEN, z - halb),
		Vector3(aussen + 1.22, oberkante, z + halb),
		TITAN
	)

	for s: float in [-1.0, 1.0]:
		var p := z + s * breite * 0.37
		_teil(
			w, "n_stegkante_%d" % int(s),
			Vector3(aussen, oberkante, p - 0.035),
			Vector3(aussen + 1.19, oberkante + 0.048, p + 0.035),
			GOLD
		)

	w.freiraum(
		"n_einstieg_licht",
		Neubau.grenzen(
			Vector3(HALB, oberkante + 0.025, z - 0.60),
			Vector3(aussen, OBEN - 0.025, z + 0.60)
		)
	)

	# Die Innenstufe beginnt erst innerhalb der unteren Facette.
	var bodenrand := HALB - 1.06

	_teil(
		w, "n_einstiegsstufe",
		Vector3(bodenrand - 0.56, 0, z - 0.64),
		Vector3(bodenrand, 0.30, z + 0.64),
		HOLZ, "lounge"
	)

	# Ein eingelassener Griff an der Aussenseite des achteren Spants.
	_teil(
		w, "n_einstiegsgriff",
		Vector3(aussen, 1.00, EIN_H + 0.048),
		Vector3(aussen + 0.075, 2.18, EIN_H + 0.148),
		GOLD
	)


func _schotten(w: Neubau) -> void:
	var r := _ring(SUITE_V, HALB)
	var ys: Array[float] = [0.0, UNTEN, OBEN, H]

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var raum := "suite_" + suffix

		for ende: int in 2:
			var z0 := SUITE_V if ende == 0 else SUITE_H - SCHOTT
			var z1 := z0 + SCHOTT

			for i: int in 3:
				var y0 := ys[i]
				var y1 := ys[i + 1]
				var innen := s * GANG
				var a := s * r.halb(y0)
				var b := s * r.halb(y1)

				var p := _vier(
					Vector3(innen, y0, z0),
					Vector3(a, y0, z0),
					Vector3(b, y1, z0),
					Vector3(innen, y1, z0)
				)
				var q := _vier(
					Vector3(innen, y0, z1),
					Vector3(a, y0, z1),
					Vector3(b, y1, z1),
					Vector3(innen, y1, z1)
				)
				w.ringplatte(
					"n_querschott_%s_%d_%d" % [suffix, ende, i],
					p, q, ELFEN, raum, _innen, true
				)

		var x0 := s * GANG
		var x1 := s * (GANG + TRENN)
		var vorn := SUITE_V + SCHOTT
		var hinten := SUITE_H - SCHOTT

		_teil(
			w, "n_tuerwange_" + suffix,
			Vector3(x0, 0, vorn),
			Vector3(x1, 2.40, TUER_V),
			HOLZ, raum
		)
		_teil(
			w, "n_tuerpfosten_" + suffix,
			Vector3(x0, 0, TUER_H),
			Vector3(x1, 2.40, GLAS_V),
			NACHT, raum
		)
		_teil(
			w, "n_suitenwand_" + suffix,
			Vector3(x0, 0, GLAS_H),
			Vector3(x1, 2.40, hinten),
			ELFEN, raum
		)
		_teil(
			w, "n_suitensturz_" + suffix,
			Vector3(x0, 2.40, vorn),
			Vector3(x1, H, hinten),
			ELFEN, raum
		)

		var glas := _m("lx_st_gitterfront")
		var glasx := s * (GANG + glas.size.z * 0.5)

		_modell(
			w, "gitterfront_" + suffix,
			"lx_st_gitterfront",
			Vector3(glasx, glas.size.y * 0.5, (GLAS_V + GLAS_H) * 0.5),
			Basis(Y, -PI * 0.5), raum
		)

		# Beide Tueren oeffnen entlang +Z.
		# Das Blatt gleitet auf der Gangseite vor das Gitter.
		var tuer := _m("lx_st_schiebetuer")
		var schiene_x := s * (GANG - 0.025 - tuer.size.z * 0.5)
		var tuer_z := (TUER_V + TUER_H) * 0.5

		_modell(
			w, "schiebetuer_" + suffix,
			"lx_st_schiebetuer",
			Vector3(schiene_x, tuer.size.y * 0.5, tuer_z),
			Basis(Y, -PI * 0.5), "gang"
		)

		var laufende := tuer_z + tuer.size.x * 1.48

		_teil(
			w, "n_tuerfuehrung_" + suffix,
			Vector3(s * (GANG - 0.225), tuer.size.y, TUER_V),
			Vector3(s * GANG, 2.40, laufende),
			TITAN, "gang"
		)


func _cockpit(w: Neubau) -> void:
	var pult := _m("lx_st_cockpitpult")
	var pult_z := BUG + 0.58 + pult.size.z * 0.5

	_bodenmodell(
		w, "fahrpult", "lx_st_cockpitpult",
		0.0, pult_z, 0.0, "cockpit"
	)

	var sitz := _m("lx_st_pilotensitz")
	var sitz_z := pult_z + pult.size.z * 0.5 + 0.31 + sitz.size.z * 0.5

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		_bodenmodell(
			w, "pilotensitz_" + suffix,
			"lx_st_pilotensitz",
			s * 1.01, sitz_z, 0.0, "cockpit"
		)

		# Handlauf zwischen Sitz und Seitenscheibe.
		var x := s * 2.50
		_teil(
			w, "n_cockpitgriff_fuss_" + suffix,
			Vector3(x - 0.055, 0, sitz_z - 0.08),
			Vector3(x + 0.055, 0.75, sitz_z + 0.08),
			TITAN, "cockpit"
		)
		_teil(
			w, "n_cockpitgriff_" + suffix,
			Vector3(x - 0.045, 0.75, sitz_z - 0.43),
			Vector3(x + 0.045, 0.83, sitz_z + 0.43),
			GOLD, "cockpit", 0.018
		)

	_bodenmodell(
		w, "navigation", "f_rechner",
		-2.82, -8.74, 90.0, "cockpit"
	)


func _lounge(w: Neubau) -> void:
	# Zwei gegenueberliegende Sitzecken.
	var sofa := _m("lx_st_sofa_lounge")
	var bodenrand := HALB - 1.06
	var sofa_x := bodenrand - sofa.size.z * 0.5 - 0.14

	# Die Kuechenzeile liegt nach der Drehung mit ihrer
	# drei Meter langen Seite entlang der Z-Achse.
	var bar_mass := _m("lx_kuechenzeile_lux")
	var bar_z := -6.30
	var bar_ende := bar_z + bar_mass.size.x * 0.5
	var sofa_z := bar_ende + 0.20 + sofa.size.x * 0.5

	assert(sofa_z + sofa.size.x * 0.5 < SUITE_V - 0.10)

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		_bodenmodell(
			w, "sofa_" + suffix, "lx_st_sofa_lounge",
			s * sofa_x, sofa_z, 90.0 * s, "lounge"
		)

		var tisch_x := sofa_x - sofa.size.z * 0.5 - 0.40 - 0.50
		var tisch := _bodenmodell(
			w, "salontisch_" + suffix, "lx_tisch_rund",
			s * tisch_x, sofa_z, 0.0, "lounge"
		)

		# Kleine, mittige Ablage mit sicherem Kontakt zur Tischplatte.
		var ablage := Vector3(0.31, 0.024, 0.31)
		var m := tisch.get_center()
		_teil(
			w, "n_tischablage_" + suffix,
			Vector3(m.x - ablage.x * 0.5, tisch.end.y, m.z - ablage.z * 0.5),
			Vector3(m.x + ablage.x * 0.5, tisch.end.y + ablage.y, m.z + ablage.z * 0.5),
			HOLZ, "lounge", 0.007
		)

		var ding := "h_schachbrett" if s < 0.0 else "h_radio"
		_bodenmodell(
			w, "salon_detail_" + suffix, ding,
			m.x, m.z, 0.0, "lounge", tisch.end.y + ablage.y
		)

	# Bugseitige Bar an Backbord.
	var bar := _bodenmodell(
		w, "salonbar", "lx_kuechenzeile_lux",
		-3.77, bar_z, -90.0, "lounge"
	)

	_teil(
		w, "n_barfuss",
		Vector3(bar.end.x, 0, -6.67),
		Vector3(bar.end.x + 0.46, 0.88, -5.93),
		HOLZ, "lounge"
	)
	_teil(
		w, "n_barplatte",
		Vector3(bar.end.x, 0.88, -6.76),
		Vector3(bar.end.x + 0.62, 0.95, -5.84),
		HOLZHELL, "lounge"
	)

	_bodenmodell(
		w, "barpflanze", "h_pflanze",
		bar.end.x + 0.29, -6.02,
		0.0, "lounge", 0.95
	)

	# Mittiger Teppichlaeufer mit Messingeinfassung.
	var halb := 0.82
	_teil(
		w, "n_teppich",
		Vector3(-halb, 0, -6.93),
		Vector3(halb, 0.018, -2.10),
		TEPPICH, "lounge", 0.004
	)

	for s: float in [-1.0, 1.0]:
		_teil(
			w, "n_teppichkante_%d" % int(s),
			Vector3(s * halb, 0, -6.93),
			Vector3(s * (halb + 0.028), 0.018, -2.10),
			GOLD, "lounge", 0.003
		)


func _suiten(w: Neubau) -> void:
	var ende := SUITE_H - SCHOTT
	var anfang := SUITE_V + SCHOTT
	var bodenrand := HALB - 1.06

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var raum := "suite_" + suffix

		var bett := _m("lx_st_bett")
		var bett_x := (GANG + TRENN + bodenrand) * 0.5
		var bett_z := ende - bett.size.z * 0.5

		_bodenmodell(
			w, "bett_" + suffix, "lx_st_bett",
			s * bett_x, bett_z, 0.0, raum
		)

		var schrank := _m("lx_st_kleiderwand")
		var schrank_z := anfang + schrank.size.z * 0.5

		_bodenmodell(
			w, "kleiderwand_" + suffix,
			"lx_st_kleiderwand",
			s * (bodenrand - schrank.size.x * 0.5 - 0.10),
			schrank_z, 180.0, raum
		)

		var tisch_x := bett_x - bett.size.x * 0.5 - 0.24
		var tisch_z := ende - 0.33

		_teil(
			w, "n_nachttisch_" + suffix,
			Vector3(s * (tisch_x - 0.18), 0, tisch_z - 0.25),
			Vector3(s * (tisch_x + 0.18), 0.48, tisch_z + 0.25),
			HOLZ, raum
		)
		_teil(
			w, "n_nachttischplatte_" + suffix,
			Vector3(s * (tisch_x - 0.19), 0.48, tisch_z - 0.26),
			Vector3(s * (tisch_x + 0.19), 0.515, tisch_z + 0.26),
			HOLZHELL, raum
		)

		var ding := "h_spieluhr" if s < 0.0 else "h_thermoskanne"
		_bodenmodell(
			w, "suite_detail_" + suffix, ding,
			s * tisch_x, tisch_z, 0.0, raum, 0.515
		)

		_bodenmodell(
			w, "pflanzkasten_" + suffix,
			"lx_pflanzkasten",
			s * (bodenrand - 0.30),
			0.78, 90.0 * s, raum
		)

		_teil(
			w, "n_suitenteppich_" + suffix,
			Vector3(s * 1.48, 0, 0.12),
			Vector3(s * 3.50, 0.018, 1.88),
			TEPPICH, raum, 0.005
		)


func _technik(w: Neubau) -> void:
	var bank := _m("f_akkubank")
	var halter := _m("halterung")
	var abstand := halter.size.z - 0.020

	var bank_x := -1.81
	var bank_y := 1.44
	var bank_z := HECK - abstand - bank.end.z

	var ecken: Array = []
	for h: float in [-0.62, 0.62]:
		ecken.push_back(
			Vector3(0, h, bank.end.z + halter.size.z * 0.5 - 0.010)
		)

	w.modul_an(
		"akku", "f_akkubank", "Akkubank",
		420.0, 1900,
		Transform3D(Basis.IDENTITY, Vector3(bank_x, bank_y, bank_z)),
		ecken, "technik",
		"Energiespeicher der Nachtschwalbe."
	)

	var vert := _m("f_verteiler")
	_modell(
		w, "verteiler", "f_verteiler",
		Vector3(0.31, 1.44, HECK - vert.size.z * 0.5),
		Basis.IDENTITY, "technik"
	)

	var leben := _m("lx_st_lebenserhaltung_schrank")
	_bodenmodell(
		w, "lebenserhaltung",
		"lx_st_lebenserhaltung_schrank",
		2.14, HECK - leben.size.z * 0.5,
		0.0, "technik"
	)

	_bodenmodell(
		w, "luftaufbereitung",
		"lx_st_lebenserhaltung",
		-3.39, 5.58,
		-90.0, "technik"
	)

	_bodenmodell(
		w, "klima_innen",
		"lx_st_klima_innen",
		3.49, 5.50,
		90.0, "technik"
	)

	# Kabelkanal quer ueber dem Wartungsgang.
	# Die drei Streifen bilden geschlossene, getrennte Koerper.
	var z := HECK - 0.085

	_teil(
		w, "n_kanal",
		Vector3(-2.70, 2.55, z - 0.085),
		Vector3(2.70, 2.70, HECK),
		NACHT, "technik"
	)

	for j: int in 3:
		var y := 2.566 + j * 0.043
		var farben: Array[Color] = [GOLD, SILBER, Color("508db3")]

		_teil(
			w, "n_leitung_%d" % j,
			Vector3(-2.64, y, z - 0.113),
			Vector3(2.64, y + 0.026, z - 0.085),
			farben[j], "technik", 0.006
		)

	for s: float in [-1.0, 1.0]:
		var x := s * 3.82
		_teil(
			w, "n_servicegriff_%d" % int(s),
			Vector3(x - 0.035, 0, 7.17),
			Vector3(x + 0.035, 1.22, 7.25),
			GOLD, "technik"
		)


func _aussentechnik(w: Neubau) -> void:
	w.tank_unter_deck(
		"zusatztank",
		"lx_st_zusatztank",
		"Zusatztank",
		260.0, 1250,
		0.0, -1.85,
		-T,
		0.095,
		0.88,
		TITAN,
		"Abnehmbarer Vorratsbehaelter unter dem Kiel."
	)

	# Zwei flache Klimakassetten im hinteren Dachbereich.
	var klima := _m("lx_st_klima_aussen")
	var dach := H + T

	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"
		var x := s * 1.72

		_teil(
			w, "n_klimasockel_" + suffix,
			Vector3(x - klima.size.x * 0.5, dach, 5.10),
			Vector3(x + klima.size.x * 0.5, dach + 0.065, 5.10 + klima.size.z),
			NACHT
		)

		_bodenmodell(
			w, "klima_aussen_" + suffix,
			"lx_st_klima_aussen",
			x, 5.10 + klima.size.z * 0.5,
			0.0, "#haut", dach + 0.065
		)


func _lichtband(
	w: Neubau, id: String, raum: String,
	x: float, z: float, laenge: float,
	farbe: Color, energie: float, reichweite: float
) -> void:
	var geh := Vector3(0.16, 0.064, laenge)
	var pos := Vector3(x, H - geh.y * 0.5, z)

	var k := MeshKit.new()
	k.mat(TITAN, 0.65, 0.26)
	k.box(geh, 0.007)

	var diffusor := Vector3(0.108, 0.024, laenge - 0.052)

	k.mat(farbe, 0.025, 0.28, 1.25)
	k.box(
		diffusor, 0.005,
		Vector3(0, -(geh.y + diffusor.y) * 0.5, 0)
	)

	var mat := Look.variant(1.0, 0.0, 0.0).duplicate() as ShaderMaterial

	w.netzteil(
		id, k, pos, Basis.IDENTITY,
		raum, mat
	)

	var o := OmniLight3D.new()
	o.position = pos - Y * 0.37
	o.omni_range = reichweite
	o.omni_attenuation = 1.35
	o.light_color = farbe
	o.light_energy = energie
	o.light_specular = 0.30
	o.distance_fade_enabled = true
	o.distance_fade_begin = 32.0
	o.distance_fade_length = 8.0
	o.set_meta("e", energie)
	o.set_meta("raum", raum)
	w.add_child(o)

	var n: Node3D = w.bauteil(id)
	n.set_meta("licht", o)
	w.dinge["technik|" + id] = n

	# Eigener Schaltkreis je Leuchte.
	if not w._lampen.has(id):
		w._lampen[id] = []

	w._lampen[id].push_back([o, mat, false])
	_lampen_ids.push_back(id)


func _licht(w: Neubau) -> void:
	for s: float in [-1.0, 1.0]:
		var suffix := "bb" if s < 0.0 else "sb"

		_lichtband(
			w, "n_licht_cockpit_" + suffix,
			"cockpit", s * 1.60, -10.68,
			3.50, Color("ffeaca"), 1.90, 6.3
		)

		_lichtband(
			w, "n_licht_lounge_" + suffix,
			"lounge", s * 2.12, -4.66,
			4.82, WARM, 2.25, 7.1
		)

		_lichtband(
			w, "n_licht_suite_" + suffix,
			"suite_" + suffix, s * 2.73, 1.24,
			3.92, WARM, 1.65, 5.7
		)

		_lichtband(
			w, "n_licht_technik_" + suffix,
			"technik", s * 2.10, 6.92,
			3.15, KALT, 1.75, 5.8
		)

	_lichtband(
		w, "n_licht_gang", "gang",
		0.0, 1.32, 4.70,
		Color("fff0d6"), 1.30, 4.6
	)


func _bordnetz(w: Neubau) -> void:
	var akku: AABB = w.abmessung("akku")
	var verteiler: AABB = w.abmessung("verteiler")
	var y: float = verteiler.get_center().y
	var z: float = verteiler.get_center().z

	w.stromschiene(
		"n_hauptsicherung",
		"akku_plus",
		"verteiler_ein",
		Vector3(akku.end.x, y, z),
		Vector3(verteiler.position.x, y, z),
		Vector3(0.0, 0.065, 0.065),
		"technik"
	)

	w.geraet({
		"n": "akku",
		"t": "Akkubank",
		"ist": "akku",
		"gibt": {"strom": "akku_plus"}
	})
	w.geraet({
		"n": "verteiler",
		"t": "Bordverteiler",
		"steht": "verteiler",
		"braucht": {"strom": "verteiler_ein"},
		"gibt": {"strom": "bord"}
	})

	for id: String in _lampen_ids:
		w.geraet({
			"n": "beleuchtung_" + id,
			"t": "Kabinenbeleuchtung",
			"steht": id,
			"braucht": {"strom": "bord"},
			"licht": [id]
		})

	var verbraucher: Array[Array] = [
		["navigation", "Navigation"],
		["fahrpult", "Cockpit"],
		["lebenserhaltung", "Lebenserhaltung"],
		["luftaufbereitung", "Luftaufbereitung"],
		["klima_innen", "Klimaregelung"],
		["klima_aussen_bb", "Klimakassette Backbord"],
		["klima_aussen_sb", "Klimakassette Steuerbord"],
		["sensor", "Sensorfenster"],
		["sprungantrieb", "Sprungantrieb"],
		["triebwerk_bb", "Triebwerk Backbord"],
		["triebwerk_sb", "Triebwerk Steuerbord"]
	]

	for q: Array in verbraucher:
		w.geraet({
			"n": String(q[0]),
			"t": String(q[1]),
			"steht": String(q[0]),
			"braucht": {"strom": "bord"}
		})


static func namen() -> Dictionary:
	return {
		"n_rumpf_": "Rumpfplatte",
		"n_bug_kinn": "Bugverkleidung",
		"n_bug_bank": "Fensterbank",
		"n_bug_blende": "Cockpitblende",
		"n_bug_stirn": "Bugplatte",
		"n_bug_wange_": "Cockpitwange",
		"n_bug_gitter_": "Fensterpfosten",
		"n_panorama_": "Panoramascheibe",
		"n_fensterriegel_": "Fensterriegel",
		"n_sensor_sockel": "Sensorträger",
		"n_heckschott_": "Heckschott",
		"n_fluegel_": "Flügelsegment",
		"n_position_": "Positionsleuchte",
		"n_motorboden_": "Triebwerksbett",
		"n_motorholm_": "Triebwerksholm",
		"n_motorschulter_": "Triebwerksverkleidung",
		"n_motorhaube_": "Triebwerkshaube",
		"n_sprungkonsole": "Sprungantriebskonsole",
		"n_leitwerksschuh_": "Leitwerkhalter",
		"n_vleitwerk_": "V-Leitwerk",
		"n_leitwerkskante_": "Leitwerkspitze",
		"n_einstiegssteg": "Einstiegssteg",
		"n_einstiegsschwelle": "Lukenschwelle",
		"zusatztank_konsole_": "Tankkonsole",
		"leitung_strom": "Stromschiene",
		"n_hauptsicherung_": "Hauptsicherung",
		"n_stegkante_": "Stegkante",
		"n_einstiegsstufe": "Einstiegsstufe",
		"n_einstiegsgriff": "Einstiegsgriff",
		"n_querschott_": "Kabinenwand",
		"n_tuerwange_": "Türwange",
		"n_tuerpfosten_": "Türpfosten",
		"n_tuerfuehrung_": "Türführung",
		"n_suitenwand_": "Suitenwand",
		"n_suitensturz_": "Türsturz",
		"n_cockpitgriff_": "Cockpithandlauf",
		"n_tischablage_": "Tischablage",
		"n_barfuss": "Barsockel",
		"n_barplatte": "Bartresen",
		"n_teppichkante_": "Messingkante",
		"n_teppich": "Teppichläufer",
		"n_nachttischplatte_": "Nachttischplatte",
		"n_nachttisch_": "Nachttisch",
		"n_suitenteppich_": "Kabinenteppich",
		"n_kanal": "Kabelkanal",
		"n_leitung_": "Bordleitung",
		"n_servicegriff_": "Wartungsgriff",
		"n_klimasockel_": "Klimasockel",
		"n_licht_": "Lichtband",
		"lx_st_cockpitpult": "Cockpitpult",
		"lx_st_pilotensitz": "Pilotensitz",
		"lx_st_triebwerk": "Flachtriebwerk",
		"lx_st_ftl": "Sprungantrieb",
		"lx_st_sensorfenster": "Sensorfenster",
		"lx_st_gitterfront": "Gitterglaswand",
		"lx_st_schiebetuer": "Elektrische Schiebetür",
		"lx_st_bett": "Doppelbett",
		"lx_st_kleiderwand": "Kleiderschrank",
		"lx_st_sofa_lounge": "Loungesofa",
		"lx_st_lebenserhaltung_schrank": "Lebenserhaltungsschrank",
		"lx_st_lebenserhaltung": "Lebenserhaltung",
		"lx_st_klima_innen": "Klimagerät",
		"lx_st_klima_aussen": "Klimakassette",
		"lx_st_zusatztank": "Zusatztank",
		"lx_tisch_rund": "Salontisch",
		"lx_kuechenzeile_lux": "Küchenzeile",
		"lx_pflanzkasten": "Pflanzkasten",
		"f_akkubank": "Akkubank",
		"f_verteiler": "Stromverteiler",
		"f_rechner": "Navigationsrechner",
		"h_radio": "Radio",
		"h_spieluhr": "Spieluhr",
		"h_schachbrett": "Schachbrett",
		"h_thermoskanne": "Thermoskanne",
		"h_pflanze": "Topfpflanze"
	}
