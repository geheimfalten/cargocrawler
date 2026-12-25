extends RefCounted
## Normteile fuer Modulvarianten: Anschluesse und Haltelaschen genau dort, wo der Steckbrief (data/module.json) sie nennt.
## So passt jede Ausfuehrung einer Modulart an dieselben Leitungen und Halterungen. Benutzen:
##   const N := preload("res://models/norm.gd")
##   N.anschluesse(k, "pumpe")          alle Stutzen und Stopfbuchsen, sie reichen von der Dichtflaeche 0.12 m ins Modul hinein
##   N.halter(k, "pumpe", farbe)        Laschen an allen Haltepunkten, 0.12 m gross, der Koerper muss sie beruehren
## Danach kein recenter(): Der Ursprung ist Teil der Norm.

const EISEN := Color("39444a")
const BLANK := Color("aab0ac")
const GUMMI := Color("1d2225")
const FARBE := {"kabel": Color("d9a92e"), "sprit": Color("c03a30"), "wasser": Color("2f7fb5")}

static var _arten := {}


static func art(name_: String) -> Dictionary:
	if _arten.is_empty():
		_arten = JSON.parse_string(FileAccess.get_file_as_string("res://data/module.json"))
	return _arten[name_]


static func _v(q: Array) -> Vector3:
	return Vector3(q[0], q[1], q[2])


## Alle Anschluesse der Modulart. tief: so weit reicht der Hals hinter die Dichtflaeche, stil: "norm" oder "alt" (Messing, Fluegelmuttern).
static func anschluesse(k: MeshKit, name_: String, tief := 0.12, stil := "norm") -> void:
	var a := art(name_)
	for x: String in a.anschluesse:
		var q: Dictionary = a.anschluesse[x]
		if q.art == "kabel":
			_buchse(k, _v(q.p), _v(q.n), tief, stil)
		else:
			_flansch(k, FARBE[q.art], _v(q.p), _v(q.n), tief, stil)


static func _buchse(k: MeshKit, p: Vector3, n: Vector3, tief: float, stil: String) -> void:
	var metall := Color("a07c3c") if stil == "alt" else EISEN
	k.push_dir(p, n)
	k.mat(metall, 0.7, 0.4).push(Vector3(0, -tief * 0.5 - 0.02, 0)).cyl(0.062, tief - 0.02, 8, 0.005).pop()
	k.mat(FARBE.kabel, 0.3, 0.5).push(Vector3(0, -0.028, 0)).cyl(0.052, 0.03, 16, 0.002).pop()
	k.mat(GUMMI, 0.0, 0.8).push(Vector3(0, -0.015, 0)).cyl(0.044, 0.03, 16, 0.002).pop()
	k.pop()


static func _flansch(k: MeshKit, c: Color, p: Vector3, n: Vector3, tief: float, stil: String) -> void:
	var metall := Color("a07c3c") if stil == "alt" else EISEN
	k.push_dir(p, n)
	k.mat(c, 0.2, 0.5).push(Vector3(0, -tief * 0.5 - 0.02, 0)).cyl(0.07, tief, 18, 0.003).pop()
	k.mat(metall, 0.6, 0.45).push(Vector3(0, -0.032, 0)).cyl(0.125, 0.044, 20, 0.004).pop()
	k.mat(c, 0.2, 0.5).push(Vector3(0, -0.012, 0)).cyl(0.088, 0.024, 20, 0.002).pop()
	for i in 6:
		var w := TAU * i / 6.0
		k.mat(BLANK, 0.8, 0.35).bolt(Vector3(cos(w) * 0.106, -0.011, sin(w) * 0.106), Vector3.UP, 0.01)
	k.pop()


## Laschen an den Haltepunkten, zur Mitte des Moduls hin.
static func halter(k: MeshKit, name_: String, c: Color, gross := 0.12) -> void:
	for h: Array in art(name_).halter:
		var p := _v(h)
		var hin := Vector3(-signf(p.x), -signf(p.y), 0) * gross * 0.3
		k.mat(c, 0.5, 0.5).box(Vector3(gross, gross, 0.05), 0.008, p + hin)
		k.mat(BLANK, 0.8, 0.35).bolt(p + hin + Vector3(0, 0, -0.025), Vector3.FORWARD, 0.014)
