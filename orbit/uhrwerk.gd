extends RefCounted
## Der Orbit als Uhrwerk: feste Spielregeln statt Bahnphysik. Kennt keine Szene und laesst sich allein durchrechnen.
##
## Ringe      Jedes Schiff faehrt auf einem ovalen Ring um die Feldmitte, innen schneller als aussen. Es kann nicht wegfliegen.
## Schwanken  Taumeln, Heben und seitliches Treiben sind reine Gestaltung.
## Besuch     War zu lange nichts in Sprungweite, treibt das naechste Schiff heran.
## Kurs       War es zu lange ruhig, treiben zwei Schiffe aufeinander zu. Wann und wie sie sich treffen, ergibt sich daraus.
## Stoss      Die Staerke folgt aus dem Tempo beim Treffen, die Folgen stehen in STUFEN. Danach gleiten sie immer auseinander.

const RINGE := [{"r": 25.0, "takt": 180.0}, {"r": 45.0, "takt": 240.0}, {"r": 67.0, "takt": 360.0}]
const AUSSEN := [{"r": 108.0, "takt": 600.0}, {"r": 146.0, "takt": 420.0}]   ## nur am Ringplaneten: die Bahn der Anselm Frey und eine schnellere dahinter
static var weite := 0.0          ## m: so viel weiter draussen liegen alle Ringe, wenn in der Mitte ein Mond steht
static var mitte := Vector3.ZERO ## Feldmitte in der Welt, wandert beim Reisen mit
const LANG := 1.3               ## Ringe sind so viel laenger als breit
const SPRUNG := 14.0            ## m: so weit springt man bequem
const WARTEN := 5.0             ## s ohne Gelegenheit, dann kommt ein Besuch (der braucht selbst rund 20 bis 30 s)
const RUHE := Vector2(300, 720) ## s ohne Zusammenstoss, dann gehen zwei auf Kurs
const STUFEN := [0.55, 1.05]    ## m/s: darunter leicht, dazwischen mittel, darueber hart
const AUSWEICHEN := 0.05        ## m/s2
const ABSTAND := 5.0            ## m: so weit gleiten sie nach einem Stoss auseinander

class Schiff:
	var name := ""
	var halb := Vector3.ONE     ## halbe Aussenmasse mit Puffern, um die Mitte
	var kloetze: Array = []     ## [Mitte, halbe Masse]: grobe Form fuer Stoesse. Sperrige Wracks haben mehrere
	var masse := 1.0
	var fest := false           ## steht still in der Mitte
	var ring := 0
	var w := 0.0                ## Winkel auf dem Ring
	var gier := 0.0             ## Blickrichtung, folgt w sanft
	var takt := 1.0             ## Eigenart: 0.93 .. 1.07 des Ringtempos
	var r := 0.0
	var r_v := 0.0
	var quer := 0.0             ## Platz neben der Ringmitte
	var hoch := 0.0
	var hoch_v := 0.0
	var hoch0 := 0.0
	var samen := 0.0
	var wackeln := 1.0
	var schub := Vector3.ZERO   ## Versatz in diesem Tick
	var schub_v := Vector3.ZERO
	var dreh := Vector3.ZERO    ## Taumeln nach einem Stoss
	var dreh_v := Vector3.ZERO
	var lage := Transform3D.IDENTITY
	var v := Vector3.ZERO
	var dw := Vector3.ZERO      ## Drehgeschwindigkeit
	var ziel: Schiff = null     ## Kurs oder Besuch
	var eile := 0.0
	var halten := 0.0           ## 0: Kurs bis zum Treffen, sonst Besuch bis auf diesen Abstand
	var bis := 0.0
	var hof := 10.0              ## so nah kommen Mitfahrgelegenheiten an dieses Schiff heran, Monde haben mehr
	var pause := 0.0
	var ebene := 0.0            ## Hoehe, um die es pendelt
	var szene := Transform3D.IDENTITY   ## Lage, Tempo und Drehung in der Welt der Szene, siehe anker
	var szene_v := Vector3.ZERO
	var szene_dw := Vector3.ZERO

var schiffe: Array[Schiff] = []
var zeit := 0.0
var rng := RandomNumberGenerator.new()
var eigen: Schiff = null         ## auf Reisen: das Schiff, mit dem der Marder fliegt
var anker: Schiff = null         ## von diesem Schiff aus wird gerechnet: es steht in der Szene still, alles andere zieht vorbei
var anker_ort := Transform3D.IDENTITY
var welt := Transform3D.IDENTITY ## Bahn -> Szene
var versatz := Vector3.ZERO      ## auf Reisen: so weit sind alle anderen weg
var letzter := 0.0              ## letzter Zusammenstoss
var geduld := 400.0
var ort := Vector3.INF          ## wo der Marder ist: Gelegenheiten zaehlen auf seiner Seite des Schiffs
var ohne := 0.0                 ## so lange war beim Marder nichts in Sprungweite
var _sperre := {}               ## Paar -> Zeit, bis zu der sie auseinandergleiten

signal gestossen(a: Schiff, b: Schiff, stufe: int, tempo: float, ort: Vector3, normale: Vector3)


func dazu(name_: String, halb_: Vector3, masse_: float, ring := -1, winkel := 0.0, kloetze_ := []) -> Schiff:
	var s := Schiff.new()
	s.name = name_
	s.halb = halb_
	s.kloetze = kloetze_ if kloetze_.size() else [[Vector3.ZERO, halb_]]
	s.masse = masse_
	s.fest = ring < 0
	s.ring = maxi(ring, 0)
	s.w = winkel
	s.gier = winkel
	s.samen = rng.randf() * 100.0
	s.takt = rng.randf_range(0.93, 1.07)
	s.quer = rng.randf_range(-1.5, 1.5)
	s.hoch0 = rng.randf_range(-2.0, 2.0)
	s.r = ring(s.ring) + s.quer
	s.hoch = s.hoch0
	s.lage = Transform3D(Basis.IDENTITY, mitte + versatz) if s.fest else _lage(s)
	s.szene = welt * s.lage
	schiffe.push_back(s)
	return s


static func ring(k: int) -> float:
	return (RINGE[k] if k < RINGE.size() else AUSSEN[k - RINGE.size()]).r + weite


## Umlauf in Sekunden, zwischen den Ringen fliessend. r: Abstand von der Feldmitte
static func umlauf(r: float) -> float:
	r -= weite
	if r <= RINGE[0].r:
		return RINGE[0].takt
	var alle := RINGE + AUSSEN
	for k in alle.size() - 1:
		if r <= alle[k + 1].r:
			return lerpf(alle[k].takt, alle[k + 1].takt, (r - alle[k].r) / (alle[k + 1].r - alle[k].r))
	return alle[-1].takt


static func punkt(r: float, w: float) -> Vector3:
	return Vector3(cos(w) * r, 0, sin(w) * r * LANG)


## Stroemung an einem Ort: damit treiben Staub, Truemmer und ein Marder, der danebengesprungen ist.
static func strom(wo: Vector3) -> Vector3:
	var p := wo - mitte
	var r := Vector2(p.x, p.z / LANG).length()
	if r < ring(0) * 0.6:
		return Vector3.ZERO
	return Vector3(-p.z / LANG, 0, p.x * LANG) * TAU / umlauf(r) * smoothstep(ring(0) * 0.6, ring(0), r)


func _lage(s: Schiff) -> Transform3D:
	var t := zeit + s.samen
	var p := punkt(s.r, s.w)
	p.y = s.hoch
	p += mitte
	# Schwanken. Die Seite mit der Luke (+X) zeigt immer grob zur Mitte.
	p += Vector3(sin(t * 0.11) * 0.7, sin(t * 0.083 + 2.0) * 0.8, sin(t * 0.097 + 4.0) * 0.7)
	var innen := Vector3(-cos(s.gier), 0, -sin(s.gier))
	var b := Basis(innen, Vector3.UP, innen.cross(Vector3.UP))
	var n := Vector3(sin(t * 0.13), sin(t * 0.091 + 1.0) * 1.3, sin(t * 0.117 + 3.0)) * 0.13 * s.wackeln + s.dreh
	return Transform3D(b * Basis.from_euler(n), p + (Vector3.ZERO if s == eigen else versatz))


## Abstand zweier Schiffe und Richtung von a nach b. Negativ heisst: sie beruehren sich.
static func luecke(a: Schiff, b: Schiff) -> Array:
	var d := b.lage.origin - a.lage.origin
	var grob := d.length() - a.halb.length() - b.halb.length()
	if grob > 6.0:
		return [grob, d.normalized()]
	var best := [INF, d.normalized()]
	for x: Array in a.kloetze:
		for y: Array in b.kloetze:
			var e := b.lage * (y[0] as Vector3) - a.lage * (x[0] as Vector3)
			var g := e.length() - (x[1] as Vector3).length() - (y[1] as Vector3).length()
			if g < minf(best[0], 8.0):
				var q := _quader(a.lage.basis, x[1], b.lage.basis, y[1], e)
				if q[0] < best[0]:
					best = q
			elif g < best[0]:
				best = [g, e.normalized()]
	return best


static func _quader(ab: Basis, ah: Vector3, bb: Basis, bh: Vector3, d: Vector3) -> Array:
	var best := -INF
	var bn := Vector3.UP
	var ax := [ab.x, ab.y, ab.z, bb.x, bb.y, bb.z]
	for i in 3:
		for j in 3:
			var c: Vector3 = (ax[i] as Vector3).cross(ax[3 + j])
			if c.length_squared() > 0.01:
				ax.push_back(c.normalized())
	for n: Vector3 in ax:
		var x := d.dot(n)
		var g := absf(x) - _breit(ab, ah, n) - _breit(bb, bh, n)
		if g > best:
			best = g
			bn = n * signf(x) if x != 0.0 else n
	return [best, bn]


## Abstand eines Punktes zum Schiff.
static func bis_zu(s: Schiff, p: Vector3) -> float:
	var q := s.lage.affine_inverse() * p
	var best := INF
	for x: Array in s.kloetze:
		best = minf(best, q.distance_to(q.clamp(x[0] - x[1], x[0] + x[1])))
	return best


static func _breit(b: Basis, h: Vector3, n: Vector3) -> float:
	return h.x * absf(b.x.dot(n)) + h.y * absf(b.y.dot(n)) + h.z * absf(b.z.dot(n))


## Zwei Schiffe aufeinander zutreiben lassen.
func kurs(a: Schiff, b: Schiff, eile: float) -> void:
	a.ziel = b
	a.eile = eile
	a.halten = 0.0
	a.bis = zeit + 150.0


func _besuch(bei: Schiff) -> void:
	var best: Schiff = null
	var bd := INF
	for s in schiffe:
		if s == bei or s.fest or s.ziel or bei.ziel == s or s.pause > zeit or _gesperrt(s, bei):
			continue
		var g: float = bis_zu(s, ort) if ort != Vector3.INF else luecke(s, bei)[0]
		# wer ohnehin herankommt, ist besser als einer, der umkehren muss
		if ort != Vector3.INF:
			g -= (s.v - bei.v).dot((ort - s.lage.origin).normalized()) * 12.0
		if g < bd:
			bd = g
			best = s
	if bd > 18.0 + bei.hof and ort != Vector3.INF: # alles weit weg: ein kleiner Trittstein taucht am Rand des Felds auf
		for s in schiffe:
			if s.masse < 10.0 and s != bei and s.ziel == null and s.lage.origin.distance_to(ort) > 60.0:
				var aus := (ort - bei.lage.origin).normalized()
				var quer := aus.cross(Vector3.UP).normalized()
				var hier := ort + aus * (28.0 + bei.hof) + quer * rng.randf_range(-12.0, 12.0) + Vector3.UP * rng.randf_range(-5.0, 5.0)
				if schiffe.any(func(x: Schiff) -> bool: return x != s and bis_zu(x, hier) < 6.0):
					continue
				_versetzen(s, hier - s.lage.origin)
				s.gier = s.w
				s.lage = _lage(s)
				s.v = bei.v
				_paare_zahl = -1
				s.schub_v = Vector3.ZERO
				s.r_v = 0.0
				best = s
				break
	if best:
		best.ziel = bei
		best.eile = 1.9
		best.halten = bei.hof
		best.bis = zeit + 75.0


func _gesperrt(a: Schiff, b: Schiff) -> bool:
	return _sperre.get(_paar(a, b), 0.0) > zeit


static func _paar(a: Schiff, b: Schiff) -> Vector2i:
	var i := a.get_instance_id()
	var j := b.get_instance_id()
	return Vector2i(hash(mini(i, j)), hash(maxi(i, j)))


## Ein Tick. bei: Schiff, an dem der Marder gerade ist.
func schritt(dt: float, bei: Schiff = null) -> void:
	_schritt(dt, bei)
	if anker:
		welt = anker_ort * anker.lage.affine_inverse()
	for s in schiffe:
		if anker == null:
			s.szene = s.lage
			s.szene_v = s.v
			s.szene_dw = s.dw
			continue
		var neu := welt * s.lage
		s.szene_v = (neu.origin - s.szene.origin) / dt
		var o := s.szene.basis
		s.szene_dw = (o.x.cross(neu.basis.x) + o.y.cross(neu.basis.y) + o.z.cross(neu.basis.z)) * 0.5 / dt
		s.szene = neu


## Stroemung an einem Ort der Szene
func strom_szene(wo: Vector3) -> Vector3:
	if anker == null:
		return strom(wo)
	var q := welt.affine_inverse() * wo
	return welt.basis * (strom(q) - anker.v - anker.dw.cross(q - anker.lage.origin))


func _schritt(dt: float, bei: Schiff) -> void:
	zeit += dt
	for s in schiffe:
		if s.fest:
			s.v = (mitte + versatz - s.lage.origin) / dt
			s.lage.origin = mitte + versatz
			continue
		# Ring: sanft zur Sollbahn, der Rest ist Kreisen
		var soll: float = ring(s.ring) + s.quer + sin((zeit + s.samen) * 0.021) * 1.5
		s.r_v += (clampf((soll - s.r) * 0.006, -0.07, 0.07) - s.r_v * 0.15) * dt
		s.r += s.r_v * dt
		s.hoch_v += (clampf((s.hoch0 - s.hoch) * 0.006, -0.07, 0.07) - s.hoch_v * 0.15) * dt
		s.hoch += s.hoch_v * dt
		var dreht: float = TAU / umlauf(s.r) * s.takt * dt
		s.w = fposmod(s.w + dreht, TAU)
		s.gier = fposmod(s.gier + dreht + wrapf(s.w - s.gier - dreht, -PI, PI) * 0.12 * dt, TAU)
		if s.ziel:
			_nach(s, dt)
		else: # Ausschlag klingt ab
			s.schub_v *= exp(-dt / 6.0)
		_versetzen(s, s.schub + s.schub_v * dt)
		s.schub = Vector3.ZERO
		s.dreh_v += (-s.dreh * 0.012 - s.dreh_v * 0.09) * dt
		s.dreh += s.dreh_v * dt
		var neu := _lage(s)
		s.v = (neu.origin - s.lage.origin) / dt
		var o := s.lage.basis # Winkel je Tick sind winzig, ueber ein Quaternion gingen sie in der Rundung verloren
		s.dw = (o.x.cross(neu.basis.x) + o.y.cross(neu.basis.y) + o.z.cross(neu.basis.z)) * 0.5 / dt
		s.lage = neu
	if versatz.length_squared() > 1.0:
		letzter = zeit
		return
	_treffen(dt)
	_regie(dt, bei)


## Was ein Schiff aus der Bahn schiebt, wird sofort sein neuer Platz auf dem Ring. So bleibt kein Versatz zurueck, mit dem es
## spaeter durch die Nachbarringe pfluegt.
static func _versetzen(s: Schiff, d: Vector3) -> void:
	if d == Vector3.ZERO:
		return
	var p := punkt(s.r, s.w) + Vector3(d.x, 0, d.z)
	s.r = Vector2(p.x, p.z / LANG).length()
	s.w = fposmod(atan2(p.z / LANG, p.x), TAU)
	s.hoch += d.y


## Kurs oder Besuch: Tempo gegenueber dem Ziel sanft angleichen.
func _nach(s: Schiff, dt: float) -> void:
	var besuch := s.halten > 0.0 and ort != Vector3.INF
	var g: float = bis_zu(s, ort) if besuch else luecke(s, s.ziel)[0]
	if zeit > s.bis or (s.halten > 0.0 and g < s.halten):
		if zeit > s.bis: # kam nicht durch: jetzt ist jemand anderes dran
			s.pause = zeit + 60.0
		s.ziel = null
		return
	var hin := (ort if besuch else s.ziel.lage.origin) - s.lage.origin
	if besuch and hin.dot(ort - s.ziel.lage.origin) > 0.0: # von der falschen Seite: erst aussen herum
		var aus := (ort - s.ziel.lage.origin).normalized()
		hin = (aus * (6.0 + s.ziel.hof) + ort - s.lage.origin) + Vector3.UP * signf(s.lage.origin.y - ort.y + 0.01) * 8.0
	# Besucher bremsen vor dem Ziel ab, sonst rammen sie es
	hin = hin.normalized() * (minf(s.eile, 0.6 + maxf(0.0, g - s.halten) * 0.09) if besuch else s.eile)
	s.schub_v += (hin + s.ziel.v - s.v).limit_length(1.0) * 0.35 * dt


## Paare, die sich in der naechsten halben Sekunde beruehren koennten. Nur die werden jeden Tick genau geprueft.
var _paare: Array = []
var _paare_zahl := -1
var _paare_seit := 0


func _paare_suchen() -> void:
	_paare.clear()
	_paare_zahl = schiffe.size()
	_paare_seit = 0
	for i in schiffe.size():
		var a := schiffe[i]
		for j in range(i + 1, schiffe.size()):
			var b := schiffe[j]
			if a.fest and b.fest:
				continue
			var nah := a.halb.length() + b.halb.length() + ABSTAND + 6.0
			if a.lage.origin.distance_squared_to(b.lage.origin) < nah * nah:
				_paare.push_back([a, b])


func _treffen(dt: float) -> void:
	_paare_seit += 1
	if _paare_zahl != schiffe.size() or _paare_seit > 30:
		_paare_suchen()
	for paar: Array in _paare:
		var a: Schiff = paar[0]
		var b: Schiff = paar[1]
		var d := b.lage.origin - a.lage.origin
		var nah := a.halb.length() + b.halb.length() + ABSTAND
		if d.length_squared() > nah * nah:
			continue
		var q := luecke(a, b)
		var g: float = q[0]
		var n: Vector3 = q[1]
		var ga := 0.0 if a.fest else 1.0 if b.fest else b.masse / (a.masse + b.masse)
		var tempo := (a.v - b.v).dot(n)
		if g < 0.0 and tempo < 0.02 and not _gesperrt(a, b): # nur aneinander entlanggestreift
			_sperre[_paar(a, b)] = zeit + 20.0
			if a.ziel == b or a.halten == 0.0:
				a.ziel = null
			if b.ziel == a or b.halten == 0.0:
				b.ziel = null
		if g < -0.03: # Drehen kann Ecken ineinanderschieben: weich herausgleiten
			var raus := n * minf(-g * 2.0, 1.2) * dt
			a.schub -= raus * ga
			b.schub += raus * (1.0 - ga)
		if _gesperrt(a, b) or a.fest or b.fest: # auseinandergleiten, die Mitte wird immer umfahren
			if g < ABSTAND:
				var weg := clampf((ABSTAND - g) * 0.12, 0.0, 0.5) + tempo
				if weg > 0.0:
					var schieb := n * minf(weg * 1.5, 1.2) * dt
					if g < 0.25: # hier wird es eng: sofort loesen
						schieb = n * maxf(tempo + 0.2, 0.0)
					a.schub_v -= schieb * ga
					b.schub_v += schieb * (1.0 - ga)
			continue
		if g > 0.0:
			# Ohne Kurs weichen sie einander ein wenig aus, zu wenig, um jeden Rempler zu vermeiden
			if g < 7.0 and tempo > 0.05 and not (a.ziel == b and a.halten == 0.0) and not (b.ziel == a and b.halten == 0.0):
				var weich := n * minf(tempo * tempo / (2.0 * maxf(g, 0.5)), AUSWEICHEN) * dt
				a.schub_v -= weich * ga
				b.schub_v += weich * (1.0 - ga)
			continue
		_stoss(a, b, n, tempo, ga)


func _stoss(a: Schiff, b: Schiff, n: Vector3, tempo: float, ga: float) -> void:
	var stufe := 0 if tempo < STUFEN[0] else 1 if tempo < STUFEN[1] else 2
	_sperre[_paar(a, b)] = zeit + 45.0
	letzter = zeit
	geduld = rng.randf_range(RUHE.x, RUHE.y)
	var ruck := tempo * 1.25 + 0.15
	a.schub_v -= n * ruck * ga
	b.schub_v += n * ruck * (1.0 - ga)
	var quer := n.cross(Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized())
	a.dreh_v += quer * 0.09 * (stufe + 1) * ga
	b.dreh_v -= quer * 0.09 * (stufe + 1) * (1.0 - ga)
	for s: Schiff in [a, b]:
		s.ziel = null
	# verschiedene Plaetze, damit sie sich nicht gleich wieder finden
	a.hoch0 = clampf(a.hoch0 - signf(b.hoch - a.hoch + 0.01) * 1.5, a.ebene - 5.0, a.ebene + 5.0)
	b.hoch0 = clampf(b.hoch0 + signf(b.hoch - a.hoch + 0.01) * 1.5, b.ebene - 5.0, b.ebene + 5.0)
	a.quer = rng.randf_range(-2.0, 2.0)
	b.quer = rng.randf_range(-2.0, 2.0)
	for s: Schiff in [a, b]:
		if s != anker:
			s.takt = rng.randf_range(0.93, 1.07)
		else:
			s.quer = 0.0
			s.hoch0 = 0.0
	if stufe == 2: # das leichtere fliegt in den Nachbarring
		var s := a if a.masse < b.masse else b
		var o := b if s == a else a
		if s.ring >= RINGE.size() or s == anker: # die aeusseren Bahnen bleiben, wie sie sind
			gestossen.emit(a, b, stufe, tempo, _stelle(a, b), n)
			return
		var dazu_ := 1 if s.r > o.r else -1
		if s.ring + dazu_ < 0 or s.ring + dazu_ >= RINGE.size():
			dazu_ = -dazu_
		s.ring += dazu_
	gestossen.emit(a, b, stufe, tempo, _stelle(a, b), n)


## Ganz nah zaehlt jede Seite, weiter weg nur die, auf der der Marder ist.
func _erreichbar(s: Schiff, bei: Schiff) -> bool:
	if ort == Vector3.INF:
		return luecke(s, bei)[0] < SPRUNG
	var weit := bis_zu(s, ort)
	return weit < bei.hof or weit < bei.hof + SPRUNG - 8.0 and (s.lage.origin - ort).dot(ort - bei.lage.origin) > 0.0


## Ungefaehr dort, wo sie sich beruehren: abwechselnd der naechste Punkt auf dem einen und dem anderen.
static func _stelle(a: Schiff, b: Schiff) -> Vector3:
	var p := (a.lage.origin + b.lage.origin) * 0.5
	for k in 6:
		for s: Schiff in [a, b]:
			var q := s.lage.affine_inverse() * p
			var best := q
			var bd := INF
			for x: Array in s.kloetze:
				var c := q.clamp(x[0] - x[1], x[0] + x[1])
				if c.distance_to(q) < bd:
					bd = c.distance_to(q)
					best = c
			p = s.lage * best
	return p


var _regie_seit := 0


## Sorgt fuer Gelegenheiten und dafuer, dass das Feld nie einschlaeft.
func _regie(dt: float, bei: Schiff) -> void:
	_regie_seit += 1
	if _regie_seit < 6:
		return
	dt *= _regie_seit
	_regie_seit = 0
	if bei:
		var da := false
		for s in schiffe:
			if s != bei and _erreichbar(s, bei):
				da = true
				break
		ohne = 0.0 if da else ohne + dt
		var kommen := schiffe.filter(func(s: Schiff) -> bool: return s.ziel == bei and s.halten > 0.0).size()
		if ohne > WARTEN and kommen == 0 or ohne > 30.0 and kommen == 1:
			_besuch(bei)
	if zeit - letzter > geduld:
		var best: Array = []
		var bd := INF
		for i in schiffe.size():
			for j in range(i + 1, schiffe.size()):
				var a := schiffe[i]
				var b := schiffe[j]
				if a.fest or b.fest or a.ziel or b.ziel or _gesperrt(a, b):
					continue
				var g := a.lage.origin.distance_to(b.lage.origin)
				if g < bd:
					bd = g
					best = [a, b]
		if best.size():
			kurs(best[0], best[1], rng.randf_range(0.4, 1.5))
			letzter = zeit - geduld + 160.0 # klappt es nicht, bald noch einmal


## Von einem anderen Schiff aus rechnen, null: von der Feldmitte aus. Die Szene steht danach anders im Raum, die Bahnen bleiben.
## -> {um: Transform3D, tempo: Callable(Ort, Tempo) -> Tempo}, beides von der alten in die neue Szene
func umstellen(neu: Schiff, neu_ort := Transform3D.IDENTITY) -> Dictionary:
	var alt := anker
	var her := welt.affine_inverse()
	anker = neu
	anker_ort = neu_ort
	welt = neu_ort * neu.lage.affine_inverse() if neu else Transform3D.IDENTITY
	var hin := welt
	var bezug := func(q: Vector3, u: Vector3) -> Vector3: # Tempo auf der Bahn -> in der neuen Szene
		return hin.basis * (u - neu.v - neu.dw.cross(q - neu.lage.origin) if neu else u)
	for s in schiffe:
		s.szene = hin * s.lage
		s.szene_v = bezug.call(s.lage.origin, s.v)
		s.szene_dw = hin.basis * (s.dw - neu.dw if neu else s.dw)
	return {"um": hin * her, "tempo": func(wo: Vector3, v: Vector3) -> Vector3:
		var q := her * wo
		return bezug.call(q, her.basis * v + (alt.v + alt.dw.cross(q - alt.lage.origin) if alt else Vector3.ZERO))}


# --- Mitnehmen ------------------------------------------------------------------------------------------

const BLEIBT := ["ring", "w", "gier", "takt", "r", "r_v", "quer", "hoch", "hoch_v", "hoch0", "samen", "schub_v", "dreh", "dreh_v", "pause", "ebene"]


## Wo gerade alles ist. Damit geht es weiter, wenn ein anderes Schiff echt aufgebaut wird: kein Schiff springt.
func merken() -> Dictionary:
	var out := {"zeit": zeit, "letzter": letzter, "geduld": geduld, "schiffe": {}}
	for s in schiffe:
		var q := {}
		for f: String in BLEIBT:
			q[f] = s.get(f)
		out.schiffe[_kennung(s, out.schiffe)] = q
	return out


func setzen(d: Dictionary) -> void:
	zeit = d.zeit
	letzter = d.letzter
	geduld = d.geduld
	var schon := {}
	for s in schiffe:
		var k := _kennung(s, schon)
		schon[k] = true
		if d.schiffe.has(k):
			for f: String in BLEIBT:
				s.set(f, d.schiffe[k][f])
			if not s.fest:
				s.lage = _lage(s)


## Gleichnamige unterscheidet ihre Reihenfolge
static func _kennung(s: Schiff, schon: Dictionary) -> String:
	var n := 0
	while schon.has("%s/%d" % [s.name, n]):
		n += 1
	return "%s/%d" % [s.name, n]
