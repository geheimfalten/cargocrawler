extends RefCounted
## Wasserhalle: schlichter Pruefraum, sehr viel Wasser, zwei Schwallwaende. Wasser und Schwung: world/wasserschwung.gd
## Innen 14 x 6 x 6 m, Boden y = 0. Start der Figur mittig

const RAUM := "wasserhalle"
const HX := 7.0
const HZ := 3.0
const H := 6.0
const T := 0.2
const SCHWALL_X := 2.4               ## Schwallwaende bei -x und +x
const DICK := 0.12
const WAND := Color("7f8f92")
const HELL := Color("a3adab")
const BODEN := Color("3a4a50")
const BLAU := Color("2f6f86")
const GELB := Color("efbd43")

var w: Neubau
var glatt: Material


static func namen() -> Dictionary:
	return {"wh_boden": "Hallenboden", "wh_decke": "Hallendecke", "wh_wand": "Hallenwand", "wh_schwall": "Schwallwand", "wh_schalter": "Schwungschalter", "wh_licht": "Hallenleuchte", "wh_": "Teil der Wasserhalle"}


func bauen(werft: Neubau) -> void:
	w = werft
	w.plan.d.titel = "WASSERHALLE · Schwallversuch"
	w.start = Vector3(0, 1.6, 2.0)
	w.set_meta("wasser_most", preload("res://world/wasserschwung.gd").TEILCHEN)
	var s := Neubau.Baustil.new()
	s.licht = Color("f1fbff")
	s.lichtenergie = 2.6
	s.lichtweite = 8.5
	w.stil = s
	glatt = w.glattmaterial(0.80, 0.03, 0.03)
	var innen := AABB(Vector3(-HX, 0, -HZ), Vector3(2 * HX, H, 2 * HZ))
	w._cell(RAUM, innen.position, innen.end, "kabine")
	w.plan.d.raeume.push_back([RAUM, "Wasserhalle", -HX, 0.0, -HZ, HX, H, HZ, "kabine"])
	_platte("wh_boden", Vector3(-HX - T, -T, -HZ - T), Vector3(HX + T, 0, HZ + T), BODEN, true)
	_platte("wh_decke", Vector3(-HX - T, H, -HZ - T), Vector3(HX + T, H + T, HZ + T), HELL)
	_platte("wh_wand_bb", Vector3(-HX - T + 0.012, -0.006, -HZ - T + 0.03), Vector3(-HX, H + 0.006, HZ + T - 0.03), BLAU)
	_platte("wh_wand_sb", Vector3(HX, -0.006, -HZ - T + 0.03), Vector3(HX + T - 0.012, H + 0.006, HZ + T - 0.03), BLAU)
	_platte("wh_wand_vorn", Vector3(-HX - 0.006, -0.006, -HZ - T + 0.012), Vector3(HX + 0.006, H + 0.006, -HZ), WAND)
	_platte("wh_wand_hinten", Vector3(-HX - 0.006, -0.006, HZ), Vector3(HX + 0.006, H + 0.006, HZ + T - 0.012), WAND)
	for k in 2:
		_schwallwand("wh_schwall_%s" % ["bb", "sb"][k], SCHWALL_X * (k * 2 - 1))
	for x: float in [-4.7, 0.0, 4.7]:
		for z: float in [-1.4, 1.4]:
			w.deckenlicht("wh_licht_%d_%d" % [roundi(x + 5), roundi(z + 2)], RAUM, innen, Vector3(x, 0, z))
	_schalter()


func _platte(id: String, a: Vector3, b: Vector3, c: Color, wurzel := false) -> void:
	var f := func(z: float) -> PackedVector3Array: return PackedVector3Array([Vector3(a.x, a.y, z), Vector3(b.x, a.y, z), Vector3(b.x, b.y, z), Vector3(a.x, b.y, z)])
	w.ringplatte(id, f.call(a.z), f.call(b.z), c, RAUM, glatt, wurzel)


## Drei Riegel, dazwischen Pfosten: vier Durchlaesse zu 1.65 m
func _schwallwand(id: String, x: float) -> void:
	var y := [0.0, 0.9, 2.55, 3.45, 5.1, H]
	for k in 3:
		w.block("%s_riegel_%d" % [id, k], AABB(Vector3(x - DICK * 0.5, y[k * 2], -HZ), Vector3(DICK, y[k * 2 + 1] - y[k * 2], 2 * HZ)), GELB if k == 1 else HELL, RAUM, 0.02, true, "", glatt)
	for k in 2:
		for j in 3:
			var z: float = [-HZ, -0.45, HZ - 0.9][j]
			w.block("%s_pfosten_%d_%d" % [id, k, j], AABB(Vector3(x - DICK * 0.42, y[k * 2 + 1] - 0.006, z), Vector3(DICK * 0.84, 1.662, 0.9)), HELL, RAUM, 0.012, true, "", glatt)


func _schalter() -> void:
	var k := MeshKit.new()
	k.mat(BODEN, 0.4, 0.5).box(Vector3(0.62, 0.8, 0.2), 0.03)
	k.mat(GELB, 0.2, 0.5).box(Vector3(0.44, 0.3, 0.06), 0.02, Vector3(0, 0.16, -0.12))
	k.mat(Color("6ee6d2"), 0.1, 0.3, 0.8).box(Vector3(0.34, 0.08, 0.04), 0.01, Vector3(0, -0.18, -0.11))
	w.netzteil("wh_schalter", k, Vector3(0, 1.4, HZ - 0.096), Basis.IDENTITY, RAUM, glatt)
	w.dinge["technik|wh_schalter"] = w.bauteil("wh_schalter")
	w.geraet({"n": "wh_schalter", "t": "Schwungschalter", "steht": "wh_schalter", "braucht": {}, "gibt": {}, "pult": "schalter"})
