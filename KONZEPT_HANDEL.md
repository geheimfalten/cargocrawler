# Konzept: Handel, Geld und Rucksack

Stand: 25.12.2026. Gebaut sind Stufe 1 (Turnbeutel, Bergenetz) und ein Versuch zu Stufe 2: drei begehbare Händlerschiffe mit offenen Warenhäusern. Dazu das Tragegestell, das Gepäck beim Ortswechsel und ein Buch je Händler. Der Rest ist Entwurf. Die Zahlen sind mit `python tools/handel_rechnen.py` durchgerechnet. Zeiten sind geschätzt und müssen im Spiel gemessen werden.

## Worum es geht

Geld soll Entscheidungen erzeugen statt nur hochzuzählen: Baue ich den Tank ein, verkaufe ich ihn hier, oder bringe ich ihn dorthin, wo er fehlt?

**Drei Größen, drei Wege**

| Größe | Beispiel | Transport | Wofür |
|---|---|---|---|
| klein | Platine, Konserve | Rucksack | bergen, tauschen |
| mittel | Tank, Reaktor, Pumpe | Pfoten, Tragegestell, Greifarm | einbauen oder verkaufen |
| groß | Frachtcontainer | Laderaum, drei Stück je Schiff | Fracht |

## Ausgangslage

Gezählt im laufenden Spiel am 25.12.2026, vor Stufe 1:

| Befund | Zahl |
|---|---|
| Ramsch lohnt den Weg nicht | 125 lose Teile im Wrack, zusammen 1.251 Cr, also 10 Cr je Stück. Getragen wird immer nur eines |
| Geld kauft nichts | Credits erscheinen nur in der Anzeige |
| Doppelt bezahlt | Die fünf Teile fürs eigene Schiff bringen Geld und gelten trotzdem als behalten |
| Erinnerungsstücke werden zu Schrott | Die 48 Hinterlassenschaften verkauft das Bergenetz für zusammen 553 Cr |
| Zerlegen lohnt nicht | 79 Gegenstände bringen zerlegt 1.073 Cr statt 5.377 Cr |

## Der Rucksack

Er ist ein echter Gegenstand auf dem Rücken, kein Menü. Man kann ihn absetzen, vorausschieben, verlieren und wiederfinden.

| | Turnbeutel | Tragegestell |
|---|---|---|
| Woher | hängt schon im Crewtrakt am Haken | kaufen, 450 Cr |
| Platz | 12 Felder | 24 Felder |
| Außen dran | nichts | ein Modul bis 40 kg, die Pfoten bleiben frei. T hängt an und nimmt ab |
| Bringt je Gang | rund 10 Funde | rund 23 Funde |

- **Felder:** Jeder Gegenstand hat in `data/items.json` schon eine Größe in Feldern und eine Stapelzahl. Beides wird endlich benutzt.
- **Gewicht:** Es gibt keine Obergrenze. Die Masse zählt einfach mit: Gerechnet wird gegen das eigene Gewicht: Bei drei Vierteln davon ist man rund ein Viertel langsamer und kann nicht mehr rennen.
- **Enge Stellen:** Mit Rucksack ist man höher. Bleibt er hängen, rutscht er ab, sein Inhalt bleibt drin. Vor einem kleinen Schnittloch setzt man ihn besser ab und schiebt ihn voraus.
- **Zu groß** ist alles über 55 cm, zum Beispiel ein Batteriekern.
- **Stöße:** Ist er offen, während es kracht, fliegt der Inhalt durch den Raum.
- **Bedienung:** T steckt ein, was man trägt oder ansieht. Ohne beides setzt T den Beutel ab und wieder auf. C öffnet ihn, dann wählt das Mausrad und Linksklick nimmt heraus. Die Welt läuft weiter.
- **Verloren gibt es nicht:** Liegt er irgendwo, zeigt ihn eine Wegmarke.

**Warum nur zwei Größen?** Der Sprung von einem Fundstück auf zehn bringt gut das Dreifache (280 gegen 938 Cr je Stunde). Mehr Platz bringt danach nur noch wenig (1.118 Cr). Beim Tragegestell zählt deshalb das Modul, das außen dranhängt.

## Verkaufen

### Das Bergenetz
Es nimmt alles, sofort und immer, zahlt aber nur den **halben Wert**.
- Die fünf Teile fürs eigene Schiff werden eingelagert und nicht bezahlt.
- Hinterlassenschaften nimmt es nicht an.
- **Beutel hineinhalten:** Der Inhalt wird Stück für Stück verkauft. Schiffsteile, Flickzeug und Erinnerungsstücke bleiben drin.

### Die Händler

Drei Schiffe mit je eigener Art einzukaufen. Alle sind begehbar, schneidbar und nach [SCHIFFBAU.md](SCHIFFBAU.md) gebaut.

| | Kontor | Krämer | Tauschhof |
|---|---|---|---|
| Handelt mit | Modulen | Kleinteilen und Vorräten | Schrott und Containern |
| Laden | Halle, 14 m, Maschinen auf Vorführsockeln | Ladenraum, 9 m, Regale und Wühlkörbe | Ladehof, 13 m, mit Kran und Presse |
| Zugang | ein breites Tor | zwei Marktfenster, man kauft im Vorbeiflug | auf beiden Seiten offen, man fliegt hindurch |
| Zahlt gut für | Module | Persönliches, Elektronik, Vorräte | Schrott, Mechanik, Container |
| Kasse | 900 Cr | 400 Cr | 500 Cr |
| Stimmung | ordentlich, alles beschriftet | vollgestopft, bunte Lampen | laut, ölig, freundlich |

### Offene Warenhäuser

**Es gibt kein Kaufmenü.** Was man kaufen kann, steht, hängt oder liegt wirklich da.

1. **Nehmen:** Man greift ins Regal, trägt das Teil herum oder steckt es in den Beutel. Wer es zurücklegt, hat es zurückgelegt.
2. **Kasse:** Ihr Bildschirm listet auf, was man bei sich hat, die Summe und das eigene Geld. B bezahlt.
3. **Verkaufen:** Man legt etwas in den Korb der Schwingwaage. Sie rüttelt es: Schweres schwingt langsam, Leichtes schnell. Danach steht auf dem Bildschirm, wie der Preis zustande kommt. B nimmt an, wer nicht will, nimmt es wieder heraus. Ein ganzer Beutel geht auch.
4. **Anschreiben:** Wer mit unbezahlter Ware hinausfliegt, stiehlt nicht, sondern lässt anschreiben. Ab 300 Cr verkauft der Laden nichts mehr, bis das Buch leer ist. Was man auf der Waage verkauft, tilgt zuerst.

**Warum so?** Man sieht Größe, Zustand und Anschlüsse eines Moduls vor dem Kauf. Und das Tragen bleibt Teil des Spiels: Ein Reaktor für 748 Cr muss auch durchs Tor.

- **Die Barschaft ist begrenzt.** Darüber hinaus gibt es Gutschrift, die beim Einkauf ein Zehntel mehr zählt. So entsteht Tauschhandel von selbst.
- **Er merkt sich, was er schon hat:** Jedes weitere Stück derselben Warengruppe bringt 6 Prozent weniger. Mit jedem Umlauf (vier Minuten) erholt sich ein Viertel davon.
- **Aufrüstungen gibt es nur einmal:** das Tragegestell beim Krämer, Düsenpatrone (600 Cr) und Schneidkopf (900 Cr) im Kontor.
- **Verkaufte Ware fehlt im Regal,** zwölf Minuten lang. So lange dauert es ungefähr auch, bis die Kasse wieder voll ist.
- **Keine Waffen, keine Medizin zum Benutzen:** Verkauft wird nur, was im Spiel etwas bewirkt oder sich weiterverkaufen lässt.
- **Strom gehört dazu:** Kasse und Waage hängen am Kabelbaum. Wer ihn durchtrennt, macht den Laden zu, auch für sich selbst.

### Wer dort arbeitet
Noch niemand: Es gibt bisher keine anderen Figuren im Spiel. Die Läden sind deshalb als Selbstbedienung gebaut, mit einem Buch an der Kette und einem Blechmarder als Werbefigur. Ob Leute dazukommen, ist offen.

### So entsteht ein Preis

> Preis = Grundwert x Zustand x Ort x Markt x Ankauf (0,75) x Sättigung

| Zustand | Faktor |
|---|---|
| sauber ausgebaut | 1,0 |
| abgerissen | 0,9 je Halterung |
| angeschnitten | nach Restanteil, dazu 0,8 |
| abgetrenntes Stück | nach Anteil, dazu 0,6 |
| leerer Tank | 0,35 |

Diese Abzüge rechnet das Spiel heute schon. Neu ist, dass der Bildschirm sie nennt, zum Beispiel: „zwei Halterungen abgerissen“. So lernt man, dass sauberes Ausbauen Geld bringt.

## Was daraus noch folgt

| Vorhaben | Idee | Stand |
|---|---|---|
| **Vorführsockel** | Maschinen stehen angeschlossen auf dem Sockel. Später laufen sie dort zur Probe | Sockel gebaut, Probelauf offen |
| **Zurückkaufen** | Was man verkauft hat, steht danach mit Aufschlag im Regal | offen |
| **Schrottpresse** | macht aus Hüllenresten Würfel. Die sind klein, stapelbar und bringen mehr je Gang | Modell gebaut, Wirkung offen |
| **Containergestelle** | halten Fracht außen und in der Halle fest, der Kran setzt um | Modell gebaut, Umsetzen offen |
| **Andocken** | Ein Gittersteg verbindet Händler und Unterschlupf | Modell gebaut, Ruf über Funk offen |

**Automatik an Bord:** Anzeigen, Laufschrift, Fühler und Regeln der Händlerschiffe stehen in [KONZEPT_AUTOMATIK.md](KONZEPT_AUTOMATIK.md).

## Der Markt dahinter ✅

Preise folgen einer kleinen Wirtschaft, die immer weiterläuft (`markt.gd`, Zahlen und Texte in `data/markt.json`, alle Namen und Meldungen sind Platzhalter). Ein Tag dauert eine Minute Spielzeit.

| Handelsziel | Art | Sektor | Stellt her | Braucht |
|---|---|---|---|---|
| Ozeanplanet | Planet | Innerer Sektor | Module, Persönliches, Vorräte | Elektronik, Mechanik, Container |
| Außenposten | Station | Randsektor | Elektronik | Vorräte, Persönliches, Bauteile |
| Wanderflotte | Flotte | zieht alle zwei bis drei Wochen um | Schrott, Container | Module, Bauteile, Mechanik, Vorräte |
| Schmelzmond | Mondbasis | Wüstensektor | Bauteile, Mechanik | Schrott, Vorräte, Persönliches, Module |

- **Entfernung zählt:** Die Körper wandern auf ihren Bahnen, ein Weg dauert deshalb zwei bis acht Tage. So lange sind die Boote unterwegs, und so viel älter ist, was man von dort weiß.
- **Drei Händlertypen:** Der Laden bleibt am Platz, sein Boot fährt. Das Kontor (Fernhändler) nimmt weite Wege für Module in Kauf. Der Krämer (Nahversorger) fährt lieber kurz und nimmt von allem etwas. Der Tauschhof (Verwerter) holt, was andere loswerden wollen.
- **Ankauf:** Ein Händler zahlt nach der Lage am Ziel seiner nächsten Fahrt, 0,75- bis 1,5-fach. Die Waage nennt den Grund, zum Beispiel „Schmelzmond: knapp x 1,30“.
- **Verkauf:** Kommt sein Boot voll zurück, wird die Ware bis zu ein Fünftel billiger. Im selben Laden kaufen und zurückverkaufen bringt nie Gewinn. Zwischen zwei Läden sind bis etwa 30 Prozent drin, begrenzt durch Kasse und Sättigung.
- **Der Spieler wirkt mit:** Was man verkauft, fährt mit dem nächsten Boot mit, senkt dort den Preis und kann selbst zur Schlagzeile werden.
- **Schlagzeilen** entstehen aus der Rechnung, nicht umgekehrt: 18 Ereignisse ändern Herstellung und Verbrauch, dazu Mangel, Überfluss, Lieferungen und Umzüge der Flotte. Zu lesen im Teilekatalog (Gruppe Markt), auf den Leuchtbändern der Händler und die wichtigsten kurz am Bildschirmrand.
- **Nicht bereisbar:** Zu den vier Zielen fahren nur die Boote der Händler, der Spieler erfährt davon über Preise und Schlagzeilen. Vor jeder Fahrt wählt jedes Boot neu, wohin es sich lohnt.

### Aufträge ✅

Fehlt am Ziel der nächsten Fahrt etwas, sucht der Händler eine feste Zahl davon, zum Beispiel fünf Stück Elektronik (`auftrag.gd`).

- **Kein Annehmen:** Der Auftrag hängt einfach da. Man liest ihn an der Kasse, auf dem Leuchtband oder im Teilekatalog unter Markt, Aufträge.
- **Lohn:** Jedes Stück wird normal bezahlt. Mit dem letzten kommen 50 Prozent auf alles dazu, was man dafür abgegeben hat. Die Waage zeigt den Stand.
- **Frist:** 18 Tage, also 18 Minuten. Danach verfällt nur der Zuschlag.
- **Kein Kreislauf:** Was man im selben Laden gekauft hat, zählt nicht.
- **Stammkunde:** Jeder erfüllte Auftrag erlaubt 100 Cr mehr im Buch, höchstens 600 Cr insgesamt.
- **Erz zählt als Schrott:** Ein Schrottauftrag des Tauschhofs lässt sich an der Abbaustation erfüllen.

### Gebrauchtes ✅

Der Tauschhof verkauft neben Schrott und Containern gebrauchte Module und Kleinteile für 60 Prozent des Neupreises. Sie tun dasselbe wie neue, bringen beim Wiederverkauf aber auch nur 60 Prozent. Wer etwas einbauen will, spart. Wer handeln will, nicht. Im Bauplan steht dafür `gebraucht(...)`.

Prüfen: `tools/auftragprobe.gd` für Aufträge, `tools/marktprobe.gd` rechnet Hunderte Tage durch, `tools/marktbild.gd` prüft Preise und Blätter im Spiel.

## Fracht

**Warum Container?** Kleinkram von Ort zu Ort zu fahren, lohnt nie: Durchgerechnet deckte keine von 30 Strecken den Treibstoff. Ganze Container lohnen auf 17 von 30.

| Ware | Grundwert | Billig | Gefragt |
|---|---|---|---|
| Ersatzteile | 320 Cr | Gürtel | Asteroidengürtel, Eismond |
| Vorräte | 240 Cr | Eismond | Relais, Gürtel |
| Eis | 140 Cr | Eismond | Sonnenspiegel, Vulkanmond |
| Erz | 170 Cr | Asteroidengürtel | Gürtel, Sonnenspiegel |
| Elektronik | 480 Cr | Sonnenspiegel | Relais |
| Medizin | 420 Cr | Relais | Vulkanmond |

- **Jeder Ort hat etwas übrig und etwas zu wenig.** Das sieht man dort auch: Eisblöcke am Eismond, leere Regale am Relais.
- **Der dritte gleiche Container lohnt oft nicht mehr.** Gemischt laden ist besser.
- **Laden ist Arbeit:** mit Greifarm oder Ladekran, gesichert an der Zurrschiene. Was lose steht, nimmt beim nächsten Stoß Schaden und verliert Wert.
- **Manifeste helfen:** Der Verwaltungscomputer eines verlassenen Schiffs verrät, welche Container voll sind und was darin sein sollte.
- **Aufträge** hängen im Funkraum: eine bestimmte Ware an einen bestimmten Ort, mit festem Lohn und ohne Einsatz. Damit kann man Fracht fahren, bevor man Geld hat.

### Was eine Reise kostet
Eine Reise verbraucht Treibstoff, 1 Cr je Kilogramm. Der Kutter braucht rund 24 kg, genau den Inhalt eines kleinen Tanks.

Hier greift der Zentralcomputer ein: Mager eingestellt sind es 16 kg, fett 38 kg. Mager wird bei vollem Schub nach 34 Sekunden zu heiß, eine Reise dauert 24. Wer sparen will, landet also mit heißen Triebwerken.

## Wofür man Geld ausgibt

Das Startgebiet gibt im Netz höchstens 3.684 Cr her, bei Händlern rund 4.700 Cr. Alles auf einmal geht damit nicht, man muss wählen.

| Kauf | Preis | Wirkung |
|---|---|---|
| Treibstoff für eine Reise | 16 bis 38 Cr | |
| Drahtspule, Schlauchkupplung | 14 Cr | flickt eine Bruchstelle |
| Batteriekern | 104 Cr | startet ein totes Schiff |
| Erste Ladung Fracht | 300 bis 550 Cr | Einstieg in den Handel |
| Tragegestell | 450 Cr | 24 Felder, ein Modul außen |
| Größerer Düsenvorrat | 600 Cr | 9 statt 6 m/s für Sprünge im Feld |
| Tieferer Schneider | 900 Cr | 3 statt 2 m |
| Module fürs eigene Schiff | Wert x 1,15 | ersetzt, was man zerschnitten hat |

Keine Liegegebühren, keine Zinsen, kein Verschleiß, der nur Geld kostet.

## Verdienst im Vergleich

| Spielweise | Cr je Stunde, grob |
|---|---|
| Ramsch einzeln tragen (wie heute, halber Wert) | 280 |
| Ramsch mit Turnbeutel | 940 |
| dazu Module, alles ins Netz | 2.500 |
| bergen und dort verkaufen, wo es fehlt | 3.400 |
| nur Fracht | 1.900 |
| beides auf einer Reise | 3.400 |

**Ziel erreicht:** Bergen bleibt die Hauptsache, Fracht ist eine ruhigere Alternative, und eine Reise mit beidem kostet nichts. Das gilt auch, wenn ein Modul 90 oder 240 Sekunden braucht statt der angenommenen 150. Module sind allerdings endlich, Fracht nicht. Deshalb wird sie später wichtiger.

## Stufen

| | Stufe | Fertig, wenn |
|---|---|---|
| 1 ✅ | Turnbeutel und Bergenetz | man zehn Funde auf einmal heimbringt, das Netz halb zahlt und Schiffsteile und Erinnerungsstücke behält |
| 2 | Ein Händler am Dock | K-47 auf Ruf anlegt, Preise begründet, Geld oder Ware gibt und das Tragegestell zu kaufen ist |
| 3 | Fracht zwischen zwei Orten | drei Container geladen, geflogen und mit Gewinn verkauft sind |
| 4 | Alle Orte, Händler und Aufträge | sich jeder Ort im Angebot unterscheidet |

- **Stufe 1** steht in `rucksack.gd`, geprüft mit `tools/beutelprobe.gd`. Der Anteil des Bergenetzes ist `NETZ_ZAHLT` in `main.gd`.
- **Stufe 3 setzt Reisen voraus** (`KONZEPT_ORBIT.md`, Stufe 5).
- **Technik:** Preise und Orte kommen in eine Datei `data/handel.json`, die Spiel und Rechnung gemeinsam lesen.

## Offene Punkte

1. **Halber Wert im Netz:** Ohne diesen Abstand braucht niemand einen Händler. Dafür fühlt sich das Netz schlechter an als heute.
2. **Turnbeutel als erster Rucksack:** Er gehört bisher S. Falk, und sein Text lautet: „Zu leicht, um voll zu sein. Zu schwer, um leer zu sein.“ Was ist drin? Das ist Sache der Geschichte.
3. **Wer sind die Händler?** Vorschlag: Leute mit Alltag statt Zwielicht, passend zum Ton der Datenbank.
4. **Namen der Orte** sind Arbeitstitel aus dem Orbitkonzept.
