extends SceneTree
## Leute und Papiere pruefen: godot --headless --path . -s tools/postprobe.gd [-- lesen=TAGE] [saat=7]
const Markt := preload("res://markt.gd")
const Post := preload("res://post.gd")

var fehler := 0


func ok(t: String, b: bool) -> void:
	print(("  gut     " if b else "  FEHLER  ") + t)
	fehler += 0 if b else 1


func _init() -> void:
	var saat := 7
	var lesen := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("saat="): saat = int(a.trim_prefix("saat="))
		if a.begins_with("lesen="): lesen = int(a.trim_prefix("lesen="))
	Markt.neu(saat)
	var alle := {}
	var an := {}
	var n := lesen if lesen else 1500
	var t0 := Time.get_ticks_msec()
	for t in n:
		Markt._tag()
		for p: Dictionary in Post.papiere():
			if not alle.has(p.id):
				alle[p.id] = p.duplicate()
				if lesen:
					print("\nTag %d, %s: %s" % [p.tag, p.ort, p.titel])
					print("  " + "  ".join(PackedStringArray(p.felder.map(func(f: Array) -> String: return "%s: %s" % f))))
					for q: Array in p.posten: print("    %s  %s" % q)
					print("  " + String(p.vermerk).replace("\n", "\n  "))
		for q: Dictionary in Markt.stand.post.laeuft: an[q.id] = true
	print("\n%d Tage, %d Papiere, %d ms" % [n, alle.size(), Time.get_ticks_msec() - t0])
	if not lesen:
		var orte := {}
		for p: Dictionary in alle.values(): orte[p.ort] = int(orte.get(p.ort, 0)) + 1
		print("  je Ort ", orte)
		ok("kein offener Platzhalter", not alle.values().any(func(p: Dictionary) -> bool: return String(p.vermerk).contains("{")))
		ok("jedes Alltagsereignis kommt vor", an.size() == Post.daten().alltag.size())
		var texte := alle.values().map(func(p: Dictionary) -> String: return p.vermerk)
		var stumm := []
		for k: String in Post.daten().echo:
			if not Post.daten().echo[k].dann.any(func(q: Dictionary) -> bool: return q.text.any(func(x: String) -> bool: return texte.has(x))): stumm.push_back(k)
		ok("jedes Marktereignis bekommt Antwort %s" % [stumm], stumm.is_empty())
		ok("alle Faeden zu Ende", Post.daten().faeden.all(func(f: Dictionary) -> bool: return Markt.stand.post.faeden[f.id][0] == f.schritte.size()))
		var da := {}
		for f in DirAccess.get_files_at("res://data/schiffe"):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/schiffe/" + f))
			if d is Dictionary and d.has("raeume"): da[f.get_basename()] = d.raeume.map(func(q: Variant) -> String: return q[0] if q is Array else String(q.get("id", q.get("name", ""))))
		ok("jeder Raum gibt es", Post.daten().raum.keys().all(func(o: String) -> bool: return da.has(o) and Post.daten().raum[o] in da[o]))
		var s: Dictionary = Markt.stand.duplicate(true)
		var zwei := []
		for lauf in 2:
			Markt.stand = s.duplicate(true)
			for t in 60: Markt._tag(); Post.laufen()
			zwei.push_back(Markt.stand.post.papiere.map(func(p: Dictionary) -> String: return p.titel + p.vermerk))
		ok("nach dem Laden geht es gleich weiter", zwei[0] == zwei[1])
		print("  Stand der Post: %d Byte" % var_to_bytes(s.post).size())
		print("Fehler: %d" % fehler)
	quit(fehler)
