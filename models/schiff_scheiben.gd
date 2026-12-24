extends RefCounted
## Scheiben der Schiffe, Masse stehen im Namen (cm).
static func ids() -> PackedStringArray:
	return ["s_scheibe_360_230", "s_scheibe_190_230", "s_scheibe_200_120"]


static func build(id: String) -> MeshKit:
	var q := id.split("_")
	var k := MeshKit.new()
	k.mat(Color("9fc4bd"), 0.1, 0.1)
	return k.box(Vector3(int(q[2]) * 0.01, int(q[3]) * 0.01, 0.035), 0.004)
