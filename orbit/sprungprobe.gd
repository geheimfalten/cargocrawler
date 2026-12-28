extends SceneTree
## Sprungantrieb von vorn bis hinten: "$GODOT" --headless --fixed-fps 60 --path . -s orbit/sprungprobe.gd -- flug ort1 [ziel2] [bild] [spule]
## ziel0 und ort0: der Weg zur Anselm und zurück, dort wechselt die Szene.
## Kristall und Karte einlegen, laden, springen, ankommen. spule: vorher eine Feldspule entfernen. bild: mit Fenster, Fotos nach .tmp/
const Feld := preload("res://orbit/feld.gd")
const Sprung := preload("res://orbit/sprung.gd")
var m: Node
var t := 0
var stufe := 0
var seit := 0
var ziel := 2
var arg: PackedStringArray
var fehler := 0
var kisten := 0
var uhr := 0
var ruck := 0.0
var bilder := {}


func ok(text: String, gut: bool) -> void:
	fehler += int(not gut)
	print(("  ok      " if gut else "  FEHLER  ") + text)


func _initialize() -> void:
	arg = OS.get_cmdline_user_args()
	var main: GDScript = load("res://main.gd")
	main.ort = "orbit"
	main._davor = "orbit"
	for x in arg:
		if x.begins_with("ort") and x.substr(3).is_valid_int():
			Feld.ort = int(x.substr(3))
		if x.begins_with("ziel"):
			ziel = int(x.substr(4))
	m = load("res://orbit/orbit.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	set_deferred("current_scene", m)


func _foto(n: String) -> void:
	if arg.has("bild") and not bilder.has(n):
		bilder[n] = true
		root.get_texture().get_image().save_png("res://.tmp/sprung_%s.png" % n)


func _weiter() -> void:
	stufe += 1
	seit = t


func _hin(l: Node3D, at: Vector3, nach: Vector3) -> void:
	var r: Node3D = l.eigen
	var w: Vector3 = r.global_transform * at
	m.p.teleport(w, r.global_basis * Basis.looking_at(nach - at), r.tempo(w))
	m.cam.rot = r.global_basis * Basis.looking_at(nach - at)


func _an_bord() -> int:
	return Loot.all.filter(func(x: Loot) -> bool: return x.title == "Probekiste" and not x.freeze and m.feld.eigen.drin(x.global_position)).size()


func _physics_process(_d: float) -> bool:
	if not is_instance_valid(m) or m.is_queued_for_deletion() or not m.is_inside_tree(): # von oder zur Anselm wechselt die Szene
		m = current_scene
		if m:
			m.bot = true
		return false
	if m.p == null or not m.p.is_node_ready():
		return false
	t += 1
	var l: Node3D = m.feld
	var s: Node = l.sprung
	var p: Player = m.p
	var j := Time.get_ticks_usec()
	if stufe >= 3:
		ruck = maxf(ruck, (j - uhr) / 1000.0)
	uhr = j
	p.brake = true
	match stufe:
		0:
			if t == 5:
				ok("eigenes Schiff mit Antrieb da", s != null)
				if s == null:
					return true
				for n: String in Sprung.BAU:
					ok(n + " heil", s.heil(n))
				ok("vier Spulen", s.spulen() == 4)
				var orte := Loot.all.filter(func(x: Loot) -> bool: return x.id in ["sg_karte", "sg_kristall"])
				ok("Karten und Kristalle liegen am Ort (%s)" % ", ".join(orte.map(func(x: Loot) -> String: return x.title)), orte.size() == 2 + Sprung.karten_bei(l.ort).size())
				ok("jedes davon in einem Rumpf", orte.all(func(x: Loot) -> bool: return l.koerper.any(func(r: Node3D) -> bool: return r != l.eigen and (r.drin(x.global_position) or r.ladung.any(func(q: Array) -> bool: return q[0] == x)))))
				_hin(l, Vector3(0.7, 0.2, -1.4), Vector3(-1.72, 0, -1.3))
			if t == 40:
				_foto("kurs")
				ok("ohne Karte kein Sprung: " + l.losfliegen(ziel), s.phase == "" or Sprung.stand.karten.has(ziel))
				if s.phase == "":
					var k := Sprung.karte(ziel)
					k.position = l.eigen.global_transform * Vector3(-0.9, 0, -1.3)
					l.add_child(k)
					s.losgelassen(k)
					ok("Karte gelesen", Sprung.stand.karten.has(ziel))
				s.phase = ""
				Sprung.stand.kern = -1.0
				ok("ohne Kristall kein Sprung: " + l.losfliegen(ziel), s.phase == "")
				var x := Sprung.kristall(0.9)
				x.position = l.eigen.global_transform * Vector3(-1.3, -1.0, 0.2)
				l.add_child(x)
				s.losgelassen(x)
				ok("Kristall sitzt im Kern, %.2f" % Sprung.stand.kern, absf(Sprung.stand.kern - 0.9) < 0.02)
				Sprung.stand.bank = [0.2, 0.6, 1.0]
				s._zeigen()
				_hin(l, Vector3(0.9, 0.3, 0.2), Vector3(-1.5, -0.4, 1.3))
			if t == 70: # eine Kiste je Viertel
				for k in 4:
					var x := Loot.make("j_frachtkiste", "Probekiste", 6.0, 5)
					x.position = l.eigen.global_transform * Vector3(1.4 if k & 1 else -1.0, 1.3, 3.4 if k & 2 else -2.4)
					l.add_child(x)
					x.linear_velocity = l.eigen.tempo(x.position)
			if t == 100:
				_foto("kern")
				if arg.has("spule"):
					for q: Cutter.Solid in l.eigen.teile:
						if q.node.get_meta("sprung", "") == "spule0":
							l.cutter.loosen(q, Vector3.ZERO)
				_weiter()
		1:
			if t == seit + 20:
				ok("Spulen: %d" % s.spulen(), s.spulen() == (3 if arg.has("spule") else 4))
				ok("Kern lädt " + l.losfliegen(ziel), s.phase == "laden")
			if t > seit + 20 and s.phase == "bereit":
				kisten = _an_bord()
				ok("geladen nach %.0f s, %d Kisten an Bord" % [(t - seit) / 60.0, kisten], true)
				_hin(l, Vector3(0.2, -0.2, -0.2), Vector3(-1.45, -0.9, -0.2))
				_weiter()
			elif t > seit + 3000:
				ok("Kern wird fertig", false)
				return true
		2:
			if t == seit + 30:
				_foto("pult")
				ok("Hebel", s.bedienen(p.com, (l.eigen.global_transform * Sprung.BAU.pult[1] - p.com).normalized()) and s.phase == "welle")
				_hin(l, Vector3(-0.6, 0.1, 3.2), Vector3(0.6, 0, -2.0))
				_weiter()
		3:
			if s.phase == "welle" and s.t > 0.8:
				_foto("welle")
			if s.phase == "tunnel" and s.t > 1.6 and s.t < 3.0:
				_foto("tunnel")
				if s.t > 1.8:
					_hin(l, Vector3(-0.9, 0, 2.25), Vector3(2.2, 0, 2.25))
			if s.phase == "tunnel" and s.t > 2.6:
				_foto("luke")
			if s.phase == "heraus" and s.t > 0.6:
				_foto("heraus")
			if s.phase == "":
				ok("angekommen bei %s nach %.1f s, %d Schiffe, laengster Ruck %.0f ms" % [l.System.ORTE[l.ort].name, (t - seit) / 60.0, l.koerper.size(), ruck], l.ort == ziel)
				ok("an Bord vorher %d, jetzt %d" % [kisten, _an_bord()], _an_bord() < kisten if arg.has("spule") else _an_bord() == kisten)
				ok("Kern verbraucht: %.2f" % Sprung.stand.kern, Sprung.stand.kern < 0.9)
				ok("Marder noch an Bord", l.eigen.drin(p.com))
				_weiter()
			elif t > seit + 3600:
				ok("Ankunft", false)
				return true
		4:
			if t == seit + 60:
				var k0: float = Sprung.stand.kern
				set_meta("k0", k0)
			if t == seit + 660:
				print("  Sonne lädt in 10 s: +%.3f (Licht %.2f)" % [Sprung.stand.kern - float(get_meta("k0")), l.himmel.licht])
				_foto("danach")
				print("FERTIG, %d Fehler" % fehler)
				return true
	return false
