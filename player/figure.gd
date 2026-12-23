class_name Figure
extends RefCounted
## Baut die Koerperteile des Schiffsmarders. Glieder zeigen von der Gelenkmitte nach -Y, Rumpfteile nach -Z.

const FUR := Color("7a4e31")
const FUR_DARK := Color("3d2a20")
const CREAM := Color("e6cfa6")
const SUIT := Color("cfcbbd")
const UNDER := Color("2b3036")
const ORANGE := Color("d0632f")
const STEEL := Color("8a9196")
const GLOW := Color("7fd3d0")


static func parts() -> Dictionary:
	return {
		"chest": _chest(), "waist": _waist(), "pelvis": _pelvis(), "neck": _neck(), "head": _head(),
		"ear_l": _ear(-1.0), "ear_r": _ear(1.0), "lid": _lid(),
		"arm": _upper(0.34, 0.06, 0.047), "forearm": _lower(0.34, 0.046, 0.036, false), "forearm_tool": _lower(0.34, 0.046, 0.036, true),
		"thigh": _upper(0.38, 0.078, 0.055), "shin": _lower(0.38, 0.053, 0.038, false),
		"hand_l": _paw(-1.0, 1.0), "hand_r": _paw(1.0, 1.0), "foot_l": _paw(-1.0, 1.2), "foot_r": _paw(1.0, 1.2),
		"flame": _flame(),
	}


static func _done(k: MeshKit) -> ArrayMesh:
	return k.commit()


static func _chest() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(UNDER, 0.0, 0.85).ellipsoid(Vector3(0.158, 0.148, 0.26), 24, 16)
	# Brustpanzer als Schale um die Laengsachse
	k.mat(SUIT, 0.05, 0.5)
	k.push(Vector3.ZERO, Vector3(-90, 0, 0)).lathe(PackedVector2Array([
		Vector2(0.142, -0.145), Vector2(0.158, -0.14), Vector2(0.174, -0.06), Vector2(0.177, 0.04), Vector2(0.162, 0.13),
		Vector2(0.128, 0.2), Vector2(0.112, 0.21), Vector2(0.104, 0.2)]), 32).pop()
	k.mat(ORANGE, 0.05, 0.5).push(Vector3(0, 0, 0.142), Vector3(90, 0, 0)).torus(0.151, 0.011, 32, 8).pop()
	k.mat(UNDER, 0.1, 0.7).push(Vector3(0, 0.012, -0.212), Vector3(90, 0, 0)).torus(0.1, 0.02, 28, 10).pop()
	k.mat(ORANGE, 0.05, 0.5)
	for s: float in [-1, 1]:
		k.push(Vector3(s * 0.082, -0.146, -0.02), Vector3(0, 0, s * 29)).box(Vector3(0.022, 0.012, 0.15), 0.004).pop()
	# Schulterkappen
	for s: float in [-1, 1]:
		k.mat(UNDER, 0.0, 0.8).push(Vector3(s * 0.15, -0.03, -0.1)).sphere(0.068, 16, 10).pop()
		k.mat(SUIT, 0.05, 0.5).push(Vector3(s * 0.162, -0.008, -0.1), Vector3(0, 0, -s * 58)).lathe(PackedVector2Array([Vector2(0.076, -0.012), Vector2(0.08, 0.0), Vector2(0.07, 0.036), Vector2(0.044, 0.062), Vector2(0.0, 0.072)]), 20).pop()
	# Rueckenschub: klein, zwei schlanke Tanks und Mittelstueck
	k.mat(STEEL, 0.5, 0.45).box(Vector3(0.12, 0.05, 0.2), 0.014, Vector3(0, 0.186, 0.01))
	k.mat(ORANGE, 0.05, 0.45).box(Vector3(0.076, 0.012, 0.09), 0.004, Vector3(0, 0.213, -0.028))
	k.mat(UNDER, 0.0, 0.8).push(Vector3(0, 0.2196, -0.028), Vector3(-90, 0, 0)).label("RS-0", 0.018).pop()
	for s: float in [-1, 1]:
		k.mat(SUIT, 0.1, 0.4).push(Vector3(s * 0.092, 0.178, 0.0), Vector3(90, 0, 0)).lathe(PackedVector2Array([Vector2(0.0, -0.135), Vector2(0.022, -0.13), Vector2(0.036, -0.112), Vector2(0.04, -0.09), Vector2(0.04, 0.09), Vector2(0.034, 0.112), Vector2(0.024, 0.122), Vector2(0.0, 0.124)]), 20).pop()
		k.mat(STEEL, 0.7, 0.35)
		for z: float in [-0.055, 0.06]:
			k.push(Vector3(s * 0.092, 0.178, z), Vector3(90, 0, 0)).torus(0.041, 0.0055, 20, 6).pop()
		k.mat(Color("3a3530"), 0.8, 0.4).push(Vector3(s * 0.092, 0.178, 0.148), Vector3(90, 0, 0)).lathe(PackedVector2Array([Vector2(0.015, -0.028), Vector2(0.03, 0.028), Vector2(0.026, 0.028), Vector2(0.011, -0.02), Vector2(0.0, -0.02)]), 16).pop()
		k.mat(UNDER, 0.0, 0.7).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(s * 0.05, 0.2, -0.07), Vector3(s * 0.07, 0.205, -0.13), Vector3(s * 0.1, 0.13, -0.16), Vector3(s * 0.11, 0.07, -0.16)]), 4), 0.009, 8)
	return _done(k)


static func _waist() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(UNDER, 0.0, 0.85).ellipsoid(Vector3(0.126, 0.118, 0.105), 20, 12)
	k.mat(Color("3a4148"), 0.0, 0.8)
	for z: float in [-0.04, 0.0, 0.04]:
		k.push(Vector3(0, 0, z), Vector3(90, 0, 0)).torus(0.119 - absf(z) * 0.2, 0.0115, 24, 8).pop()
	return _done(k)


static func _pelvis() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(UNDER, 0.0, 0.85).ellipsoid(Vector3(0.138, 0.13, 0.2), 24, 14)
	k.mat(SUIT, 0.05, 0.5).push(Vector3(0, 0, -0.02), Vector3(-90, 0, 0)).lathe(PackedVector2Array([Vector2(0.128, -0.1), Vector2(0.146, -0.094), Vector2(0.153, 0.0), Vector2(0.143, 0.085), Vector2(0.126, 0.092)]), 28).pop()
	k.mat(ORANGE, 0.05, 0.5).push(Vector3(0, 0, -0.108), Vector3(90, 0, 0)).torus(0.137, 0.012, 28, 8).pop()
	k.mat(FUR, 0.0, 0.95).push(Vector3(0, 0.035, 0.175)).ellipsoid(Vector3(0.05, 0.05, 0.07), 14, 10).pop()
	for s: float in [-1, 1]:
		k.mat(UNDER, 0.0, 0.8).push(Vector3(s * 0.112, -0.03, 0.05)).sphere(0.08, 16, 10).pop()
		k.mat(Color("6b6f5e"), 0.0, 0.8).box(Vector3(0.036, 0.07, 0.08), 0.01, Vector3(s * 0.158, 0.034, -0.045))
		k.mat(STEEL, 0.7, 0.4).box(Vector3(0.006, 0.012, 0.03), 0.002, Vector3(s * 0.178, 0.05, -0.045))
	k.mat(SUIT, 0.05, 0.5).box(Vector3(0.1, 0.022, 0.13), 0.009, Vector3(0, 0.152, -0.01))
	return _done(k)


static func _neck() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(FUR, 0.0, 0.95).ellipsoid(Vector3(0.079, 0.078, 0.095), 18, 12)
	k.mat(CREAM, 0.0, 0.95).push(Vector3(0, -0.026, -0.004)).ellipsoid(Vector3(0.06, 0.06, 0.09), 16, 10).pop()
	return _done(k)


static func _head() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(FUR, 0.0, 0.95).push(Vector3(0, 0.012, -0.02)).ellipsoid(Vector3(0.099, 0.084, 0.118), 28, 18).pop()
	for s: float in [-1, 1]:
		k.mat(CREAM, 0.0, 0.95).push(Vector3(s * 0.05, -0.02, -0.052), Vector3(0, s * 12, 0)).ellipsoid(Vector3(0.054, 0.05, 0.072), 16, 12).pop()
		k.mat(FUR_DARK, 0.0, 0.95).push(Vector3(s * 0.052, 0.024, -0.099), Vector3(0, -s * 24, s * 10)).ellipsoid(Vector3(0.036, 0.03, 0.026), 16, 10).pop()
		# Augen: dunkler Glaskoerper, leuchtende Iris, Lichtpunkt
		k.mat(Color("0c0e10"), 0.0, 0.1).push(Vector3(s * 0.051, 0.025, -0.1105), Vector3(0, -s * 27, 0)).ellipsoid(Vector3(0.0205, 0.0215, 0.0145), 18, 12)
		k.mat(Color("ffb545"), 0.0, 0.2, 0.55).push(Vector3(0, 0, -0.0078)).ellipsoid(Vector3(0.0155, 0.0165, 0.0085), 16, 8).pop()
		k.mat(Color("0c0e10"), 0.0, 0.1).push(Vector3(0, 0, -0.0138)).ellipsoid(Vector3(0.0085, 0.0115, 0.0035), 12, 8).pop()
		k.mat(Color("ffffff"), 0.0, 0.2, 0.8).push(Vector3(0.005, 0.007, -0.0165)).sphere(0.0024, 8, 6).pop().pop()
		k.mat(Color("d8cdb8"), 0.0, 0.8)
		for w in 3:
			var y := -0.028 - w * 0.008
			k.tube(PackedVector3Array([Vector3(s * 0.03, y, -0.168), Vector3(s * 0.085, y + 0.008 - w * 0.008, -0.165), Vector3(s * 0.135, y + 0.004 - w * 0.016, -0.14)]), 0.0011, 4, false)
	k.mat(CREAM, 0.0, 0.95).push(Vector3(0, -0.026, -0.128)).ellipsoid(Vector3(0.042, 0.033, 0.06), 18, 12).pop()
	k.mat(FUR, 0.0, 0.95).push(Vector3(0, -0.004, -0.125)).ellipsoid(Vector3(0.027, 0.023, 0.062), 16, 10).pop()
	k.mat(Color("1d1a1a"), 0.0, 0.3).push(Vector3(0, -0.012, -0.186)).ellipsoid(Vector3(0.0145, 0.0105, 0.01), 14, 8).pop()
	k.mat(FUR_DARK, 0.0, 0.9).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(-0.026, -0.042, -0.166), Vector3(-0.011, -0.047, -0.18), Vector3(0, -0.036, -0.187), Vector3(0.011, -0.047, -0.18), Vector3(0.026, -0.042, -0.166)]), 4), 0.0021, 6)
	# Funkbuegel
	k.mat(ORANGE, 0.1, 0.45).push(Vector3(0, 0.01, 0.022), Vector3(90, 0, 0)).torus(0.0985, 0.0085, 30, 8, 360).pop()
	for s: float in [-1, 1]:
		k.mat(UNDER, 0.2, 0.5).push(Vector3(s * 0.102, -0.008, 0.022), Vector3(0, 0, 90)).cyl(0.025, 0.02, 20, 0.005).pop()
		k.mat(GLOW, 0.0, 0.3, 0.9).push(Vector3(s * 0.1135, -0.008, 0.022), Vector3(0, 0, 90)).cyl(0.009, 0.003, 12, 0.001).pop()
	k.mat(UNDER, 0.1, 0.6).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(-0.104, -0.018, 0.012), Vector3(-0.1, -0.05, -0.05), Vector3(-0.062, -0.066, -0.115)]), 5), 0.0032, 6)
	k.sphere(0.0001, 4, 3)
	return _done(k)


static func _ear(s: float) -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(FUR_DARK, 0.0, 0.95).push(Vector3(0, 0.026, 0), Vector3(0, -s * 18, 0)).ellipsoid(Vector3(0.035, 0.041, 0.013), 18, 12).pop()
	k.mat(CREAM, 0.0, 0.95).push(Vector3(0, 0.024, -0.0055), Vector3(0, -s * 18, 0)).ellipsoid(Vector3(0.025, 0.03, 0.0105), 16, 10).pop()
	return _done(k)


static func _lid() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(FUR_DARK, 0.0, 0.95).ellipsoid(Vector3(0.0245, 0.0255, 0.0215), 14, 10)
	return _done(k)


static func _upper(l: float, r0: float, r1: float) -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(UNDER, 0.0, 0.85).push(Vector3(0, -l * 0.5, 0)).cyl(r1 * 0.86, l, 16, 0.002, r0 * 0.86).pop()
	k.sphere(r0 * 0.95, 16, 10)
	k.mat(SUIT, 0.05, 0.5).lathe(PackedVector2Array([Vector2(r1 * 0.9, -l * 0.8), Vector2(r1 * 1.12, -l * 0.785), Vector2(r0 * 1.08, -l * 0.4), Vector2(r0 * 1.06, -l * 0.2), Vector2(r0 * 0.86, -l * 0.17)]), 20)
	k.mat(ORANGE, 0.05, 0.5).push(Vector3(0, -l * 0.7, 0)).torus(lerpf(r0, r1, 0.62) * 1.12, 0.006, 22, 6).pop()
	return _done(k)


static func _lower(l: float, r0: float, r1: float, tool: bool) -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(UNDER, 0.0, 0.85).sphere(r0 * 1.12, 16, 10)
	k.push(Vector3(0, -l * 0.5, 0)).cyl(r1 * 0.85, l, 16, 0.002, r0 * 0.88).pop()
	k.mat(Color("3a4148"), 0.0, 0.8)
	for q: float in [0.09, 0.14, 0.19]:
		k.push(Vector3(0, -l * q, 0)).torus(r0 * 0.93, 0.007, 18, 6).pop()
	k.mat(SUIT, 0.05, 0.5).lathe(PackedVector2Array([Vector2(r1 * 0.95, -l * 0.88), Vector2(r1 * 1.22, -l * 0.87), Vector2(r0 * 1.14, -l * 0.5), Vector2(r0 * 1.1, -l * 0.28), Vector2(r0 * 0.85, -l * 0.25)]), 20)
	k.mat(FUR_DARK, 0.0, 0.95).push(Vector3(0, -l * 0.93, 0)).sphere(r1 * 1.02, 14, 10).pop()
	k.mat(ORANGE, 0.05, 0.5).push(Vector3(0, -l * 0.86, 0)).torus(r1 * 1.13, 0.0075, 20, 8).pop()
	if tool: # Plasmaschneider am rechten Unterarm
		k.mat(Color("c8743a"), 0.15, 0.45).box(Vector3(0.05, 0.17, 0.034), 0.008, Vector3(0, -l * 0.55, r0 + 0.02))
		k.mat(UNDER, 0.4, 0.5).push(Vector3(0, -l * 0.88, r0 + 0.02)).cyl(0.011, 0.075, 14, 0.003, 0.014).pop()
		k.mat(GLOW, 0.0, 0.3, 1.0).push(Vector3(0, -l * 0.988, r0 + 0.02)).cyl(0.007, 0.006, 12, 0.001).pop()
		k.box(Vector3(0.008, 0.09, 0.004), 0.001, Vector3(0.014, -l * 0.52, r0 + 0.0385))
	return _done(k)


## Pfote: Handflaeche zeigt nach -Y, Finger nach -Z.
static func _paw(s: float, sc: float) -> ArrayMesh:
	var k := MeshKit.new()
	k.push(Vector3.ZERO, Vector3.ZERO, Vector3.ONE * sc)
	k.mat(FUR_DARK, 0.0, 0.95).push(Vector3(0, 0.012, -0.018)).ellipsoid(Vector3(0.036, 0.02, 0.044), 18, 12).pop()
	k.mat(Color("2a2023"), 0.0, 0.7).push(Vector3(0, -0.002, -0.014)).ellipsoid(Vector3(0.022, 0.009, 0.02), 14, 8).pop()
	for f in 4:
		var x := (f - 1.5) * 0.0178
		var a := x * 9.0
		var tip := Vector3(x + sin(a) * 0.05, 0.004, -0.044 - cos(a) * 0.043 + absf(x) * 0.25)
		k.mat(FUR_DARK, 0.0, 0.95).tube(MeshKit.smooth_points(PackedVector3Array([Vector3(x, 0.014, -0.036), Vector3(x, 0.014, -0.036).lerp(tip, 0.5) + Vector3(0, 0.009, 0), tip]), 3), 0.0105, 8, true)
		k.push(tip).sphere(0.0115, 10, 8).pop()
		k.mat(Color("2a2023"), 0.0, 0.7).push(tip + Vector3(0, -0.006, 0)).sphere(0.0075, 8, 6).pop()
		k.mat(STEEL, 0.6, 0.3).push(tip + Vector3(sin(a) * 0.012, 0.0, -0.0125), Vector3(-98, -rad_to_deg(a), 0)).cyl(0.0042, 0.016, 8, 0.0, 0.0008).pop()
	k.mat(FUR_DARK, 0.0, 0.95).tube(PackedVector3Array([Vector3(-s * 0.024, 0.011, -0.004), Vector3(-s * 0.047, 0.004, -0.024)]), 0.01, 8)
	k.push(Vector3(-s * 0.047, 0.004, -0.024)).sphere(0.0108, 10, 8).pop()
	k.pop()
	return _done(k)


## Gerader Schlauch, den tail.gdshader entlang der Schwanzpunkte biegt. x bleibt 0, y/z tragen den Radius.
static func tail_tube() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 44
	var sides := 18
	for j in rings + 1:
		var t := float(j) / rings
		var r := (0.036 + 0.05 * sin(PI * pow(t, 0.85) * 0.9)) * sqrt(clampf((1.0 - t) * 9.0, 0.0, 1.0))
		for k in sides + 1:
			var a := TAU * k / sides
			st.set_uv(Vector2(t, float(k) / sides))
			st.set_normal(Vector3(smoothstep(0.86, 1.0, t) * 1.5, cos(a), sin(a)).normalized())
			st.add_vertex(Vector3(0, cos(a) * r, sin(a) * r))
	for j in rings:
		for k in sides:
			var a := j * (sides + 1) + k
			for q: int in [a, a + sides + 1, a + 1, a + 1, a + sides + 1, a + sides + 2]:
				st.add_index(q)
	return st.commit()


static func _flame() -> ArrayMesh:
	var k := MeshKit.new()
	k.mat(Color("9fe0ff"), 0.0, 1.0, 1.0).push(Vector3(0, 0, 0.5), Vector3(90, 0, 0)).cyl(0.35, 1.0, 12, 0.0, 0.02).pop()
	return _done(k)
