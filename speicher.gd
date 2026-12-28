class_name Speicher
extends RefCounted
## Der Spielstand auf der Festplatte: user://spielstand.res. Gespeichert wird bei jedem Ortswechsel und beim Beenden, geladen beim Start.
## Er enthaelt genau das, was auch einen Ortswechsel ueberlebt. Weiter geht es deshalb am Eingang des Orts, nicht an derselben Stelle.
## Pruefprogramme und Laeufe ohne Fenster lesen und schreiben nichts, ausser mit  -- speicher=DATEI.  Mit  -- neu  beginnt ein neues
## Spiel, der alte Stand bleibt als spielstand_alt.res liegen.

const FORM := 1                  ## hochzaehlen, wenn alte Dateien nicht mehr passen
const Datei := preload("res://spielstand.gd")
const HAUPT := "res://main.gd"
const FELDER := [["geld", HAUPT, "_stand"], ["davor", HAUPT, "_davor"], ["ort", HAUPT, "ort"], ["buch", "res://laden.gd", "buch"], ["markt", "res://markt.gd", "stand"],
	["gepaeck", "res://rucksack.gd", "gepaeck"], ["gefunden", "res://katalog.gd", "gefunden"], ["papiere", "res://katalog.gd", "papiere"],
	["programme", "res://zentrale.gd", "gemerkt"], ["automatik", "res://automat.gd", "gemerkt"],
	["aufruestung", "res://player/ausruestung.gd", "hat"], ["figur", "res://player/figure.gd", "_wahl"]]

static var pfad := ""            ## leer: nicht speichern
static var ende := false         ## nach dem naechsten Speichern das Spiel schliessen
static var _erst := true


## Gleich am Anfang jeder Spielszene, wenn die vorige schon weg ist. true: diese Szene nicht aufbauen.
static func tor(szene: Node) -> bool:
	if _erst:
		_erst = false
		return _start(szene)
	if pfad != "":
		schreiben(szene.scene_file_path)
	if ende:
		_still(szene)
		for q: String in ["schnitte", "fort", "eigen", "orbit"]: # gemerkte Netze muessen weg sein, bevor die Grafik abgebaut wird
			(load(HAUPT) as GDScript).get("_stand").erase(q)
		(load("res://rucksack.gd") as GDScript).set("gepaeck", {})
		szene.get_tree().quit()
	return ende


static func _start(szene: Node) -> bool:
	var args := OS.get_cmdline_user_args()
	var fremd := false
	for a in args:
		if a.begins_with("speicher="):
			pfad = a.trim_prefix("speicher=")
		fremd = fremd or a.begins_with("ort=") or a.begins_with("plan=") or a == "flug"
	if pfad == "":
		# nur das echte Spiel: mit Fenster, ohne Pruefskript, ohne ausgesuchten Ort
		if fremd or DisplayServer.get_name() == "headless" or Engine.get_main_loop().get_script() != null:
			return false
		pfad = "user://spielstand.res"
	szene.get_tree().auto_accept_quit = false
	if args.has("neu"):
		_beiseite("_alt")
		return false
	if not FileAccess.file_exists(pfad):
		return false
	var ziel := lesen()
	if ziel == "":
		_beiseite("_unlesbar")
		return false
	if ziel == szene.scene_file_path:
		return false
	_still(szene)
	szene.get_tree().change_scene_to_file.call_deferred(ziel)
	return true


static func _still(szene: Node) -> void:
	for f: Callable in [szene.set_process, szene.set_physics_process, szene.set_process_input, szene.set_process_unhandled_input]:
		f.call(false)


static func _beiseite(endung: String) -> void:
	if FileAccess.file_exists(pfad):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(pfad), ProjectSettings.globalize_path(pfad.get_basename() + endung + ".res"))


static func schreiben(szene: String) -> bool:
	var d := {"form": FORM, "szene": szene, "uhr": Time.get_ticks_msec()}
	for f: Array in FELDER:
		d[f[0]] = (load(f[1]) as GDScript).get(f[2])
	var s := Datei.new()
	s.daten = d
	# erst daneben schreiben, dann tauschen: ein Absturz mittendrin kostet nicht den alten Stand
	var neu := pfad.get_basename() + "_neu.res"
	var fehler := ResourceSaver.save(s, neu, ResourceSaver.FLAG_COMPRESS)
	if fehler == OK:
		fehler = DirAccess.rename_absolute(ProjectSettings.globalize_path(neu), ProjectSettings.globalize_path(pfad))
	if fehler != OK:
		push_error("Spielstand nicht gespeichert: %s" % error_string(fehler))
	return fehler == OK


## Liefert die Szene, in der es weitergeht, leer wenn die Datei nicht passt.
static func lesen() -> String:
	var s := ResourceLoader.load(pfad, "", ResourceLoader.CACHE_MODE_IGNORE)
	if s == null or s.get_script() != Datei or s.daten.get("form", 0) != FORM or not ResourceLoader.exists(s.daten.get("szene", "")):
		return ""
	var d: Dictionary = s.daten
	for f: Array in FELDER:
		if not d.has(f[0]):
			continue
		var g := load(f[1]) as GDScript
		if g.get(f[2]) is Array: # Listen mit festem Typ
			(g.get(f[2]) as Array).assign(d[f[0]])
		else:
			g.set(f[2], d[f[0]])
	_uhren(d, Time.get_ticks_msec() - int(d.uhr))
	return "res://orbit/orbit.tscn" if d.szene == "res://main.tscn" else d.szene # auch die Schiffe stehen jetzt im Orbit


## Haendler und Mondbasen rechnen mit der Zeit seit dem Start. Die Pause zwischen zwei Sitzungen zaehlt nicht.
static func _uhren(d: Dictionary, ms: int) -> void:
	for b: Dictionary in (d.buch as Dictionary).values():
		b.zeit = int(b.zeit) + ms
		for nr: int in b.weg:
			b.weg[nr] = int(b.weg[nr]) + ms
	for m: Dictionary in (d.geld.get("orbit", {}).get("anlagen", {}) as Dictionary).values():
		m.uhr = float(m.uhr) + ms / 1000.0
