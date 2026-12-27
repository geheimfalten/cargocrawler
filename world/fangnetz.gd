class_name Fangnetz
extends Node3D
## Lose Fangnetze an Haendlerschiffen: ein Netzbeutel haelt lose Teile fest, faengt Hereinfliegendes ab und gibt alles frei, sobald das Netz zerschnitten ist.
## Billig gerechnet: kein Seil, keine Teilchen, nur ein Quader. Alle paar Takte werden die losen Teile gesammelt, im Quader gedaempft und weich nach innen gedrueckt.
## Der Spieler kann ein Teil herausziehen, wenn er es haelt und weit genug herauszieht.

const SUCHTAKT := 6
const DAEMPFUNG := 2.6        ## 1/s: Geschwindigkeit im Netz
const FEDER := 55.0           ## m/s je m Eindringtiefe an der Netzwand
const GRENZE := 3.0           ## m/s: so schnell darf ein Teil nach innen gedrueckt werden
const RAND := 0.12            ## m: Teile ruhen kurz vor der Netzwand
const FANG := 0.35            ## m: Reichweite ausserhalb, in der das Netz Hereinfliegendes schon abbremst
const FANG_TEMPO := 4.0       ## m/s: schneller fliegt es durch
const ZIEHEN := 0.45          ## m: so weit muss der Spieler ein gehaltenes Teil aus dem Netz holen

var level: Level
var haelt: Node3D             ## das Netzmodell (fester Loot): ist es kaputt, ist das Netz offen
var mitte := Vector3.ZERO     ## lokal zu diesem Knoten
var halb := Vector3(1.0, 0.6, 0.6)
var _tick := 0
var _drin: Array[Loot] = []
var offen := false


func ganz() -> bool:
	if offen:
		return false
	if not is_instance_valid(haelt) or haelt.is_queued_for_deletion() or not haelt.is_inside_tree():
		return false
	if haelt is Loot:
		var l := haelt as Loot
		return l.share > 0.75 and not l.piece
	return true


func _lokal(l: Loot) -> Vector3:
	return to_local(l.global_position) - mitte


func _gehalten(l: Loot) -> bool:
	if not is_instance_valid(level):
		return false
	var pl := level.player
	if not is_instance_valid(pl):
		return false
	return pl.held == l or (is_instance_valid(pl.traglast) and pl.traglast.teil == l)


func _sammeln() -> void:
	_drin.clear()
	var weit := halb + Vector3.ONE * (FANG + 0.1)
	for l: Loot in Loot.all:
		if not is_instance_valid(l) or l.freeze or l.piece and l.mass < 0.0:
			continue
		var p := _lokal(l)
		if absf(p.x) <= weit.x and absf(p.y) <= weit.y and absf(p.z) <= weit.z:
			_drin.push_back(l)


func _physics_process(dt: float) -> void:
	_tick += 1
	if _tick % SUCHTAKT == 0:
		_sammeln()
	if _drin.is_empty():
		return
	var heil := ganz()
	for i: int in range(_drin.size() - 1, -1, -1):
		var l := _drin[i]
		if not is_instance_valid(l) or l.is_queued_for_deletion() or l.freeze:
			_drin.remove_at(i)
			continue
		if not heil:
			continue
		var p := _lokal(l)
		var inn := absf(p.x) <= halb.x and absf(p.y) <= halb.y and absf(p.z) <= halb.z
		if _gehalten(l):
			var weg := maxf(maxf(absf(p.x) - halb.x, absf(p.y) - halb.y), absf(p.z) - halb.z)
			if weg > ZIEHEN:
				_drin.remove_at(i)       # herausgezogen
			continue
		var v := l.linear_velocity
		var lv := global_basis.inverse() * v
		var r := clampf(l.mesh_i.mesh.get_aabb().size.length() * 0.25, 0.05, 0.4) if is_instance_valid(l.mesh_i) and l.mesh_i.mesh else 0.1
		var aussen := false
		for a: int in 3:
			if absf(p[a]) > halb[a] + FANG:
				aussen = true
		if aussen:
			continue
		if not inn and lv.length() >= FANG_TEMPO:
			continue                    # zu schnell: reisst durch
		# Netzhaut: wer nach aussen will, wird abgebremst und zurueckgedrueckt; Daempfung im ganzen Beutel
		var pf := exp(-DAEMPFUNG * dt)
		lv *= pf
		var ang := l.angular_velocity * exp(-DAEMPFUNG * 0.6 * dt)
		for a: int in 3:
			var grenze := halb[a] - r - RAND
			var ueber := absf(p[a]) - grenze
			if ueber > 0.0:
				var s := signf(p[a])
				if lv[a] * s > 0.0:
					lv[a] *= 0.05           # Haut faengt auf
				lv[a] -= s * minf(ueber * FEDER, GRENZE) * dt * 6.0
		l.linear_velocity = global_basis * lv
		l.angular_velocity = ang
	if not heil:
		_drin.clear()


## Netz an einen festen Netzkoerper haengen. xf: Lage des Beutels in Weltkoordinaten (Mitte), halbe Kantenlaenge je Achse.
static func anlegen(level_: Level, netz: Node3D, lokal_mitte: Vector3, halb_: Vector3) -> Fangnetz:
	var f := Fangnetz.new()
	f.level = level_
	f.haelt = netz
	f.mitte = lokal_mitte
	f.halb = halb_
	netz.add_child(f)
	return f
