extends RefCounted
## Freifliegende Schiffe nach den Skizzen des Autors, fertig zusammengesetzt.
static func ids() -> PackedStringArray:
	return ["flug_frachter", "flug_schlepper"] if not ResourceLoader.exists("res://models/schiff_kreuz.gd") else ["flug_frachter", "flug_schlepper", "flug_kreuz"]

static func build(id: String) -> MeshKit:
	var k := MeshKit.new()
	match id:
		"flug_frachter":
			k.add_kit(load("res://models/schiff_frachter.gd").build("frachter"))
			k.add_kit(load("res://models/schiff_frachter.gd").build("frachter_arm"), Transform3D(Basis.IDENTITY, Vector3(0, 1.5, 0.6)))
		"flug_schlepper":
			k.add_kit(load("res://models/schiff_schlepper.gd").build("schlepper"))
		"flug_kreuz":
			k.add_kit(load("res://models/schiff_kreuz.gd").build("kreuz"))
	return k.recenter()
