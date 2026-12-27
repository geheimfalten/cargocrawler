class_name Rundlicht
extends OmniLight3D
## Licht um die Figur herum, ohne Richtung. Es hellt auf, was in der Naehe ist, die Stirnlampe bleibt fuer die Ferne.
## Kein Schatten: Sonst wuerfe die Figur selbst einen auf alles, und es kostet Rechenzeit.

var p: Player


static func neu(p_: Player) -> Rundlicht:
	var l := Rundlicht.new()
	l.p = p_
	l.light_color = Color(1.0, 0.93, 0.82)
	l.light_energy = 0.45
	l.light_specular = 0.15
	l.omni_range = 7.5
	l.omni_attenuation = 0.4 # flach: im Raum hell, ohne den Anzug zu ueberstrahlen
	l.shadow_enabled = false
	return l


func _process(_dt: float) -> void:
	if is_instance_valid(p) and p.chest:
		global_position = p.chest.get_global_transform_interpolated().origin + p.chest.global_basis.y * 0.25
