# Bauteile: Abgleich mit der Research-Liste

Stand: 27.12.2026. Grundlage ist die Liste des Users zu Modulen aus Shortest Trip to Earth, Space Engineers, FTL, Cosmoteer und Barotrauma. Jeder Punkt daraus steht hier genau einmal: neu modelliert, schon vorhanden oder gestrichen.

## Neu modelliert (Codex)

Alle 18 stehen in der Modulmesse (`ort=pruefschiff plan=messe`, gleich am Eingang) und **wirken** (`world/bordgeraete.gd`, geprüft mit `tools/bordprobe.gd`, nicht von Hand gespielt). Was genau sie tun, steht in [REGELN.md](REGELN.md#bordgeräte-und-kabelschießer). Strom bekommen sie über den Kabelschießer. Lose liegen sie im Wrack und auf sieben Schiffen. Ein Katalogblatt fehlt ihnen noch.

| Aus der Liste | Gerät | Modell | Wirkung in Kürze |
|---|---|---|---|
| Batterien & Kondensatoren | Kondensatorbank | `nm_kondensator` | fängt kurze Lastspitzen ab, angeschnitten entlädt sie sich schlagartig |
| Sicherungsblöcke | Sicherungsblock mit Patronen | `nm_sicherung`, `nm_sicherungspatrone` | brennt bei Überlast durch, neue Patrone einstecken |
| Redundanz-Switches | Umschalter | `nm_umschalter` | wählt zwischen zwei Zuleitungen |
| Generatoren | Zerfallsbatterie | `nm_zerfallsbatterie` | wenig Strom ohne Treibstoff, strahlt (Strahlungsmesser) |
| Wärmepumpen | Wärmepumpe | `nm_waermepumpe` | mehr Kühlung gegen Strom |
| Radiatoren | Klappradiator | `nm_klappradiator`, `nm_radiatorlamelle` | kühlt nur ausgeklappt |
| Gyroskope | Kreiselblock | `nm_kreisel`, `nm_kreiselrad` | Loses in der Nähe kommt zur Ruhe, der Rotor hat Schwung |
| Radar | Suchradar | `nm_radar`, `nm_radarbalken` | zeigt treibende Teile in der Nähe |
| Verbundpanzerung | Prallschild | `nm_prallschild` | fängt Trümmer ab, zwei Lagen mit Abstand |
| Magnetgreifer | Magnetgreifer | `nm_magnetgreifer` | greift Stahlteile ohne Finger |
| Fabrikatoren, 3D-Drucker | Teiledrucker | `nm_teiledrucker`, `nm_druckkopf` | macht aus Schrott Flickzeug |
| Sortierer | Erzsortierer | `nm_sortierer`, `nm_sortierklappe` | trennt taubes Gestein vom Erz |
| CO2-Scrubber | CO2-Filter mit Patronen | `nm_co2filter`, `nm_co2patrone` | Patrone verbraucht sich |
| O2-Generatoren | Sauerstofferzeuger | `nm_sauerstofferzeuger` | macht aus Wasser und Strom Sauerstoff für den Flaschenfüller |
| Feuerlöschung | Löschanlage | `nm_loeschanlage` | löscht Flammen im Raum, danach leer |
| Trainingsraum | Zuggerät | `nm_zuggeraet` | misst, wie stark du ziehst |
| Drohnenbucht, Reparatur-Roboter | Drohnenbucht und Flickdrohne | `nm_drohnenbucht`, `nm_flickdrohne` | flickt eine Leitung, wenn sie eine Drahtspule hat |
| Timer | Zeitschaltuhr | `nm_zeitschaltuhr` | schaltet im Takt durch, was dahinter hängt |

**Ausnahme bei den Waffen:** Die Railgun hat der User am 27.12.2026 eigens bestellt. Sie steht spielbar auf der Abbaustation, siehe KONZEPT_MODULE.md.

## Schon vorhanden

| Aus der Liste | Im Spiel |
|---|---|
| Reaktoren (mit Überhitzung) | Reaktor in vier Ausführungen, Bordreaktor, Mondreaktor |
| Solargeneratoren | `vm_solarfluegel`, `mt_solarfeld`, `gw_solar` |
| Batterien | Akkubank in fünf Ausführungen, Batteriekern |
| Kabelbäume, Leistungsverteiler, Relais | Kabelbaum, Verteiler, Schaltschrank, Dose |
| Radiatoren fest, Kühlkreislauf | `radiator`, Kühlfläche, Wärmetauscher, Wasseraufbereiter |
| Schubdüsen und Triebwerke | Haupttriebwerk in vier Ausführungen, sechs Bauformen |
| RCS-Thruster | Steuerdüse, Navigationsdüse, `nd_vierer` |
| Navigationscomputer, Treibstofftanks | Navigationscomputer, Tank, Reservetank, Kugeltank |
| Lidar, Langstrecken-Scanner | Lidar der Abbaustation, `vm_lidar`, Messschüssel, Teleskop, Scanner des Marders |
| Dock- und Kopplungsringe | Dockingkragen, Andockkragen, `dock_ring`, Faltenbalg |
| Flares | Magnesiumfackel |
| Leichte Hüllen, Schotts, Hangartüren | Hüllenfelder, Schott, Schleuse, Hangartor, Torflügel |
| Bohrer, Salvage-Laser | Bohrlafette, Fräsarm, Handbohrer, Plasmaschneider, Schneidportal |
| Traktorstrahlen | Traktortunnel |
| Raffinerien, Recycling-Öfen | Schmelzofen, Brecher, Schrottpresse |
| Frachträume, Förderbänder, Rohrleitungen | Laderäume, Container, `mt_foerderband`, Rohre und Verzweiger |
| Treibstoff- und Gastanks | Tanks, Druckflaschen, Sauerstoffflasche, Flaschenfüller |
| Druckschleusen, Lüftungsblöcke | Schleuse, Lüfter, Luftaufbereiter, Luftkanäle |
| Brücke, Cockpit, Quartiere, Kantine | vorhanden, die Crewkabinen sind abgenommen |
| Krankenstation | eingerichtet im Rätselschiff, nur als Kulisse |
| Bord-KI, programmierbare Blöcke, Sensoren | Zentralcomputer, Automatikrechner, drei Fühlerarten |

## Gestrichen

| Aus der Liste | Warum |
|---|---|
| Laser-Türme, Raketenwerfer, Flak und CIWS, Munitionsförderung, Zielcomputer | Keine Waffen (KONZEPT_HANDEL.md). Es gibt keine Gegner, und der Ton bleibt alltäglich |
| Deflektorschilde, Regenerations-Bojen, ECM und Störsender, Täuschkörper, Reaktivblöcke | hängen am Kampf, ohne Beschuss keine Aufgabe |
| Trägheitsdämpfer | Trägheit ist der Kern der Steuerung |
| Antimaterie-, Fusions- und Ionentechnik | passt nicht zur gebrauchten Industrie. Ein Spaltreaktor reicht |
| Heilung und Moral | Medizin zum Benutzen ist ausgeschlossen, eine Crew mit Werten gibt es nicht |
| Dekompression | bewusst später: Druckzonen kommen erst im Forschungsschiff |

## Wieder aufgenommen

| Aus der Liste | Stand |
|---|---|
| Warp-Kerne, Sprungantriebe | zuerst gestrichen, am 27.12.2026 auf Wunsch des Users zurück: Gereist wird künftig über FTL-Module. Modelle in `models/sprung.gd`, Ablauf als Vorschlag in KONZEPT_SPRUNG.md, im Spiel noch nichts eingebaut |

## Werft-Bauteile

Für Utility-Schiffe (Container, Schweißen, Feldtechnik, Greifarme, Sprengstoff, Gerüste, Instrumente) gibt es 80 weitere Modelle, siehe KONZEPT_UTILITY.md.

## Die Design-Dimensionen der Liste

- **Innen oder außen:** Nur außen montiert werden Klappradiator, Radar und Prallschild. Alles andere steht innen.
- **Kettenreaktionen:** Treibstoff brennt und Lecks schieben, ganze Module explodieren nicht. Die Kondensatorbank wäre der erste Kandidat dafür.
- **Größen:** Es bleibt bei festen Plätzen mit Halterungen und Anschlüssen, ohne Raster.
