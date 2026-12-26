extends RefCounted
## Teile des Schneidpruefstands im Hangar (world/pruefstand.gd). Vorderseite zeigt nach -Z.

const STAHL := Color("7d868a")
const ROT := Color("b4532f")
const GELB := Color("d0a035")
const DUNKEL := Color("3a4044")


static func ids() -> PackedStringArray:
	return ["sp_gestell", "sp_platte", "sp_stange", "sp_panzer", "sp_scheibe", "sp_kiste"]


static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"sp_gestell": _gestell(k)
		"sp_platte":
			k.mat(STAHL, 0.6, 0.55).box(Vector3(1.2, 1.2, 0.04), 0.006)
			_rand(k, 0.6, -0.018, GELB)
		"sp_stange":
			k.mat(ROT, 0.4, 0.6).box(Vector3(1.3, 0.09, 0.09), 0.01)
			for x: float in [-0.2, 0.2]:
				k.mat(GELB, 0.2, 0.7).box(Vector3(0.05, 0.1, 0.1), 0.004, Vector3(x, 0, 0))
		"sp_panzer":
			k.mat(DUNKEL, 0.7, 0.5).box(Vector3(1.2, 1.2, 0.2), 0.015)
			_rand(k, 0.6, -0.098, ROT)
		"sp_scheibe":
			k.push_dir(Vector3.ZERO, Vector3.FORWARD)
			k.mat(STAHL, 0.6, 0.5).cyl(0.42, 0.04, 28, 0.005)
			k.mat(ROT, 0.2, 0.7).push(Vector3(0, 0.02, 0)).cyl(0.27, 0.012, 24, 0.002).pop()
			k.mat(GELB, 0.2, 0.7).push(Vector3(0, 0.03, 0)).cyl(0.12, 0.012, 20, 0.002).pop()
			k.pop()
		"sp_kiste":
			k.mat(ROT, 0.15, 0.7).box(Vector3(0.42, 0.26, 0.28), 0.015)
			k.mat(DUNKEL, 0.5, 0.5).box(Vector3(0.44, 0.03, 0.3), 0.005, Vector3(0, 0.06, 0))
			for x: float in [-0.12, 0.12]:
				k.mat(GELB, 0.4, 0.5).box(Vector3(0.05, 0.08, 0.02), 0.004, Vector3(x, 0.06, -0.152))
			k.mat(DUNKEL, 0.5, 0.5).box(Vector3(0.16, 0.025, 0.04), 0.006, Vector3(0, 0.14, 0))
	return k


## Farbstreifen rings um die Vorderseite
static func _rand(k: MeshKit, h: float, z: float, c: Color) -> void:
	k.mat(c, 0.2, 0.7)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(h * 2.0 - 0.06, 0.04, 0.014), 0.002, Vector3(0, s * (h - 0.05), z))
		k.box(Vector3(0.04, h * 2.0 - 0.16, 0.014), 0.002, Vector3(s * (h - 0.05), 0, z))


## Rahmen mit vier Armen bis zur Wand 0,75 m dahinter
static func _gestell(k: MeshKit) -> void:
	k.mat(DUNKEL, 0.6, 0.6)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(1.4, 0.06, 0.06), 0.006, Vector3(0, s * 0.67, 0))
		k.box(Vector3(0.06, 1.3, 0.06), 0.006, Vector3(s * 0.67, 0, 0))
		for t: float in [-1.0, 1.0]:
			k.box(Vector3(0.05, 0.05, 0.74), 0.005, Vector3(s * 0.67, t * 0.67, 0.38))
			k.box(Vector3(0.12, 0.12, 0.02), 0.003, Vector3(s * 0.67, t * 0.67, 0.745))
