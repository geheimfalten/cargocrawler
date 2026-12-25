class_name Ausruestung
extends RefCounted
## Gekaufte Aufruestungen. Gilt fuer alle Figuren und bis zum Beenden des Spiels, wie Geld und Beutel.
## Der Laden ruft nimm(id), alle anderen fragen nur nach dem Wert. Preise stehen in KONZEPT_HANDEL.md.

const ALLES := {
	"duesenvorrat": "Größerer Düsenvorrat",      # 9 statt 6 m/s fuer Spruenge im Feld
	"tragegestell": "Tragegestell",               # ein Modul aussen, Pfoten frei
	"schneidtiefe": "Tieferer Schneider",         # 3 statt 2 m
}
static var hat := {}


## true, wenn es neu ist
static func nimm(id: String) -> bool:
	if not ALLES.has(id) or hat.has(id):
		return false
	hat[id] = true
	return true


static func duesenvorrat() -> float:
	return 9.0 if hat.has("duesenvorrat") else 6.0


static func schneidtiefe() -> float:
	return 3.0 if hat.has("schneidtiefe") else 2.0
