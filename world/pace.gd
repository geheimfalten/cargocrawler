class_name Pace
extends RefCounted
## Teilt lange Rechnungen in Haeppchen: nach ein paar Millisekunden geht es im naechsten Bild weiter.
## Noetig im Browser ohne Hintergrund-Threads. Auf dem Desktop rechnet der Schneider ohne Pace im Hintergrund.

var tree: SceneTree
var budget := 5000        ## Mikrosekunden pro Bild
var until := 0


static func make(t: SceneTree, usec := 9000) -> Pace:
	var p := Pace.new()
	p.tree = t
	p.budget = usec
	p.until = Time.get_ticks_usec() + usec
	return p


func due() -> bool:
	return Time.get_ticks_usec() > until


func rest() -> void:
	await tree.process_frame
	until = Time.get_ticks_usec() + budget
