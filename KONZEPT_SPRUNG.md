# Konzept: Reisen mit dem Sprungantrieb

Stand: 27.12.2026. **Vom Autor entschieden:** Gereist wird über Sprungmodule (FTL), die Modelle baut Codex. Koordinaten stehen auf Datenkarten. Treibstoff sind besondere Kristalle mit eigenem Energiesystem. Der Sprung bricht das Licht in Regenbogenfarben. Alles Weitere ist ein Vorschlag.

**Eingebaut** im eigenen Schiff und mit `orbit/sprungprobe.gd` geprüft, nicht von Hand gespielt. Ansehen: `-- flug ort=1`.

## Kurz gesagt

Der Sprung verbindet **Orte**, nicht Schiffe. Man springt mit dem ganzen Schiff vom Gürtel zum Eismond. Innerhalb eines Orts kommt man weiter nur mit den Pfoten von Hülle zu Hülle. So behält der Orbit seine Aufgabe.

## Ablauf

1. **Kurs wählen** am Kursrechner (B, oder Taste M). Die Sternenkarte zeigt, ob man die Koordinaten hat, was der Sprung kostet und wo die Datenkarte liegt.
2. **Laden**, 20 Sekunden. Das Licht im Schiff wird schwächer, die ersten Farbränder erscheinen. Das Spiel lädt derweil das Ziel.
3. **Hebel ziehen** (B am Sprungpult). Eine Welle läuft durchs Bild, alles erscheint wie durch geschliffenes Glas, jede Farbe anders gebrochen. Draußen zieht ein Tunnel aus Regenbogenbändern vorbei.
4. **Ankommen** nach rund 7 Sekunden. So lange braucht der Aufbau des neuen Orts.

Zur Anselm und von ihr weg wird die ganze Szene neu geladen. Das Bild steht dabei einige Sekunden weiß und regenbogenfarben still. Das ist noch nicht gelöst.

## Kristalle

Das **Kristallnetz** hat mit dem Strom nichts zu tun: Die Feldspulen außen fangen Sonnenlicht, Glasleiter bringen es zur Kristallbank (drei Plätze) und zum Sprungkern (ein Platz).

- **Laden:** Bei vollem Licht rund 27 Prozent je Minute, nahe an der Sonne schneller, am Rand langsamer, im Planetenschatten gar nicht. Man strandet also nie, man wartet höchstens.
- **Kosten:** 25 Prozent für einen kurzen Sprung, bis 70 Prozent quer durchs System.
- **Wechseln:** Kristall vor Kern oder Bank halten und loslassen, B nimmt ihn heraus. Verkaufen geht auch: leer 30 Cr, voll 200 Cr.
- **Finden:** je Ort zwei Stück in den Wracks. Zerschneidet man einen, teilt sich die Ladung.

## Datenkarten

Von Anfang an kennt der Kursrechner den Gürtel und den Eismond. In den Wracks jedes Orts liegen Karten für andere Ziele, zusammen reichen sie für alle. Karte vor den Kursrechner halten und loslassen, dann sind die Koordinaten gespeichert.

## Die Module

| Modul | Modell | Wenn es fehlt oder zerschnitten ist |
|---|---|---|
| Sprungkern | `sg_kern` | kein Sprung. Geladen angeschnitten, entlädt er sich und stößt alles im Raum weg |
| Kristallbank | `sg_fassung` | keine Reservekristalle |
| Feldspule, vier Stück außen | `sg_spule` | was in ihrem Viertel des Schiffs lose ist, bleibt zurück, und die Kristalle laden langsamer |
| Kursrechner | `sg_kurs` | nur noch der Weg zurück zum Gürtel |
| Sprungpult mit Hebel | `sg_pult`, `sg_hebel` | B am geladenen Kern schließt ihn kurz |

Schnitte an der Anlage gelten nur bis zum nächsten Neuladen, danach ist sie wieder ganz. Noch ohne Aufgabe: die Glasleiter (`sg_leiter`, nur Zierde), die Sprungboje (`sg_boje`) und die Sprungzelle (`sg_zelle`, durch den Kristall ersetzt).

## Was dafür wegfällt

- **Die leeren Kästen mit den gelben Eckblöcken** (Kahn, Schlepper, Tender und die Platten, `orbit/rumpf.gd`). Der Autor will sie nicht. Sie können erst weg, wenn der Sprung läuft: Bisher verkauft man in ihrem Bergekorb, und sie sind Trittsteine. Die Stellvertreter der großen Schiffe sind seit dem 28.12.2026 weg.
- **Der Levelwechsel durch Wegfliegen** ist seit dem 28.12.2026 weg: Alle Schiffe einer Region ziehen in voller Größe durch dasselbe Feld, man fliegt einfach hinüber (`KONZEPT_ORBIT.md`).

## Reihenfolge

| | Schritt | Stand |
|---|---|---|
| 1 | Modelle | fertig |
| 2 | Sprung zwischen den neun Orten im eigenen Schiff, mit Karten, Kristallen und Folgen von Schnitten | eingebaut |
| 3 | Kein Wegfliegen mehr, große Schiffe in voller Größe im Feld | fertig |
| 4 | Leere Kästen entfernen, Wracks, Felsen und die Schiffe aus den Skizzen füllen die Ringe | offen |
| 5 | Sprung vom und zum Gürtel ohne neue Szene | fertig |

## Offen

- Bevor das eigene Schiff fertig ist, springt man nicht. Die Anselm und ihr Orbit sind das erste Kapitel. Wer ohne Schiff an einem anderen Ort steht, kommt mit einem Kahn noch zurück zum Gürtel. Passt das so?
- Woher der Antrieb kommt und warum er herumliegt, gehört zur Geschichte.
