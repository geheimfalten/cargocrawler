class_name Figure
extends RefCounted
## Setzt die Netze des Schiffsmarders zusammen. Glieder zeigen von der Gelenkmitte nach -Y, Rumpfteile nach -Z.
## Die Modelle stehen in models/marder_*.gd, der Schwanz entsteht hier.

const FUR := Color("7a4e31")
## Alle Figuren, F3 oeffnet die Auswahl. Eine Datei mit bau() bringt eigene Masse mit, sonst gilt der Marder.
const ALLE := {
	"anzug": ["res://models/marder_kopf.gd", "res://models/marder_anzug_fein.gd"],
	"jung": ["res://models/figur_jung.gd"],
	"schneckenkatze": ["res://models/figur_schneckenkatze.gd"],
	"tier": ["res://models/marder_kopf_tier.gd", "res://models/marder_tier.gd"],
}
const UM := {"kopf": "head", "ohr_l": "ear_l", "ohr_r": "ear_r", "forearm_tool": "forearm_r"}
## Was die Auswahl (F3) zeigt. eng und halt stammen aus tools/lochprobe.gd: kleinstes Loch 0.60, 0.40 und 0.44 m,
## Gegenzug an der Wand 15, 5 und 25 m/s2. "tier" bleibt nur ueber `-- tier` erreichbar.
const WAHLBAR := ["anzug", "jung", "schneckenkatze"]
const STECKBRIEF := {
	"anzug": {"name": "Schiffsmarder", "art": "Bergungsmarder", "eng": 0.4, "halt": 0.6, "text": "Kräftig und erfahren. Reißt Lampen, Verteiler und Rechner mit den Pfoten ab und schleppt schwere Module."},
	"jung": {"name": "Pip", "art": "Fennek, vier Monate", "eng": 1.0, "halt": 0.22, "text": "Schnell und wendig, passt durch enge Schächte. Zu leicht zum Abreißen: Pip schneidet. Seine Ohren finden Beute hinter Wänden. Sein Greiffeld trägt ihn knapp einen Meter über dem Boden."},
	"schneckenkatze": {"name": "Mokka", "art": "Hafenschneckenkatze", "eng": 0.8, "halt": 1.0, "text": "Geduldig und zäh. Haftet dort, wo Sog und Lecks andere wegreißen. Ihr Haus fängt Stöße ab. Schwach im Abreißen, sicher im Schneiden."},
}
static var _wahl := ""
static var _fertig := {}


## Gewaehlte Figur. `-- jung`, `-- schneckenkatze` oder `-- tier` startet damit.
static func wahl() -> String:
	if _wahl == "":
		_wahl = "anzug"
		for a in OS.get_cmdline_user_args():
			if ALLE.has(a) and _da(a):
				_wahl = a
	return _wahl


static func nimm(id: String) -> void:
	if ALLE.has(id) and _da(id):
		_wahl = id


static func _da(id: String) -> bool:
	return (ALLE[id] as Array).all(func(f: String) -> bool: return ResourceLoader.exists(f))


static func bau_von(id: String) -> Koerperbau:
	var g: GDScript = load((ALLE[id] as Array)[0])
	return Koerperbau.aus(g.call("bau") if g and g.has_method("bau") else {})


## Alle Teile als Netze. Unterschiedliche Namen der Modelldateien werden hier vereinheitlicht.
static func parts(id := "anzug") -> Dictionary:
	if _fertig.has(id):
		return _fertig[id]
	var d := {}
	_fertig[id] = d
	for datei: String in ALLE[id]:
		var g: GDScript = load(datei)
		for q: String in g.ids():
			d[UM.get(q, q)] = (g.build(q) as MeshKit).commit()
	return d


## Gerader Schlauch, den tail.gdshader entlang der Schwanzpunkte biegt. x bleibt 0, y/z tragen den Radius.
static func schwanz_dick(bau: Koerperbau) -> float:
	var m := 0.0
	for x: float in bau.schwanz_dicke:
		m = maxf(m, x)
	return m if m > 0.0 else 0.08


static func _schwanz_r(bau: Koerperbau, t: float) -> float:
	var q := bau.schwanz_dicke
	if q.size() < 2: # buschige Rute des Marders
		return (0.036 + 0.05 * sin(PI * pow(t, 0.85) * 0.9)) * sqrt(clampf((1.0 - t) * 9.0, 0.0, 1.0))
	var x := t * (q.size() - 1)
	var i := mini(int(x), q.size() - 2)
	var r := cubic_interpolate(float(q[i]), float(q[i + 1]), float(q[maxi(i - 1, 0)]), float(q[mini(i + 2, q.size() - 1)]), x - i)
	return maxf(r, 0.002) * sqrt(clampf((1.0 - t) * 14.0, 0.0, 1.0)) # immer rund geschlossen


static func tail_tube(bau: Koerperbau) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 44
	var sides := 18
	for j in rings + 1:
		var t := float(j) / rings
		var r := _schwanz_r(bau, t)
		for k in sides + 1:
			var a := TAU * k / sides
			st.set_uv(Vector2(t, float(k) / sides))
			st.set_normal(Vector3(smoothstep(0.86, 1.0, t) * 1.5, cos(a), sin(a)).normalized())
			st.add_vertex(Vector3(0, cos(a) * r, sin(a) * r))
	for j in rings:
		for k in sides:
			var a := j * (sides + 1) + k
			for q: int in [a, a + 1, a + sides + 1, a + 1, a + sides + 2, a + sides + 1]:
				st.add_index(q)
	return st.commit()
