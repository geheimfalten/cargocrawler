# Konzept: Module und Leitungen

Stand: 25.12.2026, Entwurf. Zwei Schiffe sind nach diesen Regeln gebaut: [das Prüfschiff](#das-prüfschiff) und der kleine Kutter aus [SCHIFFBAU.md](SCHIFFBAU.md). Was in den übrigen Schiffen gilt, steht in [REGELN.md](REGELN.md).

## Worum es geht

Jedes Schiff wird nach denselben Regeln gebaut, nach denen der Spieler es später auseinandernimmt und irgendwann selbst baut. Wer ein Kabel verfolgt, findet an beiden Enden ein Gerät. Wer es durchschneidet, weiß vorher, was ausfällt.

**Festgelegt**
- Zuerst kommt, wie Teile verbaut und verbunden sind. Alles andere baut darauf auf.
- Strom und Daten laufen zusammen in einem Kabelbaum, Treibstoff in einer eigenen Leitung.
- Der Kabelbaum behält das Modell, das es im Spiel schon gibt.
- Der Verwaltungscomputer ist eine Datenbank, kein Schaltpult.
- Der Look ist eine Industrieruine: nachvollziehbar gebaut, lange benutzt, halb verfallen.
- Jedes Modul hat Einstellungen, die man falsch wählen kann. Komplexe Module haben mehr davon.
- Die Regeln gelten schon beim Modellieren und lassen sich auf neue Systeme erweitern.

**Nicht Teil dieses Vorhabens:** selbst bauen, Teile bewegen und fliegen.

## Die Grundregeln

1. **Jede Leitung hat zwei echte Enden.** Sie beginnt und endet sichtbar an einem Anschluss, nie in der Luft oder an einer Wand.
2. **Was nicht verbunden ist, wirkt nicht.** Kein Gerät bekommt etwas, das man nicht mit den Augen verfolgen kann.
3. **Ein Schnitt trifft alles dahinter.** Es fällt genau das aus, was keinen anderen Weg zu einer Quelle hat.
4. **Wege teilen sich nur an einem Bauteil.** Dafür gibt es Verteiler und Verzweiger. Zwei Leitungen liegen nie ineinander.
5. **Jedes Bauteil hat eine Aufgabe.** Eine Leitung ohne Quelle oder ohne Verbraucher wird nicht gebaut.

## Die Leitungen

| Leitung | Führt | Durchtrennt | Bauteile |
|---|---|---|---|
| Kabelbaum | Strom (gelb) und Daten (grau) | dahinter fehlt beides zugleich | Verteiler, Stecker |
| Treibstoff (rot) | Treibstoff | dahinter fehlt er, an der offenen Stelle tritt er aus | Tank, Ventil, Pumpe, Druckregler, Verzweiger |
| Wasser und Luft (blau) | Kühlung, Atemluft | dahinter fehlt sie, der Reaktor läuft heiß | wie Treibstoff, dazu Wasseraufbereiter |

- **Hauptstrang und Abzweig:** Der Hauptstrang läuft im Zwischenraum durchs Schiff. In jedem Raum geht ein Abzweig durch die Wand zum Verteiler, von dort ein Kabel zu jedem Gerät.
- **Nur Daten weg:** Das passiert, wenn ein Computer ausfällt oder nur das Kabel zu ihm durch ist. Das Gerät hat dann Strom, aber kein Signal.
- **Zweiter Weg:** Größere Schiffe dürfen eine Ersatzleitung haben. Dann muss man beide kappen.
- **Offene Enden:** Auch ein ausgebauter Tank oder eine abgerissene Düse hinterlässt ein offenes Rohr. Wer vorher das Ventil schließt, vermeidet das Leck.

## Die Computer

| Gerät | Aufgabe | Fällt es aus |
|---|---|---|
| Zentralcomputer (Kennung `steuercomputer`) | gibt Befehle an Triebwerke, Tor und Kran, zeigt und ändert Einstellungen | Geräte lassen sich nur noch am Gehäuse einstellen, die Triebwerke gehen aus |
| Netzpult (gibt es schon) | zeigt Bruchstellen | man muss Fehler selbst suchen |
| Verwaltungscomputer | Datenbank zum Lesen | das Wissen über dieses Schiff ist weg |

Alle drei haben ein Gehäuse und hängen am Kabelbaum. Man kann sie zerschneiden oder ausbauen.

**Die Datenbank** enthält Manifeste, Arbeitsquoten, Reparaturen, Zwischenfälle, Kommuniqués, Logs, Dokumente und Teilebeschreibungen. Zwei Rubriken greifen in dieses Konzept ein:
- **Teilebeschreibungen** zeigen den Steckbrief eines Moduls: Anschlüsse, richtige Einstellungen, Reihenfolge beim Zerlegen.
- **Reparaturen** verraten, wo eine Leitung geflickt oder umgelegt wurde. Am genannten Ort muss man das auch sehen.

Inhalt und Hintergrundgeschichte entstehen in einem eigenen Vorhaben.

## Der Steckbrief eines Moduls

Jede Modulart bekommt genau einen Eintrag in einer Datei. Modell, Bauplan, Spiel und Prüfung lesen denselben Eintrag.

| Angabe | Beispiel Schubdüse |
|---|---|
| Halterungen | zwei, mit genauer Lage |
| Anschlüsse | Treibstoff hinten oben, Kabelbaum an der Seite, je mit Lage, Richtung und Größe |
| Braucht | Treibstoff, Strom, Signal |
| Liefert | Schub |
| Einstellungen | Gemisch, Schub |
| Zerlegen | Ventil zu, Anschlüsse lösen, Halterungen trennen |

## Einstellungen

Gebaut in jedem Schiff aus [SCHIFFBAU.md](SCHIFFBAU.md) und nachgerüstet auf den sieben älteren (`world/nachruestung.gd`). Dort hat der Verteiler statt einzelner Abgänge einen Schalter für den Raumstrom, und Reaktoren ohne Wasseranschluss kühlen an der Luft. Ein voller Tank reicht bei vollem Schub mindestens drei Minuten. **B** öffnet am Gehäuse das Einstellpult. Am Zentralcomputer lassen sich alle Module verstellen, zu denen sein Signal kommt. Module ohne Kabel, etwa der Druckregler, stellt man nur am Gehäuse ein.

| Modul | Einstellung | Falsch eingestellt |
|---|---|---|
| Reaktor | Leistung, Kühlung | zu wenig Kühlung: heiß, nach 40 bis 80 Sekunden Abschaltung. Zu wenig Leistung: Verbraucher fallen aus |
| Wasseraufbereiter | Durchfluss | begrenzt die Kühlung des Reaktors |
| Akkubank | laden, Reserve, liefern | auf „laden“ vergessen: im Notfall dunkel. „Liefern“: nach vier Minuten Volllast leer |
| Verteiler, Schaltschrank | jeder Abgang ein oder aus | dahinter fehlen Strom und Signal |
| Pumpe | Druck | niedrig: Triebwerke stottern. Hoch: geflickte und angeschnittene Rohre platzen |
| Druckregler | Enddruck | niedrig: Triebwerke stottern. Hoch: Der Pumpendruck kommt ungebremst durch |
| Triebwerk | Gemisch, Schub | mager bei vollem Schub: nach gut 30 Sekunden Abschaltung. Fett: lange, rußige Flamme und 60 % mehr Verbrauch |
| Steuerdüse | Gemisch | schwacher Stoß oder hoher Verbrauch |
| Schwerkraftplatte, Luftaufbereiter, Pflanzregal, Flutlicht | Stärke, Luftmenge, Licht | verbraucht Strom, der woanders fehlt |

**So hängt es zusammen**
- **Strom:** Jede Quelle liefert eine feste Leistung in kW. Reicht sie nicht, fallen Verbraucher nach Rang aus: zuerst Kran, Schwerkraft und Triebwerke, zuletzt Wasser und Licht.
- **Druck:** Tanks geben 3 bar, die Pumpe 3, 5 oder 8, der Regler begrenzt auf 2, 4 oder 6. Triebwerke brauchen etwa 4 bar.
- **Vorrat:** Triebwerke und Lecks leeren die Tanks. Ein leerer Tank ist leichter und nur noch ein Drittel wert. Wer das Ventil früh schließt, rettet Geld.
- **Folgen:** Hitze, Überlast und nachgebende Rohre melden sich, bevor oder während etwas ausfällt. Ein überhitztes Triebwerk zündet nicht von selbst wieder.
- **Gemisch:** Es bleibt bei einer Treibstoffleitung, gemischt wird im Triebwerk.
- **Weggelassen:** Funkkanal, Zugriffsrechte und Zielwahl hätten heute keine Wirkung.
- **Schäden:** Unter drei Vierteln ist ein Modul tot, wie bisher.

## Ausführungen

Dieselbe Modulart gibt es von verschiedenen Herstellern, aus verschiedenen Jahrzehnten und für jeden Geldbeutel. 16 Modularten haben zusammen 41 Ausführungen in fünf Linien, das Standardmodell kommt jeweils dazu.

| Linie | Für wen | Aussehen | Im Spiel |
|---|---|---|---|
| **Eigenbau** | Leute ohne Geld, aber mit Ahnung | Fässer, Winkeleisen, Autoteile, Filzstift | billig, schwach, setzt ab und zu kurz aus |
| **Ostrava** | Haushalt | Kunststoff in Creme und Ziegelrot, große Knöpfe | leicht, sparsam, für volle Last zu klein |
| **Schwerlast** (HBS, TKM) | Werft und Bergbau | Guss, Rippen, Druckuhren, Maschinenblau | stark, schwer, durstig |
| **Baureihe 1** | erste Generation | Messing, Kupfer, Bakelit, Glasröhren | schwach und schwer, aber als Sammlerstück viel wert |
| **Baureihe 9** | wer es sich leisten kann | glatte weiße Flächen, Lichtlinien | leicht, stark, sparsam, sehr teuer |

- **Austauschbar:** Jede Ausführung sitzt an denselben Halterungen und Anschlüssen wie das Standardmodell. Leitungen bleiben, wo sie sind.
- **Spürbar anders:** Gewicht, Wert und Kennwerte wie Leistung, Druck oder Verbrauch. Beispiel Pumpe auf „hoch“: Ostrava 4,5 bar, Standard 8, Schwerlast 12. Die Schwerlastpumpe braucht also einen Druckregler.
- **Wackelkontakt:** Eigenbau setzt im Mittel alle 35 bis 90 Sekunden für etwa eine Sekunde aus. Licht flackert, Triebwerke stocken.
- **Erzählt etwas:** Die Linie verrät, wer an Bord Geld hatte und wer sich helfen musste.

**Wo sie stehen:** Jedes der sieben älteren Schiffe hat seine eigene Mischung, eingetragen in `data/schiffe/ausstattung.json`. Das Bergungsschiff ist zusammengeflickt, das Vermessungsboot nagelneu.

Ansehen lassen sich alle in der Modulmesse, siehe [SCHIFFBAU.md](SCHIFFBAU.md).

## Module einsetzen

In Schiffen nach [SCHIFFBAU.md](SCHIFFBAU.md) lässt sich ein ausgebautes Modul ersetzen (`world/einbau.gd`):

- **Passt:** jedes heile Modul derselben Art, in jeder Ausführung. Eine Eigenbaupumpe weicht so einer Schwerlastpumpe.
- **So geht es:** Mit dem Teil in der Hand leuchten die freien Plätze. Davor loslassen, es rastet ein.
- **Danach:** Halterungen fassen wieder, offene Rohre sind dicht, das Gerät läuft mit seinen neuen Werten.

**Das eigene Schiff** (`tools/plan_eigner.py`) ist ein Kutter mit fünf leeren Plätzen, genau den Teilen von der Bergeliste. Ohne Batteriekern bleibt es dunkel, ohne Navigationscomputer zündet kein Triebwerk. Dazu kommen Cockpit, kleiner Tank und Schubdüse. Ansehen mit `ort=pruefschiff plan=eigner`. Den Weg dorthin im Spiel baut die Levelsitzung ein.

## Die Abbaustation

Ein kleines Schiff neben einem Asteroiden, auf dem jedes Gerät arbeitet. Ansehen mit `ort=pruefschiff plan=abbau`. Modelle und Verhalten stammen von Codex, geprüft mit `tools/abbauprobe.gd` (Rechenlauf, nicht von Hand gespielt).

| Gerät | Wirkung | Grenze |
|---|---|---|
| **Bohrlafette** | wirft Erz in den Trichter | schnell: nach 40 s heiß, 20 s Pause. Ab 40 losen Brocken wartet sie |
| **Fräsarm** | vom Armpult gesteuert, Klick schaltet die Walze | nahe einer Ader kommt deren Erz, sonst meist taubes Gestein |
| **Traktortunnel** | zieht Loses und den Marder zum Korb oder zurück | ein zerschnittener Ring unterbricht ihn ab dort |
| **Sammelkorb** | wiegt, gelbe Karte am Leser verkauft | |
| **Kleberover** | klebt auf dem Fels, sammelt Erz, lädt am Trichter ab. Seine Spur bremst | drei Brocken |
| **Lidar** | tastet den Fels ab, findet verborgene Adern, Karte auf dem Leitstandschirm | |
| **Antennenmast** | klappt in 12 s auf | ohne ihn hört man im Funk nur Rauschen |
| **Funkgerät** | Händler zahlt das Anderthalbfache, Leitstelle nennt den Stand, Peilung zeigt unentdeckte Adern | |
| **Fernseher** | Livebild von Bohrstelle, Tunnel oder Rover | |
| **Flaschenfüller** | füllt Sauerstoffflaschen in 12 s, voll sind sie 120 statt 40 Cr wert | bei 300 bar bläst manchmal das Ventil ab |
| **Stasefeld** | Rahmen im Leitstand: hält Loses und Bruchstücke in einem Würfel fest (aus, träge, voll). Gedacht für zerbrechliche Ladung, siehe KONZEPT_UTILITY.md | 12 kW, nur mit Strom |
| **Railgun** | auf dem Dach, gesteuert vom Pult im Leitstand: verschießt Metallgeschosse mit 180 m/s, zerlegt Brocken in Erz, durchschlägt Blech | lädt 2,2 s, 12 Schuss, schießt nicht aufs eigene Schiff |
| **Kartenleser** | Karte in der Pfote von oben nach unten durchziehen. Blau öffnet das Erzlager | zu schnell, zu langsam oder falsche Stufe wird abgelehnt |

**Railgun bedienen** (`world/abbau_railgun.gd`, geprüft mit `tools/railgunprobe.gd`): B am Pult an der Heckwand. Die Maus zielt, der Turm dreht nach. Ein Ziel nahe am Fadenkreuz bekommt Klammern, eine Raute zeigt den Vorhaltepunkt. Rechtsklick hält es fest, auch wenn man wegschaut. Linksklick schießt, sobald der Punkt im Kreis gefüllt ist. W und S zoomen, B verlässt das Pult. Eisenerz im Trichter am Pult gibt vier Schuss, ein aufgesammeltes Geschoss einen.

In der Pfote (`world/abbau_hand.gd`, braucht die Station nicht):
- **Strahlungsmesser:** Hologramm mit Richtung und Stärke jeder Quelle, dazu Klicken.
- **Navigationsdüse:** mit der Klebefläche an ein loses Teil halten und loslassen, sie schiebt es 8 Sekunden lang.
- **Handbohrer, Brechhammer, Spreizkeil:** Spitze an den Fels halten, bis Erz abplatzt.
- **Felsanker:** am Fels loslassen, er hält und dient als Griff.
- **Sauerstoffflasche:** zerschnitten schießt sie davon und facht Feuer an.

Im Teilekatalog stehen alle Geräte in der Gruppe Abbau.

**In jedem Schiff:** Die Handgeräte wirken überall. Einige liegen im Wrack, im Geologie-, Labor- und Bergungsschiff und im Tanker (`HANDGERAETE` in `world/baukasten.gd`).

**Als Module:** Fernseher und Flaschenfüller stehen im Steckbrief und lassen sich ausbauen und einsetzen. Im eigenen Schiff ist je eines verbaut, beide brauchen den Batteriekern. Je Schiff wirkt ein Gerät je Art, es muss im Plan `fernseher` oder `fueller` heißen.

**Aufgaben:** `world/schichtzettel.gd` zeigt oben rechts den nächsten Schritt, stoppt die Zeit und zahlt einmal eine Prämie. Benutzt von Abbaustation und Rätselschiff, geprüft mit `tools/schichtprobe.gd`.

## Technik fürs Level

`world/zusatznetz.gd` hängt Technik an beliebigem Ort ans Bordnetz, auch über mehrere Sektionen. Stand 25.12.2026: gebaut, aber noch nicht im Spiel geprüft.

| Teil | Mit Strom | Ohne Strom | Weitere Lösung |
|---|---|---|---|
| **Schachtlüfter** | bläst durch den Schacht und stößt den Marder zurück | läuft langsam aus | ein Teil ab 12 kg hineinwerfen, dann klemmt er. Oder den Rotor zerschneiden |
| **Schleuse** | fährt auf | bleibt, wie sie ist | Flügel aufschneiden |
| **Verteiler** | versorgt die Lampen seiner Räume | Raum dunkel | |

Die Kabel bestehen aus einzelnen Stücken und lassen sich überall kappen und flicken.

## Aussehen: Industrieruine

**Leitbild:** Eine Werkshalle, die fliegen musste. Schwere Träger, offene Technik, jede Leitung greifbar. Die Ordnung stammt von den Erbauern, das Durcheinander von Jahrzehnten Betrieb. Beides muss man unterscheiden können.

### Drei Schichten

| Schicht | Aussehen | Was sie erzählt |
|---|---|---|
| Werk | gerade, rechtwinklig, gleiche Abstände, beschriftet | so war es geplant |
| Betrieb | Flicken, Umgehungen, andersfarbige Ersatzteile, Handschrift | hier wurde repariert |
| Verfall | Rost, abgeplatzte Farbe, gerissene Schellen, offene Paneele | hier war lange niemand |

Der Anteil wechselt je Ort. Im bewohnten Schiff überwiegt der Betrieb, im Wrack der Verfall. Die Regeln für Anschlüsse gelten in allen drei Schichten: Auch eine schiefe Umgehung hat zwei echte Enden.

### Gerüst und Träger

- **Gerippe:** stahlblaue Spanten und Längsträger. Daran hängt alles andere, nichts schwebt.
- **Pritschen:** Kabel liegen auf flachen, gelochten Blechrinnen, die an den Trägern verschraubt sind, mit einem Halter an jedem Spant.
- **Rohrträger:** Rohre sitzen in Schellen auf Querstreben, mehrere Rohre nebeneinander auf derselben Strebe.
- **Orange** bleibt Halterungen und Warnkanten vorbehalten. Wer Orange sieht, weiß: Hier hängt etwas dran.
- **Arbeitsgerüst:** Rohrstangen, Kupplungen und Gitterroste, eingespannt zwischen Trägern. Es steht nur dort, wo repariert wurde, und führt zu einer Baustelle, etwa einem offenen Paneel oder einer Umgehung. Ohne Schwerkraft darf es quer oder kopfüber sitzen.
- **Nutzen für den Marder:** Pritschen, Streben und Gerüste geben Halt zum Abstoßen und Festhalten.

### Kabelbaum und Rohre

| | Kabelbaum | Rohr |
|---|---|---|
| Form | vorhandenes Modell: sechs bunte, verdrillte Adern mit schwarzen Bindern | glatt, einfarbig, mit Muffen und Flanschen |
| Dicke | 6 bis 8 cm | Hauptleitung 10 bis 28 cm je nach Schiffsgröße, Abzweig höchstens 10 cm |
| Verlauf | weich, leichter Durchhang zwischen den Schellen | gerade, Ecken als Bogen oder Verzweiger |
| Halt | Schelle etwa jeden Meter | Schelle an jedem Träger |
| Ende | Stecker mit gelbem Ring | Flansch mit Bolzen, am Schlauch eine Kupplung |
| Durchtrennt | ausgefranst, beide Enden baumeln | glatter, glühender Schnitt, Inhalt tritt aus |

- **Bunt und gebündelt heißt Kabelbaum, einfarbig und glatt heißt Rohr.** Die roten und blauen Adern sind keine Treibstoff- oder Wasserleitungen.
- **Abzweig:** Ein Kabelbaum teilt sich nur an einem Verteilerkasten. Dünnere Bäume führen von dort weiter.
- **Flicken:** Drahtspule und Schlauchkupplung hinterlassen eine sichtbare, andersfarbige Stelle.

### Wo die Leitungen laufen

| Ort | So sieht es aus | Wie man herankommt |
|---|---|---|
| **Zwischenraum** | Hauptstränge auf Pritschen und Rohrträgern an den Spanten. Kabel auf der einen Seite, Treibstoff auf der anderen, dazwischen bleibt der Weg frei | Wartungsluke oder Schnitt durch die Wand |
| **Schacht** | Alles offen an einer oder zwei Seiten, eng und dunkel, Warnstreifen an Ventilen, einzelne Arbeitslampen. Die übrigen Seiten bleiben frei zum Klettern | Schacht betreten |
| **Gang** | Unter der Decke ein offenes Rohrbündel und eine Pritsche. Zu den Räumen verschwinden die Abzweige hinter Paneelen | sofort sichtbar |
| **Hinter Paneelen** | 15 cm tiefe Nische: dunkler Grund, Querstreben, darauf Kabelbaum und dünne Rohre in Schellen | Paneel lösen, abreißen oder aufschneiden |
| **Wohnraum** | Fast alles verdeckt. Sichtbar sind Verteiler, Lampenkabel und das letzte Stück zum Gerät | Paneel oder Verteiler |
| **Technikraum** | Alles offen. Rohre kommen gebündelt aus der Wand und führen einzeln in die Maschinen | sofort sichtbar |
| **Durch die Wand** | immer durch eine Durchführung mit Flansch, Bolzen und Gummidichtung, nie durch blankes Blech | von beiden Seiten |

**Warum der Unterschied?** Offene Leitungen lehren, wie das Netz funktioniert. Verdeckte belohnen den Scanner und das Mitdenken.

### Paneele

- **Verschluss:** Ein Paneel über einer Leitung ist ein eigenes Teil mit vier Schnellverschlüssen. Gewöhnliche Wandplatten sehen anders aus und haben keine.
- **Farbstreifen:** Er zeigt, was dahinter läuft: Gelb für den Kabelbaum, Rot für Treibstoff, Blau für Wasser und Luft. Er zeigt auch die Richtung. Zur Zierde gibt es diese Farben nicht mehr.
- **Beschriftung:** Kennung der Leitung und Ziel, zum Beispiel „K2 LADERAUM“. Dieselbe Kennung steht am Verteiler und in der Datenbank.
- **Offene Paneele:** Dahinter liegt eine echte Leitung oder ein sichtbar leeres Fach, nie eine Attrappe.

### Lesbarkeit

- **Kontrast:** Leitungen sind immer etwas heller oder kräftiger als ihr Untergrund, auch unter Rost.
- **Licht:** An jedem Ventil, Verteiler und Computer gibt es Licht oder eine Anzeige, solange Strom da ist. Fällt er aus, bleibt der Farbstreifen im Lampenlicht erkennbar.
- **Dichte:** Lieber wenige echte Leitungen als viele. Rost und Schmutz macht der Shader, nicht das Modell.
- **Durchgang:** Im Zwischenraum und im Schacht bleiben mindestens 80 cm frei.

### Welche Modelle es gibt und welche fehlen

| Vorhanden | Für das Prüfschiff neu | Entsteht im Code beim Bau | Fehlt |
|---|---|---|---|
| Kabelbaum, Verteiler, Ventil, Pumpe, Stecker, Lukendeckel, Tankbock | Steuer- und Verwaltungscomputer, Druckregler, Verzweiger, Abzweigdose, Tormotor, Paneel mit Schnellverschluss, Gitterrost | Rohre mit Bögen und Flanschen, Schellen mit Strebe und Pritsche, Durchführungen, Blindkappen, Gerüststangen, Paneelrahmen | beschädigte Paneele, Umgehungen aus Schlauch, Beschriftung mit Leitungskennung |

## So entsteht ein regelgerechtes Schiff

1. **Steckbrief** schreiben: Maße, Halterungen, Anschlüsse.
2. **Modell** danach bauen lassen. Der Auftrag nennt die Lage jedes Anschlusses, das Modell bekommt dort einen sichtbaren Stutzen oder Stecker.
3. **Bauplan:** Er nennt nur noch Module, ihre Lage und welcher Anschluss mit welchem verbunden ist.
4. **Leitungen verlegen** nach der Tabelle „Wo die Leitungen laufen“: auf Pritschen und Rohrträgern, durch Wanddurchführungen, hinter Paneelen.
5. **Prüfen**, von selbst und vor jeder Übernahme:
   - Endet jede Leitung an einem Anschluss, höchstens 5 cm daneben?
   - Passt die Art der Leitung zum Anschluss?
   - Hat jeder Verbraucher einen Weg zu einer Quelle, und jede Leitung einen Zweck?
   - Liegen keine Leitungen ineinander, und bleiben 80 cm Durchgang frei?
   - Hat jede Leitung genug Schellen, und passt der Farbstreifen am Paneel zum Inhalt?
   - Probeschnitt an jeder Leitung: Fällt genau das aus, was dahinter liegt?

**Etwas Neues hinzufügen:** Eine neue Leitungsart ist eine Zeile mit Name, Farbe und Folge beim Schnitt, zum Beispiel Kühlmittel oder Druckluft. Ein neues Modul ist ein Steckbrief. Eigener Code ist nur für eine völlig neue Wirkung nötig.

## Was heute schon stimmt und was nicht

**Stimmt:** Durchtrennte Leitungen schalten im Spiel ab, was dahinter liegt, auch Lampe für Lampe. Treibstoff und Wasser treten an der Schnittstelle aus. Mit Drahtspule und Schlauchkupplung lässt sich eine Bruchstelle flicken.

**Behoben am 25.12.2026** in allen sieben Schiffen: Jede Leitung endet an ihrem Gerät, keine ist ohne Verbraucher, und keine zwei liegen mehr ineinander. Die Abzweige stehen in `data/schiffe/NAME_rohre.json`. Wer einen Bauplan nach Stufe 2 oder 3 ersetzt, löscht diese Datei, sonst hängen alte Rohre im neuen Schiff.

**Stimmt nicht** (Baupläne aller sieben Schiffe am 24.12.2026 ausgemessen, ohne die behobenen Punkte):

| Verstoß | Befund |
|---|---|
| Strom und Daten getrennt | zwei Leitungen nebeneinander statt eines Kabelbaums |
| Geräte ohne Körper | Auf sechs Schiffen hat der Bordrechner kein Gehäuse, man kann ihn also nicht zerstören |
| Attrappen in der Wand | Offene Paneele zeigen erfundene Kabel und Rohre, die zu nichts gehören. Auch blaue Zierstreifen im Gang bedeuten nichts |
| Triebwerke ohne Strom | Sie brauchen nur Treibstoff und Signal, im Frachter dazu Pumpe und Navigationscomputer |
| Ausgebauter Tank | Das offene Rohr leckt nicht |

## Das Prüfschiff

Es steckt voller Schwierigkeiten, damit sich zeigt, ob die Regeln im Spiel halten. Mit **F2** ist es der letzte Ort nach dem Laborschiff.

**Form:** acht Rumpfteile. Rumpf, Turm, seitlicher Anbau, offenes Tankgestell unter dem Bauch und zwei Triebwerksgondeln, die an Auslegern um 15 Grad geneigt und um 5 Grad gedreht sitzen.

**Inhalt:** acht Räume, 59 Module aus allen 38 Arten, 20 Rohre und 49 Kabelbäume. Dazu Paneele, Wanddurchführungen, ein Arbeitsgerüst, eine geflickte Stelle und ein zweiter Weg für den Strom.

| Geprüft im Spiel | Ergebnis |
|---|---|
| Jedes Leitungsende sitzt an seinem Modul | 138 von 138, größter Abstand 1 mm |
| Probeschnitt: genau das Richtige fällt aus, Flicken heilt es | 69 von 69 Leitungen |
| Module und Bauteilsorten schräg durchgeschnitten | 84 von 84 zerfallen |
| Ausbauen | offenes Rohr leckt, ohne Träger löst sich das Modul |
| Begehbar für den Marder | alle acht Räume, Rumpf, Ausleger und Gondeln |

**So ändert man es**
1. Eine Modulart steht in `tools/steckbriefe.py`. Danach rückt `tools/anschluesse.gd` ihre Anschlüsse genau auf die Oberfläche des Modells.
2. `python tools/plan_pruefschiff.py` baut den Plan mit den Bauweisen aus [SCHIFFBAU.md](SCHIFFBAU.md) und meldet Verstöße, zum Beispiel gekreuzte Leitungen, offene Anschlüsse oder ein Kabel durch einen Spant.
3. `tools/pruefprobe.gd -- ort=pruefschiff bau wege leitungen module ausbau` prüft im Spiel.

**Was dabei auffiel**
- Gebogene Rohre blieben früher offen, wenn man sie genau der Länge nach durchschnitt. Seit dem Schneider-Stand f00ac91 schließen sie: 12 Rohrstücke des Schiffs im Härtetest, je 9 Schnitte, keine falsche Schnittfläche. Einmal meldet er eine kleine Lücke (9 %), wenn dieselbe Bahn zweimal geschnitten wird.
- Der Rohrverteiler `wr_rohrverteiler` hat zwei rote und zwei blaue Abgänge an einem Sammelrohr. Das widerspricht Regel 4, deshalb gibt es je Medium einen eigenen Verzweiger.
- In Turm und Anbau ist der Zwischenraum schmaler als 60 cm. Dort laufen nur Leitungen, hinein kommt man nur mit dem Schneider.
- Fest verbaute Teile wie Pulte und Akkubank fallen bei jedem vollständigen Schnitt aus. Die Dreiviertelregel gilt bisher nur für Module an Halterungen.
- Löst sich ein ganzes Rumpfteil, zerfällt es in seine Einzelteile, statt am Stück wegzutreiben.

**Noch nicht gebaut:** Anschlüsse lassen sich nicht von Hand lösen.

## Stufen

| | Stufe | Fertig, wenn |
|---|---|---|
| 1 | Steckbriefe und Prüfung | alle vorhandenen Module beschrieben sind und die Prüfung die Verstöße oben meldet. Steckbriefe und Prüfung stehen, sie gelten bisher nur für das Prüfschiff |
| 2 | Frachter nach Bauart Anselm | jede Leitung an einem Anschluss endet und jeder Probeschnitt stimmt |
| 3 | Die übrigen sechs Schiffe | sie dieselbe Prüfung bestehen |
| 4 | Einstellungen | Ventil, Pumpe und Triebwerk sich falsch einstellen lassen und man es sieht. Erreicht für das Prüfschiff und neue Schiffe, die übrigen folgen mit Stufe 2 und 3 |
| später | Bewegen, bauen, fliegen | eigenes Vorhaben |

Stufe 2 ist die erste spielbare: ein Schiff, in dem man jeder Leitung folgen und die Folge jedes Schnitts vorhersagen kann.

## Technische Risiken

- **Bildrate:** Jedes Leitungsstück ist ein eigener schneidbarer Körper, im Frachter sind es heute 86. 35 davon sind Strom und Daten, die der Kabelbaum ersetzt. Dafür kommen Rohrabzweige, Pritschen und Paneele dazu. In Stufe 2 auf dem Zielrechner messen.
- **Kabelbaum als Hauptstrang:** Das Modell hat höchstens 48 Stützpunkte und wird bisher vor allem für kurze Strecken benutzt. Ab etwa 8 m wird es gröber, und bei sehr langen Kabeln greift der Schnitt an den Enden nicht mehr. Im Prüfschiff sind 11 m die Grenze, danach kommt eine Dose oder ein Verteiler.
- **Kabelbaum im Netz:** Im Prüfschiff gelöst (`world/pruefschiff.gd`): Ein Schnitt trennt Strom und Daten zugleich, eine Drahtspule flickt beides. In den übrigen Schiffen schaltet ein Kabelbaum weiter nur Lampen ab.
- **Rechenzeit der Kabel:** Bewegte Kabel sind teuer. Fest verlegte ruhen schon heute, und jenseits von 16 m rechnet keines. Mit deutlich mehr Kabeln muss das neu gemessen werden.
- **Paneele:** Jedes lösbare Paneel ist ein weiteres Teil. Es gibt sie nur dort, wo wirklich eine Leitung liegt.
- **Sonderfälle im Code:** `world/werft.gd` erkennt manche Geräte am Namen, etwa Triebwerke. Das muss auf die Modulart umgestellt werden, sonst greifen die Steckbriefe nicht.
- **Handarbeit geht verloren:** `tools/plan_risse.py` überschreibt sechs Baupläne. Änderungen gehören in dieses Skript.
- **Spätere Bewegung:** Leitungen, Lecks und Kraftfelder haben heute feste Orte in der Welt. Neue Teile sollten ihre Lage relativ zum Schiff speichern.

## Neue Möglichkeiten für Module (27.12.2026)

Was seit dem letzten Stand dazugekommen ist und wie Module davon Gebrauch machen:

| Möglichkeit | Wo | Wirkung |
|---|---|---|
| **Fangnetz** | `world/fangnetz.gd` | Ein Netzmodell mit Quader hält lose Teile fest und fängt Hereinfliegendes bis 4 m/s. Zerschnitten gibt es alles frei. Gebraucht für Händlerschiffe. |
| **Erde** | `world/stoffe.gd` | Eigenes Material, zerbröselt beim Schneiden ins Nichts. Module dürfen Erde enthalten, sie ist nie Beute. |
| **Wasser** | `world/stoffe.gd` | Pegel im Behälter, Blasen beim Aufschneiden, Saugdüse, Sichtrohre, Aufnahme an Tank oder Auffangbecken. Ein Modul "Wasserbehälter" braucht nur das Meta `pegel`. |
| **Lampen** | `world/werft_lampen.gd` | Jede `ut_lampe_*` leuchtet und zerbricht bei Stoß. Gilt in jedem Level, kein Anschluss nötig. |
| **Stasefeld** | `world/stasefeld.gd` | Rahmen hält Loses und Bruchstücke fest (aus, träge, voll), 12 kW. |
| **Traktor** | `world/werft_traktor.gd` | Schale zieht oder stößt, Ring fördert, Stab in der Hand. |
| **Verpackung, Schweißen** | `world/werft_verpackung.gd`, `werft_schweissen.gd` | Lose Teile werden zum Paket, Schweißarm und -zange verbinden Teile, Flickplatte wird angeschweißt. |
| **Containerrahmen** | `world/werft_rahmen.gd` | Container rasten mit vier Halterungen ein, Schnitt gibt sie frei. |
| **Greifarm mit Kopfwechsel** | `world/werft_arm.gd` | Zange, Kralle, Saugnapf. Antrieb am Stellwerk einschalten, Pult mit B. |
| **Anzeigen** | `world/werft_anzeige.gd` | Monitor- und Skalenwand zeigen echte Werte aus dem Stellwerk. |
| **Sprengen** | `world/abbau_sprengen.gd` | Ladungsrohre im Bohrloch, Kappe, Zünder, Erzbrocken. |
| **Railgun** | `world/abbau_railgun.gd` | Metallgeschosse mit Zielfunktion (vom User bestellt, Ausnahme zur Regel "keine Waffen"). |

### Wie ein neues Modul davon Gebrauch macht
- **Lose Ware im Netz:** Netzmodell als festen Loot setzen, dann `Fangnetz.anlegen(level, netz, lokale_mitte, halbe_Kanten)`. Die Ware als lose Loot hineinlegen.
- **Verkleidung:** Als eigenes Teil mit Clips bauen, jeden Clip als Halterung (`level._halterung`) anmelden. Wird der letzte durchtrennt, fällt das Paneel ab.
- **Wasser:** Behälter bekommt Meta `pegel` (Liter), Ziele sind `ut_wassertank_sichtglas` und `ut_auffangbecken`, Rohre `ut_sichtrohr_*`.
- **Neue Geräte** wie bisher über `_geraet(...)` in `world/abbaubau.gd` oder `world/werftbau.gd` mit Steckbrief und `_bedienung(...)`.

### Modelle für Module
Teile in `ut_` (Werft, rostig) und `lx_` (zivil, weiß). Regeln und Maße in `MODELL_VORGABEN.md`, Teilelisten in `KONZEPT_UTILITY.md` und `KONZEPT_HANDEL.md`, Bauteilkatalog in `BAUTEILE.md`.

### Noch nicht verdrahtet
Paneele und Kabelbäume der Yacht, Fangnetze an den Händlerschiffen, Handelswaage und Preise, Erdmodelle im Level. Die neuen Schiffe (Kleinboote, Rohrrig-Boote, Yacht, Händler) sind Plan und Risszeichnung, noch kein Ort.

## Offene Punkte

1. **Anschlüsse lösen:** nur schneiden oder auch von Hand abkuppeln? Vorschlag: beides. Abkuppeln ist langsam und sauber, Schneiden schnell und kostet Wert.
2. **Wasser und Luft:** Vorschlag: behalten, aber nur dort, wo ein Gerät sie braucht.
3. **Featurelock:** Vorschlag: Die Stufen 1 bis 3 gelten als Korrektur, weil sie Schiffe an die eigenen Regeln anpassen. Stufe 4 ist auf Wunsch des Users vorgezogen. Marder und Schnitt bleiben unberührt.
4. **Altes Wrack:** Es wird gerade in einer anderen Sitzung auf die neue Bauweise umgestellt. Danach sollte es dieselbe Prüfung durchlaufen.
5. **Crewkabinen:** Sie sind abgenommen und bleiben, wie sie sind. Zu entscheiden ist, ob dort nur die Attrappen hinter offenen Paneelen ersetzt werden.
