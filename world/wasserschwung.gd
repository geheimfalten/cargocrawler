extends Node
## Wasserhalle: Fuellung und Schwung. Schalter an der Wand (B): ruht -> schaukelt laengs -> schwer nach unten

const TEILCHEN := 400                ## mehr schafft der Hintergrund nicht in Echtzeit
const LITER := 12000.0
const STUFEN := ["Halle ruht: Wasser schwebt", "Halle schaukelt: Wasser schwappt gegen die Schwallwände", "Schwere nach unten: Wasser sammelt sich am Boden"]
const KRAFT := 2.6                    ## m/s2
const PERIODE := 6.5                  ## s

var level: Level
var stufe := 0
var _laengs: Forces
var _runter: Forces
var _t := 0.0


func _ready() -> void:
	# Feld reicht ueber die Waende hinaus: innen ueberall gleich stark
	_laengs = Forces.make(Forces.Kind.GRAVITY, Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 3, 0)), Vector3(4.0, 8.0, 4.0), 0.0)
	_runter = Forces.make(Forces.Kind.GRAVITY, Transform3D(Basis.IDENTITY, Vector3(0, 3, 0)), Vector3(8.0, 4.0, 4.0), 0.0)
	level.add_child(_laengs)
	level.add_child(_runter)
	var g: Netz.Geraet = level.netz.geraete.get("wh_schalter")
	if g:
		g.set_meta("antwort", weiter)
	fuellen()


## Zwei grosse Massen in den Aussenkammern, eine kleinere in der Mitte
func fuellen() -> void:
	var w := Wasser.bei(level)
	var n := w.grenze
	var je := LITER / n
	var s := Wasser.abstand(je)
	for q: Array in [[Vector3(-4.7, 3, 0), 0.42], [Vector3(4.7, 3, 0), 0.42], [Vector3(0, 3.9, -0.6), 0.16]]:
		var zahl := int(n * float(q[1]))
		var orte: Array[Vector3] = []
		for a in range(-9, 10):
			for b in range(-9, 10):
				for c in range(-9, 10):
					orte.push_back(Vector3(a, b, c) * s * 0.96)
		orte.sort_custom(func(x: Vector3, y: Vector3) -> bool: return x.length_squared() < y.length_squared())
		for k in zahl:
			w.dazu((q[0] as Vector3) + orte[k], Vector3.ZERO, je)


func weiter() -> String:
	stufe = (stufe + 1) % 3
	_t = 0.0
	Wasser.bei(level).wecken()
	return STUFEN[stufe]


func _physics_process(dt: float) -> void:
	_t += dt
	_laengs.strength = KRAFT * sin(_t * TAU / PERIODE) if stufe == 1 else 0.0
	_runter.strength = KRAFT if stufe == 2 else 0.0
	if stufe > 0:
		Wasser.bei(level).wecken()
