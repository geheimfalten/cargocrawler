extends SceneTree
## Markt im Spiel: godot --path . -s tools/marktbild.gd -- ort=kraemer bilder=ORDNER [saat=7]
## Blaetter im Katalog, Preise an Waage und Kasse, Schlagzeile unterwegs.
const Markt := preload("res://markt.gd")
const Wert := preload("res://wert.gd")
var fehler := 0
var ordner := ""
var m: Node


func ok(t: String, gut: bool) -> void:
	fehler += 0 if gut else 1
	print(("  ok      " if gut else "  FEHLER  ") + t)


func bild(n: String) -> void:
	if ordner == "":
		return
	for f in 3:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [ordner, n])


func _initialize() -> void:
	var saat := 7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("bilder="):
			ordner = a.trim_prefix("bilder=")
		if a.begins_with("saat="):
			saat = int(a.trim_prefix("saat="))
	Markt.neu(saat)
	for k in 60:
		Markt._tag()
	_los()


func _los() -> void:
	m = load("res://main.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for f in 60:
		await physics_frame
	var l: Node = m.laden
	if l:
		var h: String = l.schiff
		var vorher := l.preis("f_pumpe") as int
		for k in 12:
			Markt._tag()
		ok("im Laden bleiben die Preise stehen", l.preis("f_pumpe") == vorher)
		for id: String in ["j_datapad", "f_pumpe", "r_kleinmotor", "frachtcontainer"]:
			var x := Loot.make(id if m.level.has_mesh(id) else "j_datapad", id, 1.0, int(Wert.tabelle()[id][0]))
			x.id = id
			x.is_module = Wert.gruppe(id) == "modul"
			var q: Array = l.schaetzen(x)
			ok("%s: Waage %d Cr wie Preisliste %d Cr, Regal %d Cr" % [Wert.tabelle()[id][3], q[0], Wert.ankaufpreis(id, h), l.preis(id)], absi(q[0] - Wert.ankaufpreis(id, h)) <= 1 and l.preis(id) >= q[0])
			print("     ", q[1])
			x.free()
		var g: String = Markt.daten().haendler[h].gueter.keys()[0]
		var alt: float = Markt.stand.laden[h][g]
		l.angebot = {"preis": 10, "schon": {g: 6}, "zeilen": [], "titel": "Probe", "teile": []}
		l.aufgelegt = Loot.make("j_datapad", "Probe", 1.0, 10)
		m.level.add_child(l.aufgelegt)
		l._annehmen()
		ok("Verkauftes kommt in sein Lager", is_equal_approx(Markt.stand.laden[h][g], alt + 6.0))
		print("     Leuchtband: ", l.werbung())
		if ordner != "" and l.kasse:
			var n: Node3D = l.kasse.node
			var d := n.global_basis.z.normalized()
			var k := Camera3D.new()
			k.fov = 40
			root.add_child(k)
			k.look_at_from_position(n.global_position - d * 1.25 + Vector3(0, 0.16, 0), n.global_position + Vector3(0, 0.16, 0))
			m.p.teleport(n.global_position - d * 3.2 + Vector3(0, -0.5, 0), Basis.looking_at(d), Vector3.ZERO)
			for f in 40:
				await physics_frame
			m.hud.visible = false
			k.make_current()
			await bild("0_kasse")
			var x := Loot.make("j_datapad", "Datapad mit Sprung", 0.4, 14)
			m.level.add_child(x)
			x.global_position = n.global_position - d * 2.0
			l._auflegen(x)
			for f in 130:
				await physics_frame
			await bild("0_waage")
			l.aufgelegt = null
			l.angebot = {}
			x.queue_free()
			m.hud.visible = true
			m.cam.make_current()
	var t0 := Markt.heute()
	var da := false
	for k in 40:
		da = Markt.laufen(Markt.TAG) != "" or da
	ok("die Uhr laeuft: %d Tage, Schlagzeile dabei" % (Markt.heute() - t0), Markt.heute() == t0 + 40 and da)
	var kat: Node = m.katalog
	var tag := Markt.heute()
	kat.auf(kat.nummer("markt_zeitung"))
	for q: Dictionary in kat.module.filter(func(x: Dictionary) -> bool: return x.has("markt")):
		kat.wahl = kat.nummer(q.id)
		kat._holen()
		for f in 4:
			await process_frame
		ok("%s passt aufs Blatt" % q.name, kat._ende <= kat._unten)
		await bild("1_" + q.id)
	ok("beim Lesen steht die Zeit", Markt.heute() == tag and Markt.laufen(0.0) == "")
	kat.wahl = kat.nummer("ort_kraemer")
	kat._holen()
	await bild("2_ort")
	ok("Haendlerblatt passt", kat._ende <= kat._unten)
	kat.zu()
	print("Fehler: %d" % fehler)
	quit(1 if fehler else 0)
