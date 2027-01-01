class_name WerftStoffende
extends Node3D

## Loses Stoffende der PETE-Dose.
##
## Verlet-Simulation in Weltkoordinaten.
## Die erste Reihe folgt dem Dosenmantel fest.
## Alle weiteren Reihen reagieren auf Bewegung, Drehung und Schwerkraft.
## Laengs-, Quer-, Diagonal- und Biegebindungen halten das Gewebe zusammen.
##
## Verwendung:
## var stoff := WerftStoffende.anbringen(dose)
## var stoff_raum := WerftStoffende.anbringen(dose, Vector3.ZERO)
##
## Die Schwerkraft kann jederzeit auch nachtraeglich geaendert werden.
## Alle Laengen in Metern, Beschleunigungen in m/s².

const SPALTEN: int = 3
const REIHEN: int = 8
const ANZAHL: int = SPALTEN * REIHEN

const BREITE: float = 0.030
const LAENGE: float = 0.120

const DX: float = BREITE / float(SPALTEN - 1)
const DY: float = LAENGE / float(REIHEN - 1)

const DOSEN_RADIUS: float = 0.0425
const DOSEN_HOEHE: float = 0.110
const KOLLISION_RADIUS: float = 0.0435
const ANKER_HOEHE: float = 0.055

const SCHRITT: float = 1.0 / 60.0
const DAEMPFUNG: float = 0.98
const ITERATIONEN: int = 10
const MAX_SCHRITTE: int = 8

const ZUG: float = 1.0
const QUER: float = 0.95
const SCHERUNG: float = 0.72
const BIEGUNG: float = 0.065
const QUERBIEGUNG: float = 0.18

const GELB := Color(0.97, 0.78, 0.27)
const SAUM := Color(0.86, 0.605, 0.165)
const KANTE := Color(0.77, 0.505, 0.115)

const EPSILON: float = 0.0000001

## Weltbeschleunigung. Vector3.ZERO fuer Schwerelosigkeit.
@export var schwerkraft: Vector3 = Vector3(0.0, -1.2, 0.0)

## Lage der Ueberlappungsnaht am Dosenmantel.
## 0 Grad = Vorderseite (-Z), 90 Grad = +X, 180 Grad = Rueckseite.
@export_range(-180.0, 180.0, 0.1)
var nahtwinkel: float = 145.0

## Sehr schwache Bewegung des freien Endes in Mikroschwerkraft.
@export_range(0.0, 0.1, 0.001)
var driftstaerke: float = 0.012

## Luftdaempfung je festem Simulationsschritt.
@export_range(0.80, 1.0, 0.001)
var luftdaempfung: float = DAEMPFUNG

## Weltpositionen und vorherige Weltpositionen der Verlet-Punkte.
var _punkte := PackedVector3Array()
var _vorher := PackedVector3Array()

## Verbindungstabelle des Stoffgitters.
var _von := PackedInt32Array()
var _bis := PackedInt32Array()
var _ruhe := PackedFloat32Array()
var _steifigkeit := PackedFloat32Array()

## Darstellungsdaten.
var _mesh: ArrayMesh
var _anzeige: MeshInstance3D
var _material: StandardMaterial3D

var _vertices := PackedVector3Array()
var _normalen := PackedVector3Array()
var _farben := PackedColorArray()
var _uv := PackedVector2Array()
var _indices := PackedInt32Array()

## Zeit und letzte bekannte Dosenlage.
var _restzeit: float = 0.0
var _zeit: float = 0.0
var _letzte_lage := Transform3D.IDENTITY
var _bereit: bool = false


# ---------------------------------------------------------------------------
# Anbringen und Initialisierung
# ---------------------------------------------------------------------------

static func anbringen(
	dose: Node3D,
	schwerkraft := Vector3(0.0, -1.2, 0.0)
) -> WerftStoffende:
	if not is_instance_valid(dose):
		push_error("WerftStoffende: Keine gueltige Dose angegeben.")
		return null

	var stoff := WerftStoffende.new()
	stoff.name = "PeteStoffende"
	stoff.schwerkraft = schwerkraft
	dose.add_child(stoff)
	return stoff


func _ready() -> void:
	_mesh = ArrayMesh.new()

	_material = StandardMaterial3D.new()
	_material.albedo_color = GELB
	_material.metallic = 0.0
	_material.roughness = 0.91
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.vertex_color_use_as_albedo = true

	_anzeige = MeshInstance3D.new()
	_anzeige.name = "Stoffbahn"
	_anzeige.mesh = _mesh
	_anzeige.material_override = _material
	_anzeige.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(_anzeige)

	_punkte.resize(ANZAHL)
	_vorher.resize(ANZAHL)

	_vertices.resize(ANZAHL)
	_normalen.resize(ANZAHL)
	_farben.resize(ANZAHL)
	_uv.resize(ANZAHL)

	_bindungen_bauen()
	_topologie_bauen()

	_bereit = true
	zuruecksetzen()


## Sinnvoll nach Teleportation, Laden eines Spielstands oder einer
## nachtraeglichen Aenderung des Nahtwinkels.
func zuruecksetzen() -> void:
	if not _bereit:
		return

	var lage: Transform3D = global_transform
	var winkel: float = deg_to_rad(nahtwinkel)

	var radial := Vector3(sin(winkel), 0.0, -cos(winkel))
	var tangente := Vector3(cos(winkel), 0.0, sin(winkel))

	for x: int in range(SPALTEN):
		var p: Vector3 = _anker_lokal(x)

		for y: int in range(REIHEN):
			var i: int = _index(x, y)

			if y > 0:
				var u: float = float(y) / float(REIHEN - 1)

				# Die Bahn verlaesst die Wicklung zunaechst tangential.
				# Weiter aussen biegt sie sich vom Mantel weg.
				var richtung: Vector3 = (
					tangente * (0.95 - 0.48 * u)
					+ radial * (0.30 + 0.42 * u)
					+ Vector3.DOWN * (0.08 + 0.58 * u)
				).normalized()

				p += richtung * DY

			_punkte[i] = lage * p
			_vorher[i] = _punkte[i]

	_letzte_lage = lage
	_restzeit = 0.0
	_zeit = 0.0

	var invers: Transform3D = lage.affine_inverse()

	for runde: int in range(ITERATIONEN):
		_anker_setzen(lage)
		_bindungen_loesen()
		_kollision(lage, invers)

	for i: int in range(ANZAHL):
		_vorher[i] = _punkte[i]

	_mesh_aktualisieren()


func _index(x: int, y: int) -> int:
	return y * SPALTEN + x


func _anker_lokal(x: int) -> Vector3:
	var winkel: float = deg_to_rad(nahtwinkel)
	var hoehe: float = ANKER_HOEHE + float(x) * DX - BREITE * 0.5

	return Vector3(
		sin(winkel) * DOSEN_RADIUS,
		hoehe,
		-cos(winkel) * DOSEN_RADIUS
	)


func _anker_setzen(lage: Transform3D) -> void:
	for x: int in range(SPALTEN):
		var p: Vector3 = lage * _anker_lokal(x)
		_punkte[x] = p
		_vorher[x] = p


# ---------------------------------------------------------------------------
# Stoffgitter
# ---------------------------------------------------------------------------

func _bindung(a: int, b: int, laenge: float, staerke: float) -> void:
	_von.push_back(a)
	_bis.push_back(b)
	_ruhe.push_back(laenge)
	_steifigkeit.push_back(staerke)


func _bindungen_bauen() -> void:
	_von.clear()
	_bis.clear()
	_ruhe.clear()
	_steifigkeit.clear()

	var diagonal: float = sqrt(DX * DX + DY * DY)

	for y: int in range(REIHEN):
		for x: int in range(SPALTEN):
			var i: int = _index(x, y)

			# Kettfaeden entlang des Streifens.
			if y + 1 < REIHEN:
				_bindung(i, _index(x, y + 1), DY, ZUG)

			# Schussfaeden quer zum Streifen.
			if x + 1 < SPALTEN:
				_bindung(i, _index(x + 1, y), DX, QUER)

			# Beide Diagonalen verhindern das Zusammenklappen
			# und uebermaessige Verziehen der einzelnen Maschen.
			if x + 1 < SPALTEN and y + 1 < REIHEN:
				_bindung(
					i,
					_index(x + 1, y + 1),
					diagonal,
					SCHERUNG
				)
				_bindung(
					_index(x + 1, y),
					_index(x, y + 1),
					diagonal,
					SCHERUNG
				)

			# Weiche Biegebindungen ueber jeweils zwei Maschen.
			if y + 2 < REIHEN:
				_bindung(i, _index(x, y + 2), 2.0 * DY, BIEGUNG)

			if x + 2 < SPALTEN:
				_bindung(i, _index(x + 2, y), 2.0 * DX, QUERBIEGUNG)


func _bindungen_loesen() -> void:
	for j: int in range(_von.size()):
		var a: int = _von[j]
		var b: int = _bis[j]

		var frei_a: bool = a >= SPALTEN
		var frei_b: bool = b >= SPALTEN

		if not frei_a and not frei_b:
			continue

		var d: Vector3 = _punkte[b] - _punkte[a]
		var abstand: float = d.length()

		if abstand < EPSILON:
			continue

		var korrektur: Vector3 = (
			d * ((abstand - _ruhe[j]) / abstand) * _steifigkeit[j]
		)

		if frei_a and frei_b:
			korrektur *= 0.5

		if frei_a:
			_punkte[a] += korrektur

		if frei_b:
			_punkte[b] -= korrektur


# ---------------------------------------------------------------------------
# Verlet-Integration in Weltkoordinaten
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if not _bereit:
		return

	var lage: Transform3D = global_transform
	var dt: float = clampf(delta, 0.0, SCHRITT * MAX_SCHRITTE)

	# Sehr grosse Positionsspruenge als Teleport behandeln.
	# Dadurch zieht ein Ortswechsel das Band nicht durch die ganze Szene.
	if lage.origin.distance_squared_to(_letzte_lage.origin) > 4.0:
		zuruecksetzen()
		return

	var alter_rest: float = _restzeit
	_restzeit += dt

	var schritte: int = mini(
		floori(_restzeit / SCHRITT),
		MAX_SCHRITTE
	)

	for schritt_nr: int in range(schritte):
		# Bei niedriger Bildrate bewegt sich die Dose auch zwischen
		# den einzelnen festen Simulationsschritten weiter.
		var zeitpunkt: float = float(schritt_nr + 1) * SCHRITT - alter_rest
		var anteil: float = clampf(
			zeitpunkt / maxf(dt, EPSILON),
			0.0,
			1.0
		)

		var zwischenlage: Transform3D = _letzte_lage.interpolate_with(
			lage,
			anteil
		)

		_simulieren(zwischenlage)
		_restzeit -= SCHRITT

	_restzeit = maxf(_restzeit, 0.0)
	_letzte_lage = lage

	_mesh_aktualisieren()


func _simulieren(lage: Transform3D) -> void:
	_zeit += SCHRITT

	var invers: Transform3D = lage.affine_inverse()
	var dt2: float = SCHRITT * SCHRITT
	var mikro: float = 1.0 - smoothstep(
		0.0,
		0.15,
		schwerkraft.length()
	)

	_anker_setzen(lage)

	for y: int in range(1, REIHEN):
		var u: float = float(y) / float(REIHEN - 1)

		for x: int in range(SPALTEN):
			var i: int = _index(x, y)
			var p: Vector3 = _punkte[i]

			# Die Differenz enthaelt bereits die Traegheit des Stoffes.
			# Freie Punkte werden nie mit der Dose mittransformiert.
			var bewegung: Vector3 = (p - _vorher[i]) * luftdaempfung
			var beschleunigung: Vector3 = schwerkraft

			if mikro > 0.0 and driftstaerke > 0.0:
				var phase: float = u * 1.8 + float(x) * 0.12

				var drift := Vector3(
					sin(_zeit * 0.83 + phase),
					cos(_zeit * 0.61 + phase * 0.7),
					sin(_zeit * 0.47 - phase)
				)

				beschleunigung += drift * driftstaerke * mikro * u * u

			_vorher[i] = p
			_punkte[i] = p + bewegung + beschleunigung * dt2

	for runde: int in range(ITERATIONEN):
		_bindungen_loesen()
		_kollision(lage, invers)

	_anker_setzen(lage)


# ---------------------------------------------------------------------------
# Zylinderkollision am bewegten Dosenmantel
# ---------------------------------------------------------------------------

func _aus_mantel(p: Vector3, ersatz: Vector3) -> Vector3:
	if p.y < 0.0 or p.y > DOSEN_HOEHE:
		return p

	var radial := Vector3(p.x, 0.0, p.z)
	var r2: float = radial.length_squared()

	if r2 >= KOLLISION_RADIUS * KOLLISION_RADIUS:
		return p

	if r2 < EPSILON * EPSILON:
		radial = ersatz
	else:
		radial /= sqrt(r2)

	return Vector3(
		radial.x * KOLLISION_RADIUS,
		p.y,
		radial.z * KOLLISION_RADIUS
	)


func _kollision(lage: Transform3D, invers: Transform3D) -> void:
	var winkel: float = deg_to_rad(nahtwinkel)
	var ersatz := Vector3(sin(winkel), 0.0, -cos(winkel))

	# Die feste Naht selbst sitzt direkt auf dem Mantel bei 42,5 mm.
	# Die freien Reihen erhalten 1 mm Abstand zum Blech.
	for i: int in range(SPALTEN, ANZAHL):
		var lokal: Vector3 = invers * _punkte[i]
		var korrigiert: Vector3 = _aus_mantel(lokal, ersatz)

		if korrigiert != lokal:
			_punkte[i] = lage * korrigiert


# ---------------------------------------------------------------------------
# ArrayMesh und Stoffdarstellung
# ---------------------------------------------------------------------------

func _topologie_bauen() -> void:
	_indices.clear()

	for y: int in range(REIHEN):
		for x: int in range(SPALTEN):
			var i: int = _index(x, y)
			var u: float = float(x) / float(SPALTEN - 1)
			var v: float = float(y) / float(REIHEN - 1)

			_uv[i] = Vector2(u, v)

			# Relative Farbabstufungen zum gelben Grundmaterial.
			var farbe := Color.WHITE

			if x == 0:
				farbe = Color(
					SAUM.r / GELB.r,
					SAUM.g / GELB.g,
					SAUM.b / GELB.b
				)
			elif x == SPALTEN - 1:
				farbe = Color(0.985, 0.96, 0.91)

			if y == 0:
				farbe = farbe.darkened(0.08)
			elif y == REIHEN - 1:
				var rand := Color(
					KANTE.r / GELB.r,
					KANTE.g / GELB.g,
					KANTE.b / GELB.b
				)
				farbe = farbe.lerp(rand, 0.38)

			_farben[i] = farbe

	for y: int in range(REIHEN - 1):
		for x: int in range(SPALTEN - 1):
			var a: int = _index(x, y)
			var b: int = _index(x + 1, y)
			var c: int = _index(x, y + 1)
			var d: int = _index(x + 1, y + 1)

			# Wechselnde Diagonalen vermeiden eine durchgehende
			# bevorzugte Knickrichtung im Stoff.
			if (x + y) % 2 == 0:
				_indices.append_array(
					PackedInt32Array([a, b, d, a, d, c])
				)
			else:
				_indices.append_array(
					PackedInt32Array([a, b, c, b, d, c])
				)


func _mesh_aktualisieren() -> void:
	var invers: Transform3D = global_transform.affine_inverse()
	var winkel: float = deg_to_rad(nahtwinkel)
	var ersatz := Vector3(sin(winkel), 0.0, -cos(winkel))

	# Das Mesh ist Kind der Dose. Fuer die Darstellung werden die
	# simulierten Weltpositionen deshalb wieder lokal ausgedrueckt.
	for i: int in range(ANZAHL):
		if i < SPALTEN:
			_vertices[i] = _anker_lokal(i)
		else:
			var lokal: Vector3 = invers * _punkte[i]
			_vertices[i] = _aus_mantel(lokal, ersatz)

		_normalen[i] = Vector3.ZERO

	# Flaechengewichtete Normalen fuer weich beleuchtete Stofffalten.
	for t: int in range(0, _indices.size(), 3):
		var a: int = _indices[t]
		var b: int = _indices[t + 1]
		var c: int = _indices[t + 2]

		var n: Vector3 = (
			(_vertices[c] - _vertices[a]).cross(
				_vertices[b] - _vertices[a]
			)
		)

		_normalen[a] += n
		_normalen[b] += n
		_normalen[c] += n

	for i: int in range(ANZAHL):
		if _normalen[i].length_squared() > 1e-18:
			_normalen[i] = _normalen[i].normalized()
		else:
			_normalen[i] = ersatz

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normalen
	arrays[Mesh.ARRAY_COLOR] = _farben
	arrays[Mesh.ARRAY_TEX_UV] = _uv
	arrays[Mesh.ARRAY_INDEX] = _indices

	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
