extends SceneTree
## Rechnet das Uhrwerk allein durch: godot --headless --path . -s orbit/uhrprobe.gd -- [stunden]
const Uhrwerk := preload("res://orbit/uhrwerk.gd")
const Feld := preload("res://orbit/feld.gd")


func _initialize() -> void:
	var arg := OS.get_cmdline_user_args()
	var std := int(arg[0]) if arg.size() else 6
	var dt := 1.0 / 30.0
	Feld.ort = int(arg[2]) if arg.size() > 2 else 0
	for samen: int in ([int(arg[1])] if arg.size() > 1 else [1, 2, 3]):
		var u: RefCounted = Feld.besetzen(samen)
		var h := {}
		var tief := {"max": 0.0, "lang": 0.0, "jetzt": 0.0}
		var weit := 0.0
		var hoch := 0.0
		var pause := 0.0
		var alt := {"z": 0.0}
		var warte := {}
		var schlimm := {}
		var paare := {}
		var gewartet := [0, 0]
		var vmax := 0.0
		u.gestossen.connect(func(_a: Variant, _b: Variant, stufe: int, v: float, _o: Vector3, _n: Vector3) -> void:
			var k := int(u.zeit / 3600.0)
			if not h.has(k):
				h[k] = [0, 0, 0]
			h[k][stufe] += 1
			alt["p"] = maxf(alt.get("p", 0.0), u.zeit - alt.z)
			alt.z = u.zeit)
		for t in std * 108000:
			# der Marder wechselt alle zwei Minuten das Schiff
			var bei: RefCounted = u.schiffe[(t / 3600) % u.schiffe.size()]
			u.ort = bei.lage * Vector3(bei.halb.x + 0.4, 0, bei.halb.z * 0.4)
			u.schritt(dt, bei)
			if t % 3600 == 0:
				u.ohne = 0.0
			schlimm[bei.name] = maxf(schlimm.get(bei.name, 0.0), u.ohne)
			if arg.size() > 3 and u.ohne > 45.0 and fmod(u.ohne, 15.0) < dt:
				var wer: Array = u.schiffe.filter(func(x: RefCounted) -> bool: return x.ziel == bei)
				print("   warten %.0f s auf %s (Ring %d): %s" % [u.ohne, bei.name, bei.ring, "; ".join(wer.map(func(x: RefCounted) -> String: return "%s kommt, noch %.0f m, Tempo %.1f, seitlich %.0f, noch %.0f s" % [x.name, Uhrwerk.bis_zu(x, u.ort), (x.v - bei.v).length(), (x.lage.origin - u.ort).dot((u.ort - bei.lage.origin).normalized()), x.bis - u.zeit]))])
			gewartet[0] += 1
			gewartet[1] += int(u.ohne > 0.0)
			if t % 6 == 0:
				var eng := 0.0
				for i in u.schiffe.size():
					var s: RefCounted = u.schiffe[i]
					weit = maxf(weit, Vector2(s.lage.origin.x, s.lage.origin.z / Uhrwerk.LANG).length())
					hoch = maxf(hoch, absf(s.lage.origin.y))
					vmax = maxf(vmax, s.v.length())
					for j in range(i + 1, u.schiffe.size()):
						if s.lage.origin.distance_to(u.schiffe[j].lage.origin) < s.halb.length() + u.schiffe[j].halb.length():
							var g: float = Uhrwerk.luecke(s, u.schiffe[j])[0]
							eng = minf(eng, g)
							if g < -0.4:
								var pn := "%s + %s" % [s.name, u.schiffe[j].name]
								var e: Array = paare.get(pn, [0.0, 0.0, ""])
								paare[pn] = [minf(e[0], g), e[1] + dt * 6.0, "Ziele %s/%s, gesperrt %s, abseits %.0f/%.0f" % [s.ziel.name if s.ziel else "-", u.schiffe[j].ziel.name if u.schiffe[j].ziel else "-", u._gesperrt(s, u.schiffe[j]), absf(s.r - Uhrwerk.ring(s.ring)), absf(u.schiffe[j].r - Uhrwerk.ring(u.schiffe[j].ring))] if g < e[0] else e[2]]
				tief.max = maxf(tief.max, -eng)
				tief.jetzt = tief.jetzt + dt * 6.0 if eng < -0.05 else 0.0
				tief.lang = maxf(tief.lang, tief.jetzt)
		print("Uhrwerk %d, %d h: Stoesse je Stunde [leicht, mittel, hart] %s, laengste Pause %.0f min" % [samen, std, h.values(), maxf(alt.get("p", 0.0), u.zeit - alt.z) / 60.0])
		print("   tiefstes Ineinander %.2f m, laengstens %.1f s | weiteste Ellipse %.0f m, hoechstens %.0f m hoch, schnellstes Schiff %.1f m/s | laengstes Warten %.0f s, etwas in Sprungweite in %d %% der Zeit | je Schiff %s" % [tief.max, tief.lang, weit, hoch, vmax, schlimm.values().max(), 100 - 100 * gewartet[1] / gewartet[0], schlimm.values().map(func(x: float) -> int: return roundi(x))])
		for pn: String in paare:
			print("   tiefstes bei %s: %.2f m, zusammen %.0f s, %s" % [pn, paare[pn][0], paare[pn][1], paare[pn][2]])
	quit()
