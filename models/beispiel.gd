extends RefCounted
## Vorlage fuer Modelldateien: ids() listet, build(id) baut.
static func ids() -> PackedStringArray:
	return ["energiezelle", "ventil", "platte"]

static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"energiezelle": _energiezelle(k)
		"ventil": _ventil(k)
		"platte": _platte(k)
	return k.recenter()

static func _energiezelle(k: MeshKit) -> void:
	k.mat(Color("6b7175"), 0.35, 0.5).cyl(0.032, 0.12, 24, 0.004)
	k.mat(Color("2f3437"), 0.1, 0.7)
	for y: float in [-0.052, 0.052]:
		k.push(Vector3(0, y, 0)).cyl(0.036, 0.018, 24, 0.004).pop()
	k.mat(Color("7fd3d0"), 0.0, 0.3, 1.0)
	for a in 3:
		k.push(Vector3.ZERO, Vector3(0, a * 120, 0)).box(Vector3(0.009, 0.058, 0.003), 0.001, Vector3(0, 0, 0.0325)).pop()
	k.mat(Color("b8913a"), 0.9, 0.3).push(Vector3(0, 0.066, 0)).cyl(0.012, 0.012, 16, 0.002).pop()
	k.mat(Color("d8d6cf"), 0.0, 0.7).push(Vector3(0.0, 0.0, 0.0), Vector3(0, 60, 0)).push(Vector3(0, 0, 0.0327)).label("KR-1", 0.012).pop().pop()

static func _ventil(k: MeshKit) -> void:
	k.mat(Color("7e8487"), 0.6, 0.5)
	k.push(Vector3.ZERO, Vector3(0, 0, 90)).lathe(PackedVector2Array([Vector2(0.022, -0.09), Vector2(0.04, -0.09), Vector2(0.04, -0.075), Vector2(0.027, -0.07), Vector2(0.03, -0.03), Vector2(0.042, 0), Vector2(0.03, 0.03), Vector2(0.027, 0.07), Vector2(0.04, 0.075), Vector2(0.04, 0.09), Vector2(0.022, 0.09), Vector2(0.022, -0.09)]), 24).pop()
	k.push(Vector3(0, 0.05, 0)).cyl(0.02, 0.05, 16, 0.003).pop()
	k.mat(Color("b0453a"), 0.1, 0.5).push(Vector3(0, 0.095, 0)).torus(0.05, 0.007, 28, 10)
	for a in 3:
		k.push(Vector3.ZERO, Vector3(0, a * 60, 0)).box(Vector3(0.1, 0.007, 0.01), 0.002).pop()
	k.pop()
	k.mat(Color("8a8580"), 0.7, 0.5)
	for s: float in [-1, 1]:
		for a in 6:
			var d := Vector2.from_angle(TAU * a / 6) * 0.034
			k.bolt(Vector3(s * 0.09, d.x, d.y), Vector3(s, 0, 0), 0.004)

static func _platte(k: MeshKit) -> void:
	k.mat(Color("8f969a"), 0.4, 0.55).box(Vector3(0.6, 0.6, 0.05), 0.01)
	k.mat(Color("c8743a"), 0.1, 0.6).box(Vector3(0.5, 0.12, 0.012), 0.004, Vector3(0, 0.17, 0.028))
	k.mat(Color("23282c"), 0.0, 0.8).push(Vector3(0, 0.17, 0.0345)).label("HBS HS-1", 0.06).pop()
	k.mat(Color("8a8580"), 0.8, 0.4)
	for x: float in [-0.26, 0.26]:
		for y: float in [-0.26, 0.26]:
			k.bolt(Vector3(x, y, 0.025), Vector3.BACK, 0.012)
	k.mat(Color("5f666b"), 0.5, 0.5).push(Vector3(0, -0.12, 0.03)).frame(MeshKit.round_rect(0.3, 0.2, 0.04), MeshKit.round_rect(0.22, 0.12, 0.02), 0.03).pop()
