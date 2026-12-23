class_name Forces
extends Node3D
## Kraftfeld im Raum: defekte Schwerkraftplatte, Sog, Leckstroemung oder Turbulenz.
## Alle Felder tragen sich in eine Liste ein; Spieler, Ramsch und Kabel fragen accel_at() ab.

enum Kind { GRAVITY, RADIAL, JET, TURBULENCE }

static var all: Array[Forces] = []
static var clock := 0.0

var kind := Kind.GRAVITY
var half := Vector3.ONE      ## halbe Kantenlaenge des Wirkbereichs
var strength := 3.0          ## m/s2
var falloff := 0.6           ## weicher Rand in Metern
var swirl := 0.0             ## Drall bei RADIAL
var _inv := Transform3D.IDENTITY


static func make(kind_: Kind, xf: Transform3D, half_: Vector3, strength_: float) -> Forces:
	var f := Forces.new()
	f.kind = kind_
	f.transform = xf
	f.half = half_
	f.strength = strength_
	return f


func _enter_tree() -> void:
	all.push_back(self)
	_inv = global_transform.affine_inverse()


func _exit_tree() -> void:
	all.erase(self)


static func accel_at(p: Vector3) -> Vector3:
	var a := Vector3.ZERO
	for f in all:
		var l := f._inv * p
		var d := f.half - l.abs()
		var inside := minf(d.x, minf(d.y, d.z))
		if inside <= 0.0:
			continue
		var w := smoothstep(0.0, f.falloff, inside) * f.strength
		match f.kind:
			Kind.GRAVITY:
				a -= f.global_basis.y * w
			Kind.RADIAL:
				var r := l.length()
				var pull := -l / maxf(r, 0.8)
				a += f.global_basis * (pull + Vector3(-l.z, 0, l.x) / maxf(r, 0.8) * f.swirl) * w * clampf(1.4 - r / f.half.length(), 0.0, 1.0)
			Kind.JET:
				a -= f.global_basis.z * w * (0.75 + 0.25 * sin(clock * 9.0 + l.z * 3.0))
			Kind.TURBULENCE:
				var q := p * 0.9 + Vector3(clock * 0.7, clock * 0.5, -clock * 0.6)
				a += Vector3(sin(q.y * 1.7 + q.z), sin(q.z * 1.9 + q.x * 1.1), sin(q.x * 1.6 + q.y * 1.3)) * w
	return a
