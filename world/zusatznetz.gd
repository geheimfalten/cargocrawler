class_name Zusatznetz
extends Node
## Technik, die ein Level nachtraeglich ans Bordnetz haengt, an beliebigem Ort: Kabelstrecken ueber mehrere Sektionen, Verteiler,
## Luefter mit Stroemung, Schleusen, die nur mit Strom aufgehen. Alles laesst sich schneiden, jedes Kabel kappen und flicken.
##   var z := Zusatznetz.neu(self)                    vor sight.setup() und cutter.setup()
##   z.kabel("s_hinten", "heck", [Punkte])            von einem Anschluss des Bordnetzes zu einem neuen
##   z.luefter("luefter_heck", "heck", mitte, achse, 1.6, raum)
##   z.schleuse("schleuse_bruecke", "bruecke", mitte, achse, raum)
##   z.verteiler("v_heck", "heck", Transform, raum, [Raeume mit Lampen])
##   z.anschliessen()                                 nach _netz(), vor Nachruestung.nachher()

const SCHWER := 12.0                  ## ab so vielen kg klemmt ein Teil den Luefter fest
const LAUF := 9.0                     ## rad/s bei voller Drehzahl. Schneller springen die sechs Fluegel bei 30 Bildern/s scheinbar rueckwaerts
const SCHLIEREN := 5                  ## durchsichtige Nachbilder: Bewegungsunschaerfe
const ARTEN := {
	"luefter": {"titel": "Lüfter", "last": 18.0, "rang": 60, "einstellungen": {"Drehzahl": {"stufen": ["aus", "halb", "voll"], "folge": ["steht, der Schacht ist frei", "zieht spürbar, 18 kW", "reißt alles mit, 18 kW"], "start": 2}}},
	"schleuse": {"titel": "Schleuse", "last": 3.0, "rang": 22, "einstellungen": {"Tür": {"stufen": ["zu", "auf"], "folge": ["bleibt geschlossen", "geht auf, sobald Strom da ist"], "start": 1}}},
	"verteiler": {"titel": "Verteiler", "last": 2.0, "rang": 5, "einstellungen": {"Raumstrom": {"stufen": ["aus", "ein"], "folge": ["Licht aus, was daran hängt, steht", "Licht und Geräte laufen"], "start": 1, "an": true}}}}

class Teil:
	var name := ""
	var art := ""
	var strom := ""
	var xf: Transform3D
	var gross := 1.0
	var raum := ""
	var node: Node3D
	var titel := ""
	var licht: Array = []
	var geraet: Netz.Geraet
	var rotor: AnimatableBody3D
	var schlieren: Array[MeshInstance3D] = []
	var feld: Forces
	var tempo := 0.0                  ## 0 steht, 1 volle Drehzahl
	var fluegel: Array[AnimatableBody3D] = []
	var auf := 0.0
	var stoss := 0.0

var level: Level
var teile: Array[Teil] = []


static func neu(l: Level) -> Zusatznetz:
	var z := Zusatznetz.new()
	z.level = l
	l.add_child(z)
	return z


## Stromkabel in einzelnen Stuecken, damit es sich an jeder Stelle kappen und flicken laesst.
func kabel(von: String, nach: String, weg: Array, r := 0.05, medium := "strom", raum := "") -> void:
	var s := level.netz.strang(medium, von, nach, r)
	for k in weg.size() - 1:
		var a: Vector3 = weg[k]
		var b: Vector3 = weg[k + 1]
		var zahl := maxi(1, ceili(a.distance_to(b) / 3.0))
		for i in zahl:
			var p := a.lerp(b, float(i) / zahl)
			var q := a.lerp(b, float(i + 1) / zahl)
			var wo := raum if raum != "" else level.zwischenraum((p + q) * 0.5)
			s.wege.push_back([p, q])
			s.raeume.push_back(wo)
			s.teile.push_back(level.leitung(p, q, r, medium, false, wo))


## achse: in diese Richtung blaest er. gross: Kantenlaenge des Schachts.
func luefter(name_: String, strom: String, mitte: Vector3, achse: Vector3, gross := 1.6, raum := "", titel := "Schachtlüfter") -> Teil:
	return _teil("luefter", name_, strom, Transform3D(_blick(achse), mitte), raum, titel, "lu_rahmen", gross / 2.4)


## achse: quer durch die Tuer.
func schleuse(name_: String, strom: String, mitte: Vector3, achse: Vector3, raum := "", titel := "Schleuse") -> Teil:
	return _teil("schleuse", name_, strom, Transform3D(_blick(achse), mitte), raum, titel, "lu_schottrahmen", 1.0)


func verteiler(name_: String, strom: String, xf: Transform3D, raum: String, licht: Array = [], titel := "Verteiler") -> Teil:
	var t := _teil("verteiler", name_, strom, xf, raum, titel, "f_verteiler", 1.0)
	t.licht = licht
	return t


static func _blick(achse: Vector3) -> Basis:
	return Basis.looking_at(achse, Vector3.UP if absf(achse.normalized().y) < 0.95 else Vector3.RIGHT)


func _teil(art: String, name_: String, strom: String, xf: Transform3D, raum: String, titel: String, modell: String, gross: float) -> Teil:
	var t := Teil.new()
	t.art = art
	t.name = name_
	t.strom = strom
	t.xf = xf
	t.raum = raum
	t.titel = titel
	t.gross = gross
	t.node = level.stueck(modell, xf, Vector3.ONE * gross, raum, "", true, Look.variant(0.9).duplicate())
	if level.trag:
		level.trag.tie(t.node, null, xf.origin)
	teile.push_back(t)
	return t


func anschliessen() -> void:
	var werk := level.netz as Stellwerk
	for t in teile:
		var g := level.netz.geraet(t.name, t.titel)
		g.braucht = {"strom": t.strom}
		g.node = t.node
		g.koerper = true
		g.licht = t.licht
		t.geraet = g
		if t.licht.size():
			g.folgt = level._licht_folgt.bind(g)
		if t.art == "luefter":
			t.rotor = _beweglich("lu_rotor", t, t.xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.11) * t.gross))
			t.rotor.set_meta("achse", true)
			_schlieren(t)
			var lang := 4.5 * t.gross * 1.5
			t.feld = Forces.make(Forces.Kind.JET, t.xf.translated_local(Vector3(0, 0, -lang * 0.35)), Vector3(1.15 * t.gross, 1.15 * t.gross, lang), 0.0)
			level.add_child(t.feld)
		elif t.art == "schleuse":
			for k in 2:
				t.fluegel.push_back(_beweglich("lu_schott", t, t.xf))
			_schieben(t)
		if werk:
			werk.anlegen(g, t.art, ARTEN[t.art])
			level.pulte.push_back({"node": t.node, "geraet": g})
	level.netz._alt = ""
	level.netz.rechnen()


func _beweglich(modell: String, t: Teil, xf: Transform3D) -> AnimatableBody3D:
	var n := AnimatableBody3D.new()
	n.sync_to_physics = false
	n.collision_layer = Player.LAYER_WORLD
	n.collision_mask = 0
	var vorlage := level.stueck(modell, xf, Vector3.ONE * t.gross, t.raum, "", false)
	var m := vorlage.get_child(0) as MeshInstance3D
	vorlage.remove_child(m)
	vorlage.queue_free()
	var c := CollisionShape3D.new()
	c.shape = Slicer.exact(m.mesh.get_faces())
	n.add_child(c)
	n.add_child(m)
	n.transform = xf
	n.set_meta("was", modell)
	n.set_meta("raum", t.raum)
	level.add_child(n)
	level.sight.add(n, t.raum)
	level.cutter._register(n, m)
	return n


var _bild := 1.0 / 60.0               ## s je Bild, geglaettet


func _schlieren(t: Teil) -> void:
	var m: MeshInstance3D = null
	for c in t.rotor.get_children():
		if c is MeshInstance3D:
			m = c
	for k in SCHLIEREN:
		var stoff := StandardMaterial3D.new()
		stoff.vertex_color_use_as_albedo = true
		stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stoff.albedo_color = Color(1, 1, 1, 0.42 * (1.0 - float(k) / SCHLIEREN))
		stoff.roughness = 0.7
		var s := MeshInstance3D.new()
		s.mesh = m.mesh
		s.material_override = stoff
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.visibility_range_end = 25.0
		s.visible = false
		t.rotor.add_child(s)
		t.schlieren.push_back(s)
	t.rotor.move_child(m, -1) # der Schneider sucht das Netz hinten


func _physics_process(dt: float) -> void:
	for t in teile:
		if t.geraet == null:
			continue
		if t.art == "luefter":
			_drehen(t, dt)
		elif t.art == "schleuse":
			_oeffnen(t, dt)


func _stufe(t: Teil, einstellung: String, sonst: int) -> int:
	return (level.netz as Stellwerk).stufe(t.name, einstellung, sonst) if level.netz is Stellwerk else sonst


func _drehen(t: Teil, dt: float) -> void:
	var g := t.geraet
	if not is_instance_valid(t.rotor) or t.rotor.is_queued_for_deletion(): # Rotor zerschnitten
		if is_instance_valid(t.feld):
			t.feld.queue_free()
		if g.sperre == "":
			g.sperre = "Rotor fehlt"
			level.netz.rechnen()
		return
	var hinein := t.rotor.global_transform.affine_inverse()
	var r := 1.05 * t.gross
	var klemmt := false
	for l in Loot.all:
		if l.freeze:
			continue
		var p := hinein * l.global_position
		if absf(p.z) > 0.3 + l.size * 0.4 or Vector2(p.x, p.y).length() > r:
			continue
		if l.mass >= SCHWER:
			klemmt = true
			if t.tempo > 0.1:
				Fx.sparks(l.global_position, t.xf.basis.z)
				l.linear_velocity *= 0.2
		elif t.tempo > 0.2: # Leichtes schlaegt er weg
			l.apply_central_impulse(-t.xf.basis.z * l.mass * 5.0 * t.tempo)
	if klemmt != (g.sperre == "blockiert"):
		g.sperre = "blockiert" if klemmt else ""
		level.netz.rechnen()
	var ziel: float = [0.0, 0.5, 1.0][_stufe(t, "Drehzahl", 2)] if g.laeuft else 0.0
	t.tempo = move_toward(t.tempo, ziel, dt * (4.0 if klemmt else 0.35)) # laeuft lange aus, wenn der Strom fehlt
	t.rotor.rotate_object_local(Vector3.BACK, LAUF * t.tempo * dt)
	_bild = lerpf(_bild, clampf(1.0 / maxf(Engine.get_frames_per_second(), 1.0), 0.008, 0.06), 0.05)
	var weit := LAUF * t.tempo * _bild # Winkel je Bild, die Nachbilder fuellen ihn
	for k in t.schlieren.size():
		var s := t.schlieren[k]
		s.visible = t.tempo > 0.12
		s.rotation.z = -weit * 1.15 * (k + 1) / t.schlieren.size()
	t.feld.strength = 11.0 * t.tempo
	t.stoss = maxf(0.0, t.stoss - dt)
	var pl := level.player
	if pl and t.tempo > 0.25 and t.stoss == 0.0:
		var p := hinein * pl.chest.global_position
		if absf(p.z) < 0.45 and Vector2(p.x, p.y).length() < r:
			pl._impulse(-t.xf.basis.z * 260.0 * t.tempo)
			t.stoss = 0.8


## Ohne Strom bleibt sie, wie sie ist. Mit Strom faehrt sie in die eingestellte Lage.
func _oeffnen(t: Teil, dt: float) -> void:
	if not t.geraet.laeuft:
		return
	var ziel := float(_stufe(t, "Tür", 1))
	if t.auf != ziel:
		t.auf = move_toward(t.auf, ziel, dt * 0.5)
		_schieben(t)


func _schieben(t: Teil) -> void:
	for k in t.fluegel.size():
		var n := t.fluegel[k]
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			continue
		var z := 1.0 if k == 0 else -1.0 # der zweite Fluegel ist gespiegelt gedreht
		n.transform = t.xf * Transform3D(Basis(Vector3.UP, 0.0 if k == 0 else PI), Vector3(-z * (0.43 + t.auf * 0.82), 0, 0))
		for s in level.cutter.fixed:
			if s.node == n:
				s.box = s.mi.global_transform * s.mi.mesh.get_aabb()
