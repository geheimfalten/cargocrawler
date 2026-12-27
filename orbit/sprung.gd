extends Node
## Sprungantrieb im eigenen Schiff, Regeln in KONZEPT_SPRUNG.md.
## Kristallnetz: Spulen fangen Sonnenlicht, Glasleiter bringen es zur Kristallbank und zum Kern. Mit dem Strom hat das nichts zu tun.
## Koordinaten stehen auf Datenkarten. Die Ladung eines losen Kristalls steckt in seinem Wert, so uebersteht sie Beutel und Spielstand.

const System := preload("res://orbit/system.gd")
const LADEN := 20.0             ## s
const WELLE := 1.4              ## s: so lange laeuft das Licht vom Bug zum Heck
const HERAUS := 1.6
const LEER := 30                ## Cr: ein leerer Kristall
const VOLL := 200
const REICHT := 2.2
const BAU := {                  ## Name -> [Modell, Platz, Drehung um Y]
	"kern": ["sg_kern", Vector3(-1.3, -1.1, 1.3), 0.0], "bank": ["sg_fassung", Vector3(-1.75, 0.62, 1.3), -90.0],
	"kurs": ["sg_kurs", Vector3(-1.72, 0.0, -1.3), -90.0], "pult": ["sg_pult", Vector3(-1.45, -1.25, -0.2), -90.0]}
const HEBEL := Vector3(-1.45, -0.93, -0.2)
const LEITER := [[Vector3(-1.75, 1.35, 1.3), 1.0, Vector3.BACK], [Vector3(-1.75, 1.35, 2.3), 1.0, Vector3.BACK], [Vector3(-1.75, 1.35, 0.3), 1.0, Vector3.BACK], [Vector3(-1.9, -0.05, 2.3), 0.9, Vector3.UP]]
const TITEL := {"kern": "Sprungkern", "bank": "Kristallbank", "kurs": "Kursrechner", "pult": "Sprungpult"}

static var stand := {"karten": [0, 1], "kern": 0.8, "bank": [-1.0, -1.0, -1.0]}   ## -1: Fach leer
static var ankunft := false     ## die Szene wurde mitten im Sprung gewechselt (von oder zur Anselm)

var feld: Node3D
var r: Node3D                   ## das eigene Schiff
var phase := ""                 ## "", laden, bereit, welle, tunnel, heraus
var t := 0.0
var ziel := -1
var _kristalle: Array = []      ## Kern, dann die drei der Bank
var _hebel: MeshInstance3D
var _glut: OmniLight3D
var _bild: ColorRect
var _mat: ShaderMaterial
var _tunnel: MeshInstance3D
var _kraft := 0.0
var _angeschnitten := false

signal gemeldet(text: String)


static func neuer_stand() -> Dictionary:
	return {"karten": [0, 1], "kern": 0.8, "bank": [-1.0, -1.0, -1.0]}


# --- Dinge -------------------------------------------------------------------------------------------

static func kristall(ladung: float) -> Loot:
	var l := Loot.make("sg_kristall", "Sprungkristall", 9.0, roundi(lerpf(LEER, VOLL, ladung)), "Speichert Sonnenlicht. Gehört in den Sprungkern oder in die Kristallbank.")
	l.look = stoff(ladung)
	return l


static func ladung_von(l: Loot) -> float:
	return clampf(float(l.value - LEER) / float(VOLL - LEER), 0.0, 1.0)


static func karte(nr: int) -> Loot:
	return Loot.make("sg_karte", "Datenkarte: " + System.ORTE[nr].name, 0.2, 25, "Koordinaten für den Kursrechner.")


static func ziel_von(l: Loot) -> int:
	for k in System.ORTE.size():
		if l.title == "Datenkarte: " + System.ORTE[k].name:
			return k
	return -1


## Wo die Karte fuer ein Ziel liegt: Jeder Ort hat zwei, zusammen erreicht man damit alle.
static func karten_bei(ort: int) -> Array:
	return [(ort + 1) % System.ORTE.size(), (ort + 3) % System.ORTE.size()].filter(func(k: int) -> bool: return k > 1)


static func liegt_bei(nr: int) -> String:
	var out := PackedStringArray()
	for k in System.ORTE.size():
		if karten_bei(k).has(nr):
			out.push_back(System.ORTE[k].name)
	return " oder ".join(out)


static func stoff(ladung: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://orbit/kristall.gdshader")
	m.set_shader_parameter("ladung", ladung)
	return m


## Anteil der Ladung, den ein Sprung kostet: je weiter die Bahnen auseinander liegen, desto mehr.
static func kosten(von: int, nach: int) -> float:
	var bahn := func(nr: int) -> float:
		var k: Dictionary = System.KOERPER[System.ORTE[nr].bei]
		return System.KOERPER[k.um].bahn if k.um != "" else k.bahn
	return 0.25 + 0.45 * absf(bahn.call(von) - bahn.call(nach)) / 32.0


# --- Aufbau ------------------------------------------------------------------------------------------

## Vor dem Anmelden der Teile beim Schneider: alles hier ist schneidbar.
static func einbauen(rumpf: Node3D) -> void:
	for n: String in BAU:
		rumpf.modell(BAU[n][0], Transform3D(Basis(Vector3.UP, deg_to_rad(BAU[n][2])), BAU[n][1]))
		rumpf.teile_da.get_child(-1).set_meta("sprung", n)
	for q: Array in LEITER:
		rumpf.modell("sg_leiter", Transform3D(Basis.looking_at(q[2], Vector3.RIGHT) * Basis.from_scale(Vector3(1, 1, q[1])), q[0]))
	for k in 4: # Feldspulen: vorn und hinten, abwechselnd oben und unten
		var s := Vector3(1 if k & 1 else -1, 0, 1 if k & 2 else -1)
		var y: float = s.x * s.z
		var h: Vector3 = rumpf.halb
		rumpf.modell("sg_spule", Transform3D(Basis.looking_at(Vector3(0, y, 0), Vector3.BACK), Vector3(s.x * (h.x - 0.65), y * (h.y + 0.34), s.z * (h.z - 0.75))))
		rumpf.teile_da.get_child(-1).set_meta("sprung", "spule%d" % k)


func aufstellen(rumpf: Node3D) -> void:
	r = rumpf
	for k in 4:
		var m := MeshInstance3D.new()
		m.mesh = load("res://assets/meshes/sg_kristall.res")
		m.material_override = stoff(0.0)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if k == 0:
			m.position = BAU.kern[1] + Vector3(0, 0, -0.35)
		else:
			m.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)), BAU.bank[1]) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3((k - 2) * 0.46, 0.02, -0.02))
		r.teile_da.add_child(m)
		_kristalle.push_back(m)
	_hebel = MeshInstance3D.new()
	_hebel.mesh = load("res://assets/meshes/sg_hebel.res")
	_hebel.material_override = Look.variant(1.6)
	_hebel.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0)) * Basis(Vector3.RIGHT, 0.5), HEBEL)
	r.teile_da.add_child(_hebel)
	_glut = OmniLight3D.new()
	_glut.position = BAU.kern[1] + Vector3(0.2, 0.5, -1.1)
	_glut.light_color = Color(0.55, 0.95, 0.95)
	_glut.omni_range = 6.0
	_glut.light_energy = 0.0
	r.teile_da.add_child(_glut)
	_zeigen()


func _ready() -> void:
	var c := CanvasLayer.new()
	c.layer = 0 # ueber dem Bild, unter der Anzeige
	add_child(c)
	_bild = ColorRect.new()
	_bild.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bild.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://orbit/sprung.gdshader")
	_bild.material = _mat
	_bild.visible = false
	c.add_child(_bild)
	_tunnel = MeshInstance3D.new()
	var z := CylinderMesh.new()
	z.top_radius = 16.0
	z.bottom_radius = 16.0
	z.height = 260.0
	z.radial_segments = 48
	z.rings = 24
	z.cap_top = false
	z.cap_bottom = false
	_tunnel.mesh = z
	var m := ShaderMaterial.new()
	m.shader = load("res://orbit/tunnel.gdshader")
	_tunnel.material_override = m
	_tunnel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tunnel.visible = false
	add_child(_tunnel)
	if ankunft:
		ankunft = false
		phase = "heraus"
		t = 0.0
		_kraft = 1.0


# --- Zustand -----------------------------------------------------------------------------------------

func da() -> bool:
	return is_instance_valid(r) and not r.is_queued_for_deletion()


## Ganz und noch an seinem Platz?
func heil(n: String) -> bool:
	return da() and r.teile.any(func(s: Cutter.Solid) -> bool: return is_instance_valid(s.node) and not s.node.is_queued_for_deletion() and s.node.get_meta("sprung", "") == n and s.node.has_meta("heil"))


func spulen() -> int:
	return range(4).filter(func(k: int) -> bool: return heil("spule%d" % k)).size()


## Liegt dieser Punkt in einem Viertel, dessen Spule fehlt?
func ungedeckt(p: Vector3) -> bool:
	var q := r.global_transform.affine_inverse() * p
	return not heil("spule%d" % ((1 if q.x > 0.0 else 0) + (2 if q.z > 0.0 else 0)))


func _zeigen() -> void:
	var alle: Array = [stand.kern] + stand.bank
	for k in 4:
		var m: MeshInstance3D = _kristalle[k]
		m.visible = alle[k] >= 0.0 and heil("kern" if k == 0 else "bank")
		(m.material_override as ShaderMaterial).set_shader_parameter("ladung", maxf(alle[k], 0.0))


func zeilen() -> Array:
	if not da() or not r.drin(feld.player.com):
		return []
	var out := ["Kristall im Kern: " + ("leer" if stand.kern < 0.0 else "%d %%" % roundi(stand.kern * 100.0))]
	if phase == "laden":
		out.push_back("Kern lädt: %d %%" % roundi(minf(t / LADEN, 1.0) * 100.0))
	elif phase == "bereit":
		out.push_back("Kern geladen. " + ("B am Sprungpult: Hebel ziehen" if heil("pult") else "Pult fehlt. B am Kern: kurzschließen"))
	if spulen() < 4:
		out.push_back("Nur %d von 4 Feldspulen" % spulen())
	return out


## -> "" oder warum es nicht geht
func geht(nach: int) -> String:
	if phase != "":
		return "Der Kern arbeitet schon"
	if not heil("kern"):
		return "Der Sprungkern ist zerschnitten"
	if not heil("kurs") and nach != 0:
		return "Der Kursrechner ist zerschnitten. Ohne ihn findet das Schiff nur zum Gürtel zurück"
	if not (stand.karten as Array).has(nach):
		return "Keine Koordinaten. Eine Datenkarte dafür liegt bei: " + liegt_bei(nach)
	if stand.kern < 0.0:
		return "Im Kern steckt kein Kristall"
	var k := kosten(feld.ort, nach)
	if stand.kern < k:
		return "Der Kristall ist zu schwach: %d %% statt %d %%. Sonnenlicht lädt ihn wieder auf" % [floori(stand.kern * 100.0), ceili(k * 100.0)]
	if spulen() == 0:
		return "Keine Feldspule mehr am Schiff"
	return ""


func laden(nach: int) -> String:
	var warum := geht(nach)
	if warum != "":
		return warum
	ziel = nach
	phase = "laden"
	t = 0.0
	if not feld.anselm and System.ORTE[nach].mitte != "anselm":
		feld._vorrat_holen(nach)
	return ""


# --- Bedienen ----------------------------------------------------------------------------------------

func _nah(p: Vector3, blick: Vector3) -> String:
	if not da() or not r.drin(p):
		return ""
	var best := ""
	var bw := 0.45
	for n: String in BAU:
		var d: Vector3 = r.global_transform * (BAU[n][1] as Vector3) - p
		var w := d.normalized().dot(blick)
		if d.length() < REICHT and w > bw:
			bw = w
			best = n
	return best


func _hat(l: Object) -> bool:
	return l is Loot and ["sg_kristall", "sg_karte"].has((l as Loot).id)


## B: true, wenn etwas davon gemeint war
func bedienen(p: Vector3, blick: Vector3) -> bool:
	var n := _nah(p, blick)
	if n == "":
		return false
	if not heil(n):
		gemeldet.emit(TITEL[n] + " ist zerschnitten")
		return true
	var hand: Object = feld.player.held
	if _hat(hand) and _nimmt(hand, n):
		return true
	match n:
		"kurs":
			return false # die Karte oeffnet orbit.gd
		"kern", "bank":
			if n == "kern" and phase == "bereit" and not heil("pult"):
				gemeldet.emit("Kurzgeschlossen!")
				springen()
			elif phase == "":
				_entnehmen(n)
			else:
				gemeldet.emit("Der Kern ist geladen. Finger weg")
		"pult":
			if phase == "bereit":
				springen()
			elif phase == "laden":
				gemeldet.emit("Der Kern lädt noch: %d %%" % roundi(t / LADEN * 100.0))
			else:
				gemeldet.emit("Erst am Kursrechner ein Ziel wählen (M)")
	return true


func kursrechner(p: Vector3, blick: Vector3) -> bool:
	return _nah(p, blick) == "kurs" and heil("kurs")


func _entnehmen(n: String) -> void:
	var l: Loot = null
	if n == "kern" and stand.kern >= 0.0:
		l = kristall(stand.kern)
		stand.kern = -1.0
	elif n == "bank":
		var voll := range(3).filter(func(k: int) -> bool: return stand.bank[k] >= 0.0)
		voll.sort_custom(func(a: int, b: int) -> bool: return stand.bank[a] > stand.bank[b])
		if voll.size():
			l = kristall(stand.bank[voll[0]])
			stand.bank[voll[0]] = -1.0
	if l == null:
		gemeldet.emit(TITEL[n] + ": kein Kristall darin. Halt einen davor und lass los")
		return
	l.transform = r.global_transform * Transform3D(Basis.IDENTITY, (BAU[n][1] as Vector3) + (Vector3(0, 0, -1.4) if n == "kern" else Vector3(0.75, 0, 0)))
	feld.add_child(l)
	l.linear_velocity = r.tempo(l.global_position)
	gemeldet.emit("Kristall entnommen, %d %% geladen" % roundi(ladung_von(l) * 100.0))
	_zeigen()


## Kristall oder Karte in ein Geraet geben
func _nimmt(l: Loot, n: String) -> bool:
	if l.id == "sg_karte" and n == "kurs":
		var nr := ziel_von(l)
		if nr < 0:
			return false
		if not stand.karten.has(nr):
			stand.karten.push_back(nr)
		gemeldet.emit("Koordinaten gelesen: %s" % System.ORTE[nr].name)
	elif l.id == "sg_kristall" and n == "kern" and stand.kern < 0.0 and phase == "":
		stand.kern = ladung_von(l)
		gemeldet.emit("Kristall im Kern, %d %% geladen" % roundi(stand.kern * 100.0))
	elif l.id == "sg_kristall" and n == "bank" and stand.bank.has(-1.0):
		stand.bank[stand.bank.find(-1.0)] = ladung_von(l)
		gemeldet.emit("Kristall in der Bank. Sonnenlicht lädt ihn auf")
	else:
		return false
	if feld.player.held == l:
		feld.player.drop()
	l.queue_free()
	_zeigen()
	return true


## Losgelassen: Ist es nah genug an einem Geraet, nimmt das es an.
func losgelassen(l: RigidBody3D) -> void:
	if not _hat(l) or not da() or not r.drin(l.global_position):
		return
	var q := r.global_transform.affine_inverse() * l.global_position
	for n: String in BAU:
		if heil(n) and q.distance_to(BAU[n][1]) < 1.25 and _nimmt(l, n):
			return


# --- Springen ----------------------------------------------------------------------------------------

func springen() -> void:
	phase = "welle"
	t = 0.0
	stand.kern = maxf(0.0, stand.kern - kosten(feld.ort, ziel))
	_zeigen()


func _physics_process(dt: float) -> void:
	if not da():
		if phase != "heraus":
			return
	t += dt
	var p: Player = feld.player
	match phase:
		"", "laden", "bereit":
			_netz(dt)
			if phase == "":
				return
			if not heil("kern"):
				_entladen()
				return
			if phase == "laden" and t >= LADEN and (feld._auftrag < 0 or WorkerThreadPool.is_task_completed(feld._auftrag)):
				phase = "bereit"
				gemeldet.emit("Kern geladen. " + ("Zieh den Hebel am Sprungpult (B)" if heil("pult") else "Das Pult fehlt: Schließ den Kern kurz (B)"))
			var sog := minf(t / LADEN, 1.0) * 0.012 # nur ein Hauch: Sonst zoege er alles aus dem Viertel, dessen Spule fehlt
			var kern: Vector3 = r.global_transform * (BAU.kern[1] as Vector3)
			for l: Loot in Loot.all: # Loses treibt auf den Kern zu
				if not l.freeze and l != p.held and r.drin(l.global_position) and l.global_position.distance_to(kern) > 1.2:
					l.sleeping = false
					l.apply_central_force((kern - l.global_position).normalized() * sog * l.mass)
		"welle":
			if t >= WELLE:
				for l: Loot in Loot.all.duplicate(): # wo die Spule fehlt, bleibt alles zurueck
					if not l.freeze and l != p.held and r.drin(l.global_position) and ungedeckt(l.global_position):
						l.free()
				if feld.anselm or System.ORTE[ziel].mitte == "anselm":
					phase = "tunnel"
					ankunft = true
					feld.uebersetzen.emit(ziel)
				else:
					phase = "tunnel"
					t = 0.0
					feld.sprung_beginnen(ziel, r)
		"tunnel":
			if not ankunft and feld.reise.is_empty():
				phase = "heraus"
				t = 0.0
		"heraus":
			if t >= HERAUS:
				phase = ""
				ziel = -1


## Sonnenlicht ueber die Spulen in die Kristalle. Im Schatten des Planeten und ohne Spulen passiert nichts.
func _netz(dt: float) -> void:
	if Engine.get_physics_frames() % 30 != 0 or feld.himmel == null:
		return
	var je: float = dt * 30.0 * 0.005 * float(feld.himmel.licht) * clampf(System.ORTE[feld.ort].sonne, 0.4, 2.0) * spulen() / 4.0
	if stand.kern >= 0.0 and phase == "" and heil("kern"):
		stand.kern = minf(1.0, stand.kern + je)
	if heil("bank"):
		for k in 3:
			if stand.bank[k] >= 0.0:
				stand.bank[k] = minf(1.0, stand.bank[k] + je)
	_zeigen()


## Der geladene Kern wurde angeschnitten: alles im Raum fliegt weg, die Energie ist verloren.
func _entladen() -> void:
	var kern: Vector3 = r.global_transform * (BAU.kern[1] as Vector3)
	var wucht := minf(t / LADEN, 1.0) * 4.0
	for l: Loot in Loot.all:
		if not l.freeze and l != feld.player.held and r.drin(l.global_position):
			l.sleeping = false
			l.linear_velocity += (l.global_position - kern).normalized() * wucht
	if r.drin(feld.player.com):
		feld.player._impulse((feld.player.com - kern).normalized() * wucht * 6.0)
	Fx.sparks(kern, r.global_basis.y)
	stand.kern = -1.0 if stand.kern < 0.0 else 0.0
	phase = ""
	gemeldet.emit("Der Kern hat sich entladen")
	_kraft = 1.0


# --- Bild --------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	var soll := 0.0
	var front := 2.0
	match phase:
		"laden":
			soll = 0.12 * smoothstep(0.3, 1.0, t / LADEN)
		"bereit":
			soll = 0.14 + 0.03 * sin(t * 5.0)
		"welle":
			soll = lerpf(0.3, 1.0, smoothstep(0.0, WELLE, t))
			front = t / WELLE * 1.5
		"tunnel":
			soll = 0.62 if not ankunft else 1.0
		"heraus":
			soll = 1.0 - smoothstep(0.0, HERAUS, t)
	_kraft = lerpf(_kraft, soll, 1.0 - exp(-dt * (9.0 if phase != "" else 3.0)))
	_bild.visible = _kraft > 0.01
	_mat.set_shader_parameter("kraft", _kraft)
	_mat.set_shader_parameter("front", front)
	# Weiss blendet nur dort, wo die Welt gewechselt wird
	var blitz := 0.0
	if phase == "welle":
		blitz = smoothstep(WELLE - 0.35, WELLE, t)
	elif phase == "tunnel":
		blitz = 1.0 if ankunft else maxf(1.0 - smoothstep(0.0, 0.6, t), float(feld.reise.get("schluss", 0.0)))
	elif phase == "heraus":
		blitz = 1.0 - smoothstep(0.0, 0.7, t)
	_mat.set_shader_parameter("blitz", blitz)
	if not da():
		return
	_tunnel.visible = phase == "tunnel"
	if _tunnel.visible:
		_tunnel.global_transform = r.global_transform * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO)
	var bunt := phase in ["welle", "tunnel", "heraus"]
	_glut.light_color = Color.from_hsv(fposmod(t * 0.9, 1.0), 0.75, 1.0) if bunt else Color(0.55, 0.95, 0.95)
	_glut.light_energy = 3.0 if bunt else (minf(t / LADEN, 1.0) * 2.4 if phase in ["laden", "bereit"] else maxf(stand.kern, 0.0) * 0.35)
	if bunt: # ein farbiger Lichtring laeuft durch die Raeume
		_glut.position = Vector3(0, 0, lerpf(-4.3, 4.3, fposmod(t / WELLE, 1.0)))
	else:
		_glut.position = BAU.kern[1] + Vector3(0.2, 0.5, -1.1)
	_hebel.basis = Basis(Vector3.UP, deg_to_rad(-90.0)) * Basis(Vector3.RIGHT, lerpf(0.5, -0.5, smoothstep(0.0, 0.25, t) if phase == "welle" else (1.0 if phase == "tunnel" else 0.0)))
	_hebel.visible = heil("pult")
	for n in r.teile_da.get_children(): # das Licht im Schiff wird schwaecher, waehrend der Kern laedt
		if n is OmniLight3D and n.has_meta("e"):
			n.light_energy = float(n.get_meta("e")) * (1.0 if phase == "" else 1.0 - 0.65 * (minf(t / LADEN, 1.0) if phase == "laden" else 1.0))
