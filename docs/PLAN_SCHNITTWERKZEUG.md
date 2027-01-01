# Plan: Schnittwerkzeug überarbeiten

Stand 30.12.2026. Plan, am Werkzeug selbst ist noch nichts geändert. Anlass: „Das ist irgendwie nicht richtig“ (User, nach dem Rätselschiff).

## Was so bleibt

- Alles ist schneidbar, in jedem Winkel.
- Vier Formen: Frei, Schwert, Rechteck, Kreis. Vorzeichnen, loslassen, der Arm fährt die Linie ab.
- Jeder Schnitt hat Folgen für Strom, Rohre und Statik.

## Was ich gefunden habe

| Nr. | Befund | Woher |
|---|---|---|
| 1 | Abgeschnittene Stücke blieben an der Wand hängen, obwohl nichts sie hält | am Lüfter gemessen und dort behoben |
| 2 | Dieselbe Regel gilt für alle festen Teile ohne eigenes Tragwerk: Liegt ein Stück nahe genug vor einer Wand, gilt es als befestigt | im Code gelesen |
| 3 | Bewegt sich ein Teil selbst (Rotor, Schiebetür, Kran), landet eine vorgezeichnete Form dort, wo es beim Loslassen war | im Code gelesen, nicht nachgestellt |
| 4 | Ein großer Kreis (80 cm Radius) braucht gut 3 Sekunden Fahrt. So lange steht man still | aus dem Tempo gerechnet |
| 5 | Frei und Schwert schneiden alles auf der ganzen Strahllänge, auch was hinter dem Ziel liegt | so gebaut |

## Schritte

| Schritt | Was | Fertig, wenn |
|---|---|---|
| 1 | Deine Beispiele nachstellen und als feste Prüfungen ablegen | jeder Fehler lässt sich auf Knopfdruck zeigen |
| 2 | **Halt:** Ein Stück bleibt nur fest, wenn es wirklich an Schrauben, Halterung oder Wand sitzt | freigeschnittene Stücke lösen sich immer |
| 3 | **Bewegte Teile:** Die Form wandert mit dem Rotor oder der Tür mit | der Schnitt sitzt auf der gezeichneten Linie |
| 4 | **Lösen:** Ein freies Stück bekommt einen kleinen Schubs aus der Öffnung und leuchtet kurz auf | man sieht sofort, was lose ist |
| 5 | **Tiefe:** Schalter „nur dieses Teil“ oder „alles dahinter“ | nichts wird mehr aus Versehen zerschnitten |
| 6 | **Tempo:** große Formen schneller abfahren | kein Schnitt dauert länger als etwa 1,5 Sekunden |
| 7 | Du spielst Rätselschiff und Schneidprüfstand | es fühlt sich richtig an |

Schritte 2 bis 4 beheben Fehler. 5 und 6 ändern die Bedienung und brauchen dein Ja.

## Risiken

- Schritt 2 betrifft jedes Schiff. Regale oder Rohre könnten sich plötzlich zu leicht lösen. Darum nach dem Umbau einmal alle Schiffe mit `tools/loesen.gd` prüfen.
- Schritt 6 kann auf schwachen Rechnern ruckeln, weil mehr auf einmal gerechnet wird.

## Offene Fragen

1. Was genau fühlte sich falsch an: Stelle, Dauer, Aussehen oder dass Teile hängen bleiben?
2. Bei welcher Form: Frei, Schwert, Rechteck oder Kreis?
3. Soll der Strahl von sich aus nur das anvisierte Teil schneiden?
