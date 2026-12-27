extends SceneTree
## Laeuft jede Figur ihren Weg im Bewegungsparcours bis ins Ziel? Ohne Fenster:
##   godot --headless --fixed-fps 60 --path . -s tools/parcoursprobe.gd -- [jung|schneckenkatze] [weg=anzug|jung|schneckenkatze] [renn] [versatz=N] [bild=ORDNER]
const WEGE := {
	"anzug": [Vector3(-4, 0, -7), Vector3(-4, 0, -19.5), Vector3(-5.2, 0, -21.6), Vector3(-5.2, 0, -24.6), Vector3(-5, -0.4, -26.5), Vector3(-5, 0.4, -29.1), Vector3(-5, 0, -32.5)],
	"jung": [Vector3(0, 0, -7.4), Vector3(0, 0, -12.1), Vector3(0.3, 0.7, -12.5), Vector3(0.3, 0.7, -17.2), Vector3(-0.3, 0, -17.6), Vector3(-0.3, 0, -22.5), Vector3(0, 0, -32.5)],
	"schneckenkatze": [Vector3(4, 0, -7), Vector3(4, -0.35, -11), Vector3(4, -0.35, -32.5)],
}
const SCHLUCHT := [Vector3(1.0, -0.8, -37), Vector3(2, -1.0, -44.5), Vector3(-2, 0.2, -52.5), Vector3(1, -1.2, -60.5), Vector3(0, 0, -67)]
var m: Node


func _initialize() -> void:
	var weg := Figure.wahl()
	var renn := false
	var bild := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("weg="): weg = a.trim_prefix("weg=")
		if a == "renn": renn = true
		if a.begins_with("bild="): bild = a.trim_prefix("bild=")
	m = load("res://parcours/parcours.tscn").instantiate()
	m.bot = true
	root.add_child(m)
	for k in 30: await physics_frame
	for a in OS.get_cmdline_user_args(): # versatz=N: etwas anders loslaufen
		if a.begins_with("versatz="):
			var q := float(a.trim_prefix("versatz="))
			m.p.teleport(m.START + Vector3(sin(q * 2.4), cos(q * 1.7), 0) * 0.25, Basis.IDENTITY)
	var pfad: Array = WEGE[weg] + SCHLUCHT
	var i := 0
	var t := 0
	var lang := 0
	var mut := 0
	while i < pfad.size() and t < 60 * 90 and lang < 60 * 25:
		var d: Vector3 = pfad[i] - m.p.com
		var fertig: bool = d.length() < (0.35 if i < WEGE[weg].size() else 1.0) or m.fertig
		if weg != "jung" and i < WEGE[weg].size(): fertig = fertig or m.p.com.z < pfad[i].z
		if fertig:
			print("   %5.1f s  Punkt %d bei %s" % [t / 60.0, i, m.p.com.snapped(Vector3.ONE * 0.1)])
			if bild != "": await _bild("%s/%s_%d.png" % [bild, weg, i])
			i += 1
			lang = 0
			continue
		var b := Basis.looking_at(d.normalized())
		m.cam.rot = m.cam.rot.orthonormalized().slerp(b, 0.15).orthonormalized()
		m.p.view = m.cam.rot
		m.p.move = m.cam.rot.inverse() * d.normalized()
		m.p.sprint = renn
		t += 1
		lang += 1
		if m.view.gemuet.zustand != mut:
			mut = m.view.gemuet.zustand
			print("   %5.1f s  Gemuet: %s" % [t / 60.0, Gemuet.NAMEN[mut]])
		await physics_frame
	for k in 5: await physics_frame
	print("== parcours %s, Weg %s: %s nach %.1f s, Stoesse %d, Ende %s" % [Figure.wahl(), weg, "IM ZIEL" if m.fertig else "HAENGT an Punkt %d" % i, m.zeit, m.stoesse, m.p.com.snapped(Vector3.ONE * 0.1)])
	quit()


func _bild(pfad: String) -> void:
	for k in 3: await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pfad)
