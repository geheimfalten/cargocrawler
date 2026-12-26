# Rätselräume für den Storymodus

Entwurf. Als eigenes Schiff gebaut, aber noch nicht gespielt (siehe [Das Rätselschiff](#das-rätselschiff)). Acht Räume, jeder mit einer anderen Art von Hindernis und drei oder vier Wegen.
Die Sprüche unter „Spur“ sind Platzhalter, Geschichte und Texte schreibt der User.

![Übersicht](raeume/0_uebersicht.jpg)

| Raum | Ort | Hindernis | Wege (Schwierigkeit 1 bis 5) |
|---|---|---|---|
| [1 Gegenwind](raeume/1_gegenwind.jpg) | Heck, Lüfterschacht zum Maschinenraum | Strömung | A Strom kappen: 2, Marder, Pip, Mokka<br>B Festklemmen: 3, Marder, Pip<br>C Außen herum: 3, Marder, Pip, Mokka<br>D Durchhalten: 4, Mokka |
| [2 Funkenflug](raeume/2_funkenflug.jpg) | Heck, Pumpenraum | Feuer | A Ventil zu: 2, Marder, Pip, Mokka<br>B Ausbrennen: 3, Marder, Pip, Mokka<br>C Ohne Funken: 4, Marder |
| [3 Schwerfracht](raeume/3_schwerfracht.jpg) | Heck, Frachtraum | Masse | A Schwerelos: 2, Marder, Mokka<br>B Mit dem Kran: 3, Marder, Pip, Mokka<br>C Mittendurch: 2, Marder, Pip, Mokka<br>D Unten durch: 3, Pip, Mokka |
| [4 Der Stein](raeume/4_der_stein.jpg) | Bug, Krankenstation | Enge | A Hindurch: 1, Pip<br>B Hinter der Wand: 2, Marder, Pip, Mokka<br>C Tunnel: 3, Marder, Mokka<br>D Außen vorbei: 4, Marder, Mokka |
| [5 Blind](raeume/5_blind.jpg) | Bug, Kühlraum | Dunkelheit | A Licht machen: 2, Marder, Pip, Mokka<br>B Fackeln treiben lassen: 2, Marder, Pip, Mokka<br>C Hinhören: 1, Pip<br>D Durchpusten: 3, Marder, Pip, Mokka |
| [6 Wer zuckt, verliert](raeume/6_wer_zuckt.jpg) | Bug, Automatikraum | Logik | A Regel umschreiben: 2, Marder, Pip, Mokka<br>B Ganz langsam: 3, Marder, Pip, Mokka<br>C Fühler blind machen: 1, Marder, Pip, Mokka<br>D Im richtigen Moment: 4, Marder, Pip |
| [7 Fünfundzwanzig Kilowatt](raeume/7_haushalten.jpg) | Turm, Schleuse zur Brücke | Energie | A Sparen: 2, Marder, Pip, Mokka<br>B Leitung flicken: 3, Marder, Pip, Mokka<br>C Wand auf: 1, Marder, Pip, Mokka<br>D Reaktor auf Zeit: 4, Marder, Pip, Mokka |
| [8 Am letzten Halter](raeume/8_am_letzten_halter.jpg) | Turm, Ausleger vor der Brücke | Statik | A Von außen nach innen: 3, Marder, Pip, Mokka<br>B Alles auf einmal: 2, Marder, Pip, Mokka<br>C Kopfüber: 2, Mokka |

## Was ein Raum am nächsten ändert

- **1 Gegenwind:** Wer das Kabel kappt, muss es mit der Drahtspule flicken, bevor Raum 7 von hier Strom bekommt. Wer den Rotor nur blockiert, behält das Licht.
- **2 Funkenflug:** Brennen die Kabel an der Rückwand durch, fehlt im Frachtraum (3) der Strom für den Kran. Ist der Tank leer, bringt er nur noch ein Drittel.
- **3 Schwerfracht:** Der Batteriekern im Kran fehlt vielleicht dem eigenen Schiff. Ein aufgeschnittener Container ist nur noch Bruch wert.
- **4 Der Stein:** Löst sich der Fels, bleibt ein großes Loch zum All. Das ist auch ein Ausgang: Von hier geht es außen herum zum Ausleger (8).
- **5 Blind:** Am selben Kabel hängt die Tür in Raum 6. Gibt es hier Licht, wacht dort die Automatik auf. Bleibt es dunkel, steht die Tür still.
- **6 Wer zuckt, verliert:** Eine umgeschriebene Regel bleibt. Wer sie umdreht, hat später auch auf dem Rückweg mit voller Beute freie Bahn.
- **7 Fünfundzwanzig Kilowatt:** Kommt der Strom aus Raum 1, laufen Brücke und Ausleger (8) dauerhaft. Mit der Akkubank allein geht nach der Tür das Licht aus.
- **8 Am letzten Halter:** Treibt der Ausleger mitsamt Computer davon, ist er nicht verloren: Dann beginnt die Suche im Orbit.

## Das Rätselschiff

Alle acht Räume hängen in einem Schiff von 100 m Länge zusammen. Codex hat 61 Teile dafür modelliert und die Räume eingerichtet, die Hülle und die Schnitte sind von Claude.

Ansehen, in PowerShell im Projektordner:

    & "$env:APPDATA\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe" --path . -- ort=pruefschiff plan=raetsel

![Bilder aus dem Spiel](raetselschiff/bilder.jpg)

| Blatt | Zeigt |
|---|---|
| [Längsschnitt](schnitte/1_laengsschnitt.jpg) | Heck, Bug, Turm und den ganzen Weg |
| [Grundrisse](schnitte/2_grundrisse.jpg) | Decks, Zwischenräume, Stammkabel |
| [Querschnitte](schnitte/3_querschnitte.jpg) | sechs Stellen quer durchs Schiff |
| [Anschlüsse](schnitte/4_anschluesse.jpg) | wo Räume, Hülle und Wege aufeinandertreffen |
| [Leitungen](schnitte/5_leitungen.jpg) | wer an welchem Kabel hängt |

| Datei | Inhalt |
|---|---|
| `tools/plan_raetsel_huelle.py` | Räume, Türen, Rumpf, Turm |
| `tools/plan_raetsel.py` | Geräte, Leitungen, Einrichtung. Aufruf prüft und schreibt `data/schiffe/raetsel.json` |
| `world/raetselbau.gd` | Lüfter, Leck, Fels, Kisten, Türregel, Ausleger |
| `tools/schnitte.py` | zeichnet die fünf Schnittblätter |
| `tools/raetselbild.gd` | baut das Schiff auf und fotografiert jeden Raum |

**Abweichungen von den Rissen**

- Raum 3: Zwei Container übereinander sind 5,20 m hoch, der Raum nur 5 m. Der rote steht deshalb daneben.
- Raum 7: Der große Reaktor steht in Raum 1. Für „Reaktor auf Zeit“ (Weg D) steht vor der Brücke ein Notreaktor ohne Kühlwasser. Das Pult ist anfangs tot, weil dem Zentralcomputer Strom fehlt: Eingeschaltet wird direkt am Reaktor. Danach laufen Pult, Rechner und Schleuse, bis er überhitzt (gedrosselt 80, normal 40, volle Last 27 Sekunden). Er startet nicht von selbst neu. Eine einmal offene Schleuse bleibt offen, der Weg ist deshalb leichter als die 4 im Riss.
- Raum 7 und 8 sind gegenüber dem Riss gespiegelt, weil sie über dem Bug zum Heck zurücklaufen.
- Raum 8: In der Druckleitung sind noch 40 kg, ein Leck braucht sie in gut 30 Sekunden auf. Reißt der Ausleger ab, reißt die Leitung mit, und der Strahl schiebt die losen Felder davon. Die Felder lösen sich dabei einzeln, nicht als ganzer Ausleger.

## Was laut Entwurf noch zu bauen war

- **1 Gegenwind:** Schacht im Heck. Lüfter, Kabelstrecke und Verteiler sind fertig, aber noch nicht im Spiel erprobt.
- **2 Funkenflug:** Raum und Leck. Tropfen, Flammen, Ventil und Flicken gibt es schon.
- **3 Schwerfracht:** Raum mit Tor und Kran. Container, Platten und Greifarm gibt es schon.
- **4 Der Stein:** Raum mit eingekeiltem Fels. Der Schneider kann ihn, aber Dauer und Bildrate bei fünf Metern Fels sind offen.
- **5 Blind:** Raum mit Treibgut. Fackeln, Scanner, Luftzug und Gehör gibt es schon.
- **6 Wer zuckt, verliert:** Raum mit Tür. Rechner, Fühler, Warnleuchte und Türregel sind fertig, aber noch nicht im Spiel erprobt.
- **7 Fünfundzwanzig Kilowatt:** Raum und Schleuse. Lastabwurf, Akkubank und Einstellungen gibt es, die Schleuse ist noch nicht im Spiel erprobt.
- **8 Am letzten Halter:** Ausleger mit eigener Statik. Außerdem braucht der Bordcomputer ein Gewicht: Bis 27 kg trägt ihn auch Mokka.

## Zeichnungen ändern

Räume stehen in `tools/raeume_story.py`, gezeichnet wird mit den Modellen aus dem Spiel.

- `python tools/raumriss.py 4_der_stein` zeichnet einen Raum neu, ohne Namen alle.
- `python tools/raumriss.py setzen 4_der_stein` ändert nur Texte, Wege und Schilder.
- Beides erneuert auch die Übersicht und `raeume/raetselraeume.pdf`. Das PDF liegt nur auf dem Rechner, nicht im Repository.
