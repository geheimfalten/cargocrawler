extends SceneTree
## Orbit -> Haendler -> Orbit mit echtem Szenenwechsel: Kommen Ladung, Geld und fehlende Beute richtig an?
## godot --headless --fixed-fps 60 --path . -s orbit/wechselprobe.gd
const Feld := preload("res://orbit/feld.gd")
const System := preload("res://orbit/system.gd")
var t := 0
var geld := 0
var n := 0
var orte := 0


func _initialize() -> void:
	change_scene_to_file("res://orbit/orbit.tscn")


func _im_schiff(m: Node) -> int:
	var a: Node3D = m.eigenes()
	return a.ladung.size() + Loot.all.filter(func(l: Loot) -> bool: return is_instance_valid(l) and not l.freeze and a.drin(l.global_position) and l.id != "h_turnbeutel").size() if a else -1


func _physics_process(_dt: float) -> bool:
	t += 1
	var m := current_scene
	if t == 60:
		m.hud.credits = 777
		var h: Node3D = m.level.koerper.filter(func(r: Node3D) -> bool: return System.BORD.get(r.bord, {}).has("haendler"))[0]
		n = _im_schiff(m)
		orte = m.level._quellen.size()
		m.p.teleport(h.global_position, h.global_basis)
	if t == 90:
		var s: Node3D = m.p.schiff
		print("wechsel: im Schiff %s, eigenes %s mit %d Stueck Ladung, Hinweis %s" % [s.titel if s else "-", m.eigenes().titel if m.eigenes() else "-", n, "da" if s and s.bord != "" and s.drin(m.p.com) else "FEHLT"])
		m.operate()
	if t == 200:
		print("wechsel: Szene %s, Geld %d, eingelagert %d, weg %d von %d" % [m.scene_file_path, m.hud.credits, Feld.fracht.size(), Feld.fort.size(), orte])
		m.wechseln("orbit")
	if t == 320:
		print("wechsel: zurueck in %s, Geld %d, Ladung im Schiff %d (vorher %d)" % [m.scene_file_path, m.hud.credits, _im_schiff(m), n])
		return true
	return false
