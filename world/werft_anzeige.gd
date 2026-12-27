extends Node

## Monitorwand, Skalenwand und Pegelturm.
## Sämtliche Anzeigen lesen den Zustand des vorhandenen Stellwerks.
## Die Bildschirmflächen tragen keine eigene Kollision.

const TAKT := 0.25
const ENTFERNUNG := 9.0
const SEITENZEIT := 3.0
const ZEILEN := 6
const GRUEN := Color("3ad98a")
const ROT := Color("ed6959")
const GELB := Color("e0b324")
const DUNKEL := Color("081812")
const ZEIGER_FARBE := Color("e6c594")
const SCHRUMPFZEIT := 0.22
const FEDER := 65.0
const DAEMPFUNG := 13.0
const ZEIGERWINKEL := 118.0

# Lokale Einbaukoordinaten ab Standfläche.
# Die beiden mittleren Bildschirme tragen die lesbaren Seiten.
const SCHIRME := [
	[Vector3(-0.77, 1.315, -0.356), Vector2(0.48, 0.32)],
	[Vector3(0.0, 1.315, -0.356), Vector2(0.65, 0.40625)],
	[Vector3(0.77, 1.315, -0.356), Vector2(0.52, 0.34)],
	[Vector3(-0.77, 0.475, -0.356), Vector2(0.48, 0.32)],
	[Vector3(0.0, 0.475, -0.356), Vector2(0.65, 0.40625)],
	[Vector3(0.77, 0.475, -0.356), Vector2(0.52, 0.34)],
]

var level: Level
var teile: Dictionary
var werk: Stellwerk

var _zeit := 0.0
var _uhr := TAKT
var _bildgroesse := 0.0
var _monitor_an := false
var _nah := false
var _programm := -1
var _last := 0.0
var _erzeugung := 0.0
var _verbrauch := 0.0

var _bilder: Array[MeshInstance3D] = []
var _seiten: Array[Seite] = []
var _ports: Array[SubViewport] = []
var _linien: Array[ShaderMaterial] = []
var _zeiger: Array[Node3D] = []
var _winkel: Array[float] = []
var _tempo: Array[float] = []
var _soll: Array[float] = []
var _pegel: Array[MeshInstance3D] = []
var _fuellung: Array[float] = []
var _vorrat: Array[Dictionary] = []

var _monitorhalter: Node3D
var _skalenhalter: Node3D
var _pegelhalter: Node3D


class Seite:
	extends Control

	var titel := ""
	var zeilen: Array[Dictionary] = []
	var zeit := 0.0
	var nummer := 0

	const HELL := Color("3ad98a")
	const WARNUNG := Color("ed6959")
	const GRUND := Color("081812")

	func _schrift(
		p: Vector2,
		text: String,
		farbe: Color,
		groesse: int,
		breite := 300.0
	) -> void:
		draw_string(
			ThemeDB.fallback_font,
			p,
			text,
			HORIZONTAL_ALIGNMENT_LEFT,
			breite,
			groesse,
			farbe
		)

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 320, 200), GRUND)

		var flackern := 0.94 + 0.045 * sin(zeit * 17.0)
		var gruen := HELL * flackern
		gruen.a = 1.0

		_schrift(Vector2(10, 22), titel, gruen, 16, 280.0)
		_schrift(Vector2(294, 22), str(nummer + 1), gruen, 13, 22.0)

		draw_line(Vector2(9, 29), Vector2(311, 29), gruen, 1.0)

		for i: int in mini(zeilen.size(), 6):
			var q := zeilen[i]
			var y := 49.0 + float(i) * 24.0
			var farbe := gruen if bool(q.get("ok", true)) else WARNUNG
			var text := String(q.get("text", ""))

			if q.has("balken"):
				_schrift(Vector2(10, y), text, farbe, 12, 164.0)

				var f := clampf(float(q.balken), 0.0, 1.0)

				draw_rect(
					Rect2(178, y - 10, 127, 10),
					Color(0.08, 0.22, 0.15)
				)
				draw_rect(
					Rect2(178, y - 10, 127.0 * f, 10),
					farbe
				)
			else:
				_schrift(Vector2(10, y), text, farbe, 13)

		draw_line(Vector2(9, 181), Vector2(311, 181), gruen, 1.0)
		_schrift(Vector2(10, 195), "HBS / WERFTNETZ", gruen, 10)

		for y: int in range(0, 200, 3):
			draw_line(
				Vector2(0, y),
				Vector2(320, y),
				Color(0, 0, 0, 0.16),
				1.0
			)


func _ready() -> void:
	_monitorhalter = _halter()
	_skalenhalter = _halter()
	_pegelhalter = _halter()

	_monitore_bauen()
	_skalen_bauen()
	_pegel_bauen()


func _halter() -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.visible = false
	return n


func _heil(n: Variant) -> bool:
	return (
		is_instance_valid(n)
		and n is Node
		and (n as Node).is_inside_tree()
		and not (n as Node).is_queued_for_deletion()
	)


func _teil(key: String) -> Node3D:
	var n: Variant = teile.get(key)

	if _heil(n) and Netz.heil(n):
		return n as Node3D

	return null


func _an(key: String) -> bool:
	if not is_instance_valid(werk):
		return false

	var g: Netz.Geraet = werk.geraete.get(key)
	return g != null and g.laeuft and Netz.heil(g.node)


func _spieler_nah(n: Node3D) -> bool:
	if not _heil(n) or not is_instance_valid(level):
		return false

	var pl := level.player

	if not is_instance_valid(pl) or not is_instance_valid(pl.chest):
		return false

	return (
		pl.chest.global_position.distance_squared_to(n.global_position)
		< ENTFERNUNG * ENTFERNUNG
	)


# --------------------------------------------------------------------
# Bildflächen
# --------------------------------------------------------------------

func _monitore_bauen() -> void:
	for i: int in SCHIRME.size():
		var q: Array = SCHIRME[i]
		var m := MeshInstance3D.new()
		var flaeche := QuadMesh.new()

		flaeche.size = q[1]
		m.mesh = flaeche
		m.position = q[0]
		m.rotation.y = PI
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		_monitorhalter.add_child(m)
		_bilder.push_back(m)

		if i == 1 or i == 4:
			var port := SubViewport.new()
			port.size = Vector2i(320, 200)
			port.disable_3d = true
			port.transparent_bg = false
			port.render_target_update_mode = SubViewport.UPDATE_DISABLED
			add_child(port)

			var seite := Seite.new()
			seite.size = Vector2(320, 200)
			seite.nummer = _seiten.size()
			port.add_child(seite)

			var stoff := StandardMaterial3D.new()
			stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			stoff.albedo_texture = port.get_texture()
			stoff.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
			stoff.cull_mode = BaseMaterial3D.CULL_DISABLED

			m.material_override = stoff
			_ports.push_back(port)
			_seiten.push_back(seite)
		else:
			var stoff := _linienstoff(i)
			m.material_override = stoff
			_linien.push_back(stoff)


func _linienstoff(index: int) -> ShaderMaterial:
	var shader := Shader.new()

	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float phase = 0.0;
uniform float last = 0.0;
uniform float art = 0.0;

void fragment() {
	vec2 p = UV;
	vec3 gruen = vec3(0.227, 0.851, 0.541);
	vec3 grund = vec3(0.012, 0.045, 0.030);
	float hell = 0.0;

	if (art > 4.5) {
		vec2 g = abs(fract(p * vec2(10.0, 7.0)) - 0.5);
		hell += 0.11 * smoothstep(0.455, 0.49, max(g.x, g.y));
		float kurve = 0.5 + sin(p.x * 17.0 + phase) * last * 0.38;
		hell += 0.88 * (1.0 - smoothstep(0.008, 0.021, abs(p.y - kurve)));
	} else if (art > 2.5) {
		float x = floor(p.x * 12.0);
		float h = 0.12 + last * (0.50 + 0.22 * sin(x * 1.7 + phase));
		hell = step(1.0 - h, p.y) * step(fract(p.x * 12.0), 0.72) * 0.68;
	} else {
		float y = floor(p.y * 8.0);
		float lang = 0.25 + 0.6 * last + 0.08 * sin(y * 3.7);
		hell = step(p.x, lang) * step(fract(p.y * 8.0), 0.15) * 0.66;
	}

	float zeilen = 0.87 + 0.13 * sin(p.y * 290.0);
	float rand = smoothstep(0.0, 0.045, min(min(p.x, 1.0-p.x), min(p.y, 1.0-p.y)));
	ALBEDO = grund + gruen * hell * zeilen * rand;
}
"""

	var stoff := ShaderMaterial.new()
	stoff.shader = shader
	stoff.set_shader_parameter("art", float(index))

	return stoff


# --------------------------------------------------------------------
# Stellwerkswerte
# --------------------------------------------------------------------

func _stellung(key: String) -> Stellwerk.Stellung:
	if not is_instance_valid(werk):
		return null

	return werk.stellungen.get(key) as Stellwerk.Stellung


func _stand(key: String) -> float:
	var s := _stellung(key)

	if s == null or s.g == null:
		return 0.0

	if s.g.koerper and not Netz.heil(s.g.node):
		return 0.0

	return clampf(s.stand, 0.0, 1.0)


func _waerme(key: String) -> float:
	var s := _stellung(key)
	return clampf(s.waerme, 0.0, 1.0) if s != null else 0.0


func _druck(key: String) -> float:
	if not is_instance_valid(werk):
		return 0.0

	return maxf(0.0, float(werk.druck.get(key, 0.0)))


func _werte() -> void:
	if not is_instance_valid(werk):
		return

	_erzeugung = 0.0
	_verbrauch = 0.0
	_vorrat.clear()

	for s: Stellwerk.Stellung in werk.stellungen.values():
		if s == null or s.g == null:
			continue

		var g := s.g
		var heil := not g.koerper or Netz.heil(g.node)

		if heil and g.laeuft:
			_erzeugung += maxf(0.0, werk.leistung(s))
			_verbrauch += maxf(0.0, werk.last(s))

		if s.artname in ["tank", "wassertank", "akkubank"]:
			_vorrat.push_back({
				"titel": g.titel,
				"stand": clampf(s.stand, 0.0, 1.0) if heil else 0.0,
				"heil": heil,
			})

	_last = clampf(
		_verbrauch / maxf(_erzeugung, 1.0),
		0.0, 1.0
	)

	var druck_max := 0.0
	var druck_summe := 0.0
	var druck_anzahl := 0

	for wert: Variant in werk.druck.values():
		var bar := maxf(0.0, float(wert))
		druck_max = maxf(druck_max, bar)

		if bar > 0.0:
			druck_summe += bar
			druck_anzahl += 1

	var mittel := druck_summe / float(maxi(1, druck_anzahl))

	_soll = [
		clampf(_erzeugung / 220.0, 0.0, 1.0),
		clampf(_verbrauch / 220.0, 0.0, 1.0),
		_stand("akku"),
		_stand("tank_1"),
		_stand("wassertank"),
		_waerme("reaktor"),
		_waerme("triebwerk_bb"),
		_waerme("triebwerk_sb"),
		clampf(_druck("pumpe.aus") / 8.0, 0.0, 1.0),
		clampf(druck_max / 8.0, 0.0, 1.0),
		clampf(mittel / 8.0, 0.0, 1.0),
		_last,
	]

	# Die vier Röhren bilden zwei Paare für Treibstoff und Wasser.
	_fuellung = [
		_stand("tank_1"),
		_stand("wassertank"),
		_stand("tank_1"),
		_stand("wassertank"),
	]


func _geraeteseite(nummer: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []

	if not is_instance_valid(werk):
		return out

	var liste := werk.geraete.values()
	var seiten := maxi(1, ceili(float(liste.size()) / 12.0))
	var seite := floori(_zeit / SEITENZEIT) % seiten
	var anfang := seite * 12 + nummer * ZEILEN

	for i: int in ZEILEN:
		var j := anfang + i

		if j >= liste.size():
			break

		var g := liste[j] as Netz.Geraet

		if g == null:
			continue

		var gut := g.laeuft and (not g.koerper or Netz.heil(g.node))
		var grund := g.grund

		if g.koerper and not Netz.heil(g.node):
			grund = "beschädigt"
		elif grund.is_empty():
			grund = "aus"

		var zustand := "läuft" if gut else "tot: " + grund

		out.push_back({
			"text": "%s  %s" % [g.titel.left(18), zustand.left(20)],
			"ok": gut,
		})

	return out


func _stromseite(nummer: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []

	if nummer == 0:
		var skala := maxf(220.0, maxf(_erzeugung, _verbrauch))

		out.push_back({
			"text": "Reaktor %.1f kW" % _erzeugung,
			"balken": _erzeugung / skala,
		})

		out.push_back({
			"text": "Last %.1f kW" % _verbrauch,
			"balken": _verbrauch / skala,
			"ok": _verbrauch <= _erzeugung,
		})

		out.push_back({
			"text": "Differenz %.1f kW" % (_erzeugung - _verbrauch),
			"ok": _erzeugung >= _verbrauch,
		})

		out.push_back({
			"text": "Akku %d %%" % roundi(_stand("akku") * 100.0),
			"balken": _stand("akku"),
		})

		out.push_back({
			"text": "Lecks: %d" % werk.lecks.size(),
			"ok": werk.lecks.is_empty(),
		})
	else:
		for s: Stellwerk.Stellung in werk.stellungen.values():
			if s == null or s.g == null or not s.g.laeuft:
				continue

			var last := float(s.art.get("last", 0.0))

			if last <= 0.0:
				continue

			out.push_back({
				"text": "%s  %.1f kW" % [s.g.titel.left(23), last],
			})

			if out.size() >= ZEILEN:
				break

	return out


func _vorratsseite(nummer: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []

	var anfang := nummer * ZEILEN

	for i: int in ZEILEN:
		var j := anfang + i

		if j >= _vorrat.size():
			break

		var q := _vorrat[j]
		var f := float(q.stand)

		out.push_back({
			"text": "%s %d %%" % [
				String(q.titel).left(14), roundi(f * 100.0)
			],
			"balken": f,
			"ok": bool(q.heil) and f > 0.1,
		})

	if nummer == 1:
		if teile.has("folie_vorrat"):
			out.push_back({
				"text": "Folie: %d Pakete" % int(teile["folie_vorrat"]),
			})

		for key: String in ["rahmen_1", "rahmen_2"]:
			var n := _teil(key)

			if not is_instance_valid(n):
				continue

			var belegt := bool(n.get_meta("belegt", false))

			out.push_back({
				"text": "%s: %s" % [
					key.replace("_", " ").capitalize(),
					"belegt" if belegt else "frei",
				],
			})

	return out


func _bilder_aktualisieren() -> void:
	if not _monitor_an or not _nah or not is_instance_valid(werk):
		return

	var programm := clampi(werk.stufe("monitorwand", "Programm", 0), 0, 2)

	if programm != _programm:
		_programm = programm

		if is_instance_valid(werk):
			var namen: Array[String] = ["Geräte", "Strom", "Vorräte"]
			werk.gemeldet.emit("Monitorwand: " + namen[programm])

	for i: int in _seiten.size():
		var seite := _seiten[i]
		var port := _ports[i]

		if not _heil(seite) or not _heil(port):
			continue

		seite.zeit = _zeit

		match programm:
			0:
				seite.titel = "GERÄTE"
				seite.zeilen = _geraeteseite(i)
			1:
				seite.titel = "STROM" if i == 0 else "VERBRAUCHER"
				seite.zeilen = _stromseite(i)
			2:
				seite.titel = "VORRÄTE" if i == 0 else "FRACHT"
				seite.zeilen = _vorratsseite(i)

		seite.queue_redraw()
		port.render_target_update_mode = SubViewport.UPDATE_ONCE

	for stoff: ShaderMaterial in _linien:
		if is_instance_valid(stoff):
			stoff.set_shader_parameter("last", _last)
			stoff.set_shader_parameter("phase", _zeit * 3.2)


func _monitore(dt: float) -> void:
	var n := _teil("monitorwand")

	if not is_instance_valid(_monitorhalter):
		return

	if not is_instance_valid(n):
		_monitorhalter.visible = false
		_monitor_an = false
		_bildgroesse = 0.0
		return

	_monitorhalter.global_transform = n.global_transform
	_nah = _spieler_nah(n)
	_monitor_an = _an("monitorwand")

	var ziel := 1.0 if _monitor_an else 0.0
	_bildgroesse = move_toward(_bildgroesse, ziel, dt / SCHRUMPFZEIT)

	_monitorhalter.visible = _bildgroesse > 0.001

	var x := maxf(0.002, sqrt(_bildgroesse))
	var y := maxf(0.002, _bildgroesse * _bildgroesse)

	for m: MeshInstance3D in _bilder:
		if _heil(m):
			m.scale = Vector3(x, y, 1.0)


# --------------------------------------------------------------------
# Zeigerinstrumente
# --------------------------------------------------------------------

func _skalen_bauen() -> void:
	for i: int in 12:
		var reihe := floori(float(i) / 6.0)
		var spalte := i % 6
		var x := -0.81 + float(spalte) * 0.324
		var y := 0.735 if reihe == 0 else 0.365
		var r := 0.098 if reihe == 0 else 0.083

		var achse := Node3D.new()
		achse.position = Vector3(x, y, -0.156)
		_skalenhalter.add_child(achse)

		var m := MeshInstance3D.new()
		var b := BoxMesh.new()

		b.size = Vector3(0.006, r, 0.004)
		m.mesh = b
		m.position.y = r * 0.42
		m.material_override = Look.glow(ZEIGER_FARBE, 0.8)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		achse.add_child(m)

		_zeiger.push_back(achse)
		_winkel.push_back(deg_to_rad(-ZEIGERWINKEL))
		_tempo.push_back(0.0)
		_soll.push_back(0.0)


func _skalen(dt: float) -> void:
	var n := _teil("skalenwand")

	if not is_instance_valid(_skalenhalter):
		return

	_skalenhalter.visible = is_instance_valid(n)

	if not is_instance_valid(n):
		return

	_skalenhalter.global_transform = n.global_transform

	var an := _an("skalenwand")
	var schritt := minf(dt, 0.035)

	for i: int in _zeiger.size():
		var achse := _zeiger[i]

		if not _heil(achse):
			continue

		var f := _soll[i] if an and i < _soll.size() else 0.0
		var ziel := deg_to_rad(lerpf(-ZEIGERWINKEL, ZEIGERWINKEL, f))

		if an:
			ziel += sin(_zeit * (17.0 + float(i)) + i) * 0.006

		_tempo[i] += (
			(ziel - _winkel[i]) * FEDER
			- _tempo[i] * DAEMPFUNG
		) * schritt

		_winkel[i] += _tempo[i] * schritt
		achse.rotation.z = _winkel[i]


# --------------------------------------------------------------------
# Flüssigkeitsstände
# --------------------------------------------------------------------

func _pegel_bauen() -> void:
	var farben: Array[Color] = [
		Color("dcb150"),
		Color("57b6ca"),
		Color("b87839"),
		Color("78c4a4"),
	]

	for i: int in 4:
		var m := MeshInstance3D.new()
		var r := CylinderMesh.new()

		r.top_radius = 0.029
		r.bottom_radius = 0.029
		r.height = 1.0
		r.radial_segments = 10
		r.rings = 1

		m.mesh = r
		m.material_override = Look.glow(farben[i], 0.76, 0.76)
		m.position = Vector3(-0.15 + float(i) * 0.10, 0.28, -0.17)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		_pegelhalter.add_child(m)
		_pegel.push_back(m)
		_fuellung.push_back(0.0)


func _pegel_zeigen() -> void:
	var n := _teil("pegelturm")

	if not is_instance_valid(_pegelhalter):
		return

	_pegelhalter.visible = is_instance_valid(n)

	if not is_instance_valid(n):
		return

	_pegelhalter.global_transform = n.global_transform

	for i: int in _pegel.size():
		var m := _pegel[i]

		if not _heil(m):
			continue

		var h := 1.42 * _fuellung[i]

		m.visible = h > 0.002
		m.scale = Vector3(1.0, maxf(0.002, h), 1.0)
		m.position.y = 0.28 + h * 0.5


func _process(dt: float) -> void:
	if not is_instance_valid(level) or not is_instance_valid(werk):
		return

	_zeit += dt
	_uhr += dt

	_monitore(dt)
	_skalen(dt)

	if _uhr >= TAKT:
		_uhr = fmod(_uhr, TAKT)
		_werte()
		_bilder_aktualisieren()
		_pegel_zeigen()
