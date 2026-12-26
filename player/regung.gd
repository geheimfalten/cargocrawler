class_name Regung
extends RefCounted
## Leben in der Zeichnung: Zehen, Abrollen der Pfoten, Schultern, die mitgehen, und eine Taille, die sich streckt und staucht.
## Liest nur aus dem Spieler und schreibt nie zurueck. Die Bewegung selbst bleibt die der Physik. `-- ohneregung` schaltet es ab.

## Je Figur:  hart: Eigenfrequenz der Federn (1/s)   daempf: 1 schwingt nicht nach    spreiz, roll, bogen, ein: Weite
##   weg: Schulterweg (m) bei Gliedern des Marders    ab: ab welcher Vorlage sich die Ferse hebt    hand, fuss: Zehengelenk (z)
const WERTE := {
	"anzug": {"hart": 27.0, "daempf": 0.85, "spreiz": 0.32, "roll": 0.62, "bogen": 0.007, "ein": 0.42, "weg": 0.025, "ab": -0.22, "hand": -0.046, "fuss": -0.070},
	"jung": {"hart": 38.0, "daempf": 0.55, "spreiz": 0.5, "roll": 0.75, "bogen": 0.004, "ein": 0.6, "weg": 0.026, "ab": -0.28, "hand": -0.037, "fuss": -0.044},
	"schneckenkatze": {"hart": 15.0, "daempf": 0.95, "spreiz": 0.42, "roll": 0.85, "bogen": 0.002, "ein": 0.5, "weg": 0.03, "ab": -0.02, "hand": -0.040, "fuss": -0.044},
}
const TAUSCH := 0.7               ## so weit zu sind die Zehen, wenn die greifende Pfote uebernimmt

## Biegt alles vor dem Zehengelenk. zehen: Beugung (rad, plus zur Sohle), Spreizung, Buckel (m). zeh_ort: Gelenk z, Sohle y.
const BIEGEN := """
	if (zeh_ort.x < 0.0 && VERTEX.z < zeh_ort.x + 0.008) {
		float vor = max(zeh_ort.x - VERTEX.z, 0.0);
		float u = clamp(vor / 0.042, 0.0, 1.0);
		float w = zehen.x * smoothstep(-0.008, 0.01, zeh_ort.x - VERTEX.z);
		if (zehen.x > 0.0) w *= 0.55 + 0.45 * u;
		VERTEX.x *= 1.0 + zehen.y * u;
		VERTEX.y += zehen.z * sin(3.14159 * u);
		vec2 g = vec2(zehen.x > 0.0 ? zeh_ort.y * 0.5 : zeh_ort.y, zeh_ort.x);
		vec2 r = VERTEX.yz - g;
		float c = cos(w), s = sin(w);
		VERTEX.yz = g + vec2(r.x * c + r.y * s, r.y * c - r.x * s);
		NORMAL.yz = vec2(NORMAL.y * c + NORMAL.z * s, NORMAL.z * c - NORMAL.y * s);
	}
"""

var p: Player
var an := true
var streck := 0.0                 ## Taille: 1 gestreckt, -1 gestaucht
var _streck_v := 0.0
var _w: Dictionary = {}
# aus _w, damit im Bild nichts nachgeschlagen wird
var _ein := 0.0
var _ab := 0.0
var _weg := 0.0
var _mass := Vector4.ONE
# Federn je Glied, Stand und Tempo. Pfote: Zehen, Spreizung, Buckel, Abrollen. Arm: Schulterweg im Koerper, Greifen (0..1)
var _pfote := PackedVector4Array()
var _pfote_v := PackedVector4Array()
var _arm := PackedVector4Array()
var _arm_v := PackedVector4Array()
var _luft := PackedFloat32Array([1.0, 1.0, 1.0, 1.0])  ## 0: die Zehen liegen auf der Flaeche
# Loesung der Feder fuer dieses Bild
var _a := 1.0
var _b := 0.0
var _c := 0.0
var _d := 1.0


func _init(player: Player) -> void:
	p = player


## Im Shader: vor void vertex() die Werte, hinter `nach` die Biegung.
static func im_shader(code: String, nach: String) -> String:
	code = code.replace("void vertex()", "instance uniform vec3 zehen = vec3(0.0);\ninstance uniform vec2 zeh_ort = vec2(0.0);\nvoid vertex()")
	return code.replace(nach, nach + BIEGEN)


func neu(id: String) -> void:
	an = WERTE.has(id) and not OS.get_cmdline_user_args().has("ohneregung")
	_w = WERTE.get(id, WERTE.anzug)
	_ein = _w.ein
	_ab = _w.ab
	_weg = _w.weg
	_mass = Vector4(1.0, _w.spreiz, _w.bogen, _w.roll)
	for q: PackedVector4Array in [_pfote, _pfote_v, _arm, _arm_v]:
		q.resize(4)
		q.fill(Vector4.ZERO)
	streck = 0.0
	_streck_v = 0.0


func gelenk(vorn: bool) -> float:
	return float(_w.hand if vorn else _w.fuss) if an else 0.0


## Einmal je Bild, vor den Gliedern
func schritt(dt: float) -> void:
	if not an:
		return
	# Alle Federn teilen Haerte und Daempfung, deshalb reicht eine geschlossene Loesung. Sie ist bei jeder Bildrate stabil.
	var o: float = _w.hart
	var z: float = _w.daempf
	var od := o * sqrt(1.0 - z * z)
	var e := exp(-z * o * dt)
	var s := e * sin(od * dt) / od
	var c := e * cos(od * dt)
	_a = c + z * o * s
	_b = s
	_c = -o * o * s
	_d = c - z * o * s
	# Hinterbeine, die nach vorn druecken, strecken die Taille. Arme, die abbremsen, stauchen sie.
	var vorn := -p.chest.global_basis.z
	var q := 0.0
	var gang := 0.0 # im Lauf geht sie mit dem Schritt der Hinterbeine
	for l in p.limbs:
		var f := l.load.dot(vorn)
		q += minf(f, 0.0) if l.front else maxf(f, 0.0)
		if not l.front and l.state == Player.PLANT:
			gang += clampf((l.shoulder() - l.foot).dot(vorn) / l.reach, -0.6, 0.6)
	var ziel := clampf(q / (p.bau.kg * 9.0) + gang * 0.8 * smoothstep(0.5, 3.0, p.vel.length()), -1.0, 1.0)
	var x := streck - ziel
	streck = ziel + x * _a + _streck_v * _b
	_streck_v = x * _c + _streck_v * _d


## hoch: so weit ist die Sohle eines freien Glieds von der Flaeche weg.
## lage: was das Glied zeigt (Player.PLANT, ...), greift: umfasst eine Kante. s: Schulter, ft: Pfote, b: Koerper.
func glied(k: int, l: Player.Limb, lage: int, greift: bool, b: Basis, s: Vector3, ft: Vector3, hoch: float, dt: float) -> void:
	var zeh := 0.0
	var spreiz := 0.0
	var bogen := 0.0
	var roll := 0.0
	var decke := clampf(hoch / (0.05 * l.g), 0.0, 1.0)
	var weg := Vector3.ZERO
	var arm := ft - s
	var weit := arm.length() / l.reach
	var dehn := smoothstep(0.7, 1.0, weit)
	match lage:
		Player.FREE:
			dehn *= 0.3
			if p.threat_d < 1.5 and p.vel.dot(p.threat_n) < -0.8 and p.tension > 0.4:
				zeh = -0.12
				spreiz = 1.0
			else:
				zeh = lerpf(0.8, 0.6 + 0.2 * sin(p.time * 2.1 + k * 1.9), p.tension) * _ein
		Player.SWING:
			var u := clampf(l.t / l.dur, 0.0, 1.0)
			var frueh := 1.0 - smoothstep(0.3, 0.65, u)
			decke = 1.0 - smoothstep(0.7, 1.0, u)
			zeh = lerpf(-0.15, _ein, frueh)
			spreiz = 1.0 - frueh
			roll = lerpf(0.45, 0.8, frueh)
		Player.PLANT:
			decke = 0.0
			var n := l.normal
			var vor := -b.z
			vor -= n * vor.dot(n)
			if vor.length() > 0.2:
				var lehn := -arm.dot(vor.normalized()) / l.reach
				# gestauchte Beine stehen auf der ganzen Sohle
				roll = smoothstep(_ab, _ab + 0.38, lehn) * smoothstep(0.5, 0.8, weit)
			var last := l.load / (p.bau.kg * 8.0)
			bogen = minf(last.length(), 1.0)
			spreiz = 0.35 + 0.65 * clampf(last.dot(n), 0.0, 1.0)
			weg = last.limit_length(1.0) * 0.7
		Player.SHOVE:
			decke = 0.0
			spreiz = 0.9
			weg = (l.load / (p.bau.kg * 8.0)).limit_length(0.7)
		_:
			zeh = 0.15
			spreiz = 0.4
	_luft[k] = minf(move_toward(_luft[k], 1.0, dt * 14.0), decke)
	if p.cutting and k == 1: # der Arm mit dem Schneider bleibt ruhig
		weg = Vector3.ZERO
	elif weit > 0.01:
		weg = (weg + arm.normalized() * dehn).limit_length(1.0)
	weg = weg * b * (_weg * l.g)
	# Bei der Landung liegen die Glieder eng beieinander: nichts hebt sich zusaetzlich
	var ruhig := 1.0 - p.landing
	weg *= ruhig
	var ziel := Vector4(zeh, spreiz, bogen, roll * ruhig) * _mass
	var x := _pfote[k] - ziel
	var v := _pfote_v[k]
	_pfote[k] = ziel + x * _a + v * _b
	_pfote_v[k] = x * _c + v * _d
	ziel = Vector4(weg.x, weg.y, weg.z, 1.0 if greift else 0.0)
	x = _arm[k] - ziel
	v = _arm_v[k]
	_arm[k] = ziel + x * _a + v * _b
	_arm_v[k] = x * _c + v * _d


## Schulterweg im Koerper
func schulter(k: int) -> Vector3:
	var q := _arm[k]
	return Vector3(q.x, q.y, q.z)


## Um so viel ist die Ferse gehoben, gedreht um den Ballen
func roll(k: int) -> float:
	return maxf(_pfote[k].w, 0.0)


func greift(k: int) -> bool:
	return _arm[k].w > TAUSCH


## Werte fuer den Shader. Liegt die Pfote auf, biegen sich die Zehen genau gegen das Abrollen und bleiben flach.
func zehen(k: int) -> Vector3:
	var q := _pfote[k]
	var zu := maxf(_arm[k].w, 0.0)
	if zu > TAUSCH:
		return Vector3((zu - 1.0) * 0.9, 0.0, 0.0)
	var frei := 1.0 - zu
	return Vector3(lerpf(-maxf(q.w, 0.0), q.x, _luft[k]) * frei + zu * 1.1, maxf(q.y, 0.0) * frei, maxf(q.z, 0.0) * frei * (1.0 - _luft[k]))
