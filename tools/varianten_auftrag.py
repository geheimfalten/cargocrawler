"""Schreibt die Codex-Auftraege fuer die Modulvarianten: python tools/varianten_auftrag.py
Masse, Anschluesse und Haltepunkte kommen aus data/module.json und data/masse.json. Danach je Linie: bash tools/codex_job.sh var_LINIE"""
import json

ART = json.load(open("data/module.json", encoding="utf8"))
MASS = json.load(open("data/masse.json", encoding="utf8"))
z = lambda v: "(" + ", ".join(f"{c:.3f}".rstrip("0").rstrip(".") for c in v) + ")"

BESONDERS = {
    "akkubank": "Drei leere Fächer müssen wirklich frei sein, je 0.66 breit, 0.56 hoch und nach -Z offen, Mitte bei x = -0.8, 0, 0.8 und y = 0.15, z = -0.05, Rückwand der Fächer bei z = 0.18 oder dahinter: Dort rasten später Batteriekerne ein.",
    "triebwerk": "Glocke öffnet nach +Z, ist innen hohl, Wand mindestens 0.05 dick, das Profil läuft außen hoch und innen zurück. Alles Technische sitzt vorn bei -Z.",
    "steuerduese": "Kleine Schubdüse, Glocke öffnet nach +Z, innen hohl mit mindestens 0.03 dicker Wand.",
    "steuercomputer": "Auf der Vorderseite ein Bildschirm: Glasmitte genau bei (-0.22, 0.49, -0.036), Glas 0.53 breit und 0.37 hoch, eben und senkrecht, Blick nach -Z, nichts davor. Das Glas selbst dunkelgrün modellieren.",
    "reaktor": "Stehender Zylinder um Y, der leuchtende Kern (Leuchten etwa 0.8) ist durch Fenster oder Streben zu sehen.",
    "schwerkraftplatte": "Flache Bodenplatte, die Oberseite zeigt nach +Y.",
    "ventil": "Die Leitung läuft entlang Z hindurch, Bedienung nach oben oder zur Seite.",
    "tank": "Liegender Druckbehälter entlang Z, massiver geschlossener Körper genügt, innen nicht hohl.",
    "verteiler": "Vier Kabelabgänge oben, vier unten. Vorderseite nach -Z mit Sicherungen oder Schaltern.",
    "flutlicht": "Fuß unten, Leuchte strahlt nach -Z, Leuchtfläche mit Leuchten 0.9.",
}

LINIEN = {
    "eigenbau": ("eb", "Eigenbau", """Selbst gebaut von Leuten ohne Geld, aber mit Ahnung: aus Kanistern, Autoteilen, Blechresten, Lochblech, Winkeleisen, Schlauchschellen, Kabelbindern, Klebeband und verschiedenfarbigen Ersatzteilen. Nichts passt ganz zusammen, alles hat einen Grund. Schief sitzende Teile (3 bis 8 Grad), dicke Schweißraupen, verschiedene Schrauben, mit Filzstift beschriftet (label, kurze Wörter wie AUF, NICHT ZU, HEISS, OK 3/7). Farben zusammengewürfelt: verblichenes Rot, Baumaschinengelb, blankes Blech, Grundierungsgrau, ein türkises Fremdteil. Keine Firmennamen.""",
        {"pumpe": "aus einer umgebauten Waschmaschinenpumpe und einem Bohrmaschinenmotor auf einem Winkeleisenrahmen, Keilriemen mit zwei Scheiben, Marmeladenglas als Schauglas",
         "akkubank": "Regal aus Winkeleisen und Sperrholzplatten, dahinter Autobatterien mit Kupferschienen, Spanngurt, Voltmeter aus einem alten Auto",
         "verteiler": "offene Holz- oder Blechkiste mit bunten Schraubsicherungen, Lüsterklemmen, einem Haushaltsschalter und einer schief hängenden Klappe",
         "tank": "drei zusammengeschweißte Fässer entlang Z, dicke Nähte, Spannringe, aufgeschraubte Flickbleche, Peilstab, selbst gebauter Tragrahmen",
         "wasseraufbereiter": "zwei blaue Plastikfässer und ein Gartenfilter auf einem Metallregal, Schläuche mit Schellen, Trichter, Einmachglas",
         "flutlicht": "zwei Autoscheinwerfer auf einem Stativ aus Gerüstrohr, Blechschirm aus einer Backform",
         "funkgeraet": "offenes Metallregal mit zerlegtem Amateurfunkgerät, freiliegende Platinen, Kupferspule um eine Flasche, Kopfhörer am Haken, Telefonhörer",
         "steuerduese": "Glocke aus zusammengeschweißten Blechstreifen, Feuerlöscherflasche als Brennkammer, Drahtgeflecht, Schlauchschellen",
         "pflanzregal": "Baumarktregal mit abgeschnittenen Kanistern voller Erde und grüner Pflanzen, Lichterkette, Tropfschlauch, Rettungsfolie als Rückwand"}),
    "haushalt": ("os", "Ostrava Bordbedarf", """Günstige Massenware für Privatleute, Marke OSTRAVA (erfunden). Gehäuse aus dickem Kunststoff mit großen Radien (0.03 bis 0.06), wenige große Bedienelemente, alles verkleidet, sichtbare Trennfugen, Schnappverschlüsse, Lüftungsschlitze, aufgeklebte Bedienhinweise als label (START, FILTER, 90 TAGE). Freundlich, aber dünn gebaut und angegilbt. Farben: Cremeweiß (e8dcc2), Ziegelrot (7c3512) als Marke, dazu Senfgelb oder Mintgrün als Akzent, dunkelbraune Füße. Label OSTRAVA klein auf jedem Gerät.""",
        {"pumpe": "rundliches Gerät wie eine Küchenmaschine, ein großer Drehknopf, Schauglas",
         "akkubank": "weißer Kasten wie ein Kühlschrank im Querformat, drei Fächer mit rotem Rand, Ladeanzeige als Balken",
         "verteiler": "Haussicherungskasten mit abgerundeter Klappe, acht bunte Kippschalter, kleines Sichtfenster",
         "wasseraufbereiter": "Wasserspender: durchsichtig blaue Filterflasche oben, Zapfhahn, Tropfschale, Gehäuse mit rundem Bauch",
         "luftaufbereiter": "großes Klimagerät mit Lamellen, herausziehbarer Filterlade, Duftstein-Halter, rundem Drehregler",
         "flutlicht": "Campingleuchte in Gerätegröße, runder Schirm, Tragebügel, dicker Fuß",
         "funkgeraet": "Wohnzimmerradio: Holzfurnier-Streifen, Stoffbespannung als dunkles Lautsprecherfeld, große Skala, zwei Drehknöpfe",
         "pflanzregal": "Kräutergarten-Set: vier Schalen mit Klarsichthauben, warmweiße Leuchtleiste, kleiner Wassertank mit Füllstrich"}),
    "industrie": ("in", "HBS und TKM Schwerlast", """Schwere Industrieausführung für Werften und Bergbau, Marken HBS (Maschinen, Treibstoff, Antrieb) und TKM (Licht, Halter). Überdimensioniert: Gussgehäuse mit Rippen, dicke Flansche mit vielen Bolzen, Hebeösen, Schutzbügel aus Rohr, Typenschilder, Druckuhren, Handräder, rote und gelbe Warnkanten. Man kann darauf stehen. Farben: tiefes Maschinenblau (24507c) für HBS, Sandbraun (b99a6e) und Schwarz für TKM, Gussgrau (8d8f89), blanke Flansche. Label HBS oder TKM groß eingegossen, dazu Lasten wie 40 T oder MAX 12 BAR.""",
        {"pumpe": "dreistufige Kreiselpumpe: Spiralgehäuse, dicker Elektromotor mit Kühlrippen quer dazu, Kupplungsschutz, Handrad, zwei Druckuhren",
         "tank": "dickwandiger Druckbehälter mit gewölbten Böden, vier Verstärkungsringen, Mannloch mit 16 Bolzen, Schutzrahmen aus Rohr, Stoßecken",
         "druckregler": "massiver Gussblock mit großer Federhaube, Sicherheitsventil mit Hebel, zwei Druckuhren, Handrad",
         "triebwerk": "Schwerlasttriebwerk: kurze, sehr dicke Glocke mit Kühlrohren und fünf Verstärkungsringen, zwei Turbopumpen, dicke rote Leitungen, Schubrahmen aus Trägern",
         "steuerduese": "gepanzerte Düse im Gusskorb mit Schutzgitterstäben, doppeltes Ventil",
         "reaktor": "Reaktor im Stahlkäfig: acht dicke Zuganker, Rippenmantel, schmale Fensterschlitze, Hebeösen oben",
         "flutlicht": "Bergbaustrahler: vier runde Leuchten im Schutzkorb auf schwerem Gussfuß, Kühlrippen hinten",
         "ventil": "Keilschieber mit großem Handrad oben, Joch und Spindel, dicke Flansche mit je acht Bolzen, Kette mit Schild"}),
    "baureihe1": ("g1", "Baureihe 1", """Erste Generation, rund achtzig Jahre alt, von ASTERION (Energie) und VEKTRA (Rechner). Gebaut, als Handarbeit billiger war als Elektronik: genietete Blechschalen, Messing und Kupfer, Bakelit, Porzellanisolatoren, Glasröhren mit warmem Glimmen, runde Zeigerinstrumente mit cremefarbenem Blatt, Hebel mit Kugelgriff, gegossene Zierleisten. Größer und schwerer als nötig, ehrwürdig und verbeult. Farben: dunkles Flaschengrün (2f4a3c), Messing (a07c3c), Kupfer (8f5a3a), Bakelitbraun (3a2820), Creme (d8d2bd). Anschlüsse mit stil "alt" holen. Label ASTERION oder VEKTRA, dazu BR 1 und eine Nummer.""",
        {"reaktor": "bauchiger Kessel mit Bullaugen, in denen es bernsteinfarben glüht, Kupferspulen, Nietenreihen, Stehbolzen",
         "akkubank": "Schrank mit Porzellanisolatoren, Kupferschienen, drei Fächer mit Messingrahmen, zwei große Voltmeter",
         "verteiler": "Schalttafel aus Bakelit mit sechs offenen Messerschaltern, Porzellansicherungen, Amperemeter",
         "triebwerk": "schlanke lange Glocke aus genieteten Kupferringen, sichtbare Spiralleitung um die Brennkammer, Zündspulen, Messingverteiler",
         "steuercomputer": "Röhrenrechner: Bildschirm in rundlichem Rahmen, Reihe glimmender Röhren, Drehschalter, Lochstreifenleser, Tastatur mit runden Tasten",
         "funkgeraet": "Funkerstation: große Abstimmscheibe, Variometerspule, Röhrenfenster, Morsetaste, Trichterlautsprecher",
         "druckregler": "Messingregler mit Gewichtshebel, Glasrohr-Anzeige und Zierflansch",
         "schwerkraftplatte": "genietete Platte mit offener, dick gewickelter Kupferspule unter vier Glasfenstern, Messingrand"}),
    "baureihe9": ("g9", "Baureihe 9", """Neueste Generation, teuer, von VEKTRA (Rechner, Strom), ASTERION (Energie) und KALVARI (Luft). Wenige große, sehr saubere Flächen, präzise schmale Fugen (als dunkle vertiefte Bänder), Facetten statt Rundungen, versenkte Griffmulden, dünne Lichtlinien statt Lampen, magnetische Schnellverschlüsse, keine sichtbaren Schrauben außer an Anschlüssen. Kompakt: Der Körper darf spürbar kleiner sein als das Außenmaß, solange Anschlüsse und Halter über schlanke Stege verbunden sind. Farben: kühles Weiß (dfe4e6), Graphit (1d2226), Bernsteinlicht (f0b95a, Leuchten 0.8), bei KALVARI ein Karminstreifen (8f2b2b). Label VEKTRA, ASTERION oder KALVARI klein, dazu 9 oder BR 9.""",
        {"reaktor": "schlanke facettierte Säule, senkrechte Lichtspalte zum Kern, schwebend wirkende Ringe an dünnen Stegen",
         "akkubank": "flacher weißer Block mit drei Graphitfächern, Lichtlinie je Fach als Ladestand",
         "triebwerk": "facettierte zwölfeckige Glocke, Graphitkern, Ringspalt mit Bernsteinlicht, verkleidete Brennkammer, schlanke Schubstreben",
         "steuercomputer": "schmales Pult aus zwei gekippten Platten, randloser Bildschirm, glatte Bedienfläche mit Lichtpunkten",
         "pumpe": "geschlossener Block mit Lichtring um den Läufer, ein Griffmulden-Paar, keine beweglichen Teile sichtbar",
         "luftaufbereiter": "KALVARI: glatte Säule mit feinen senkrechten Lamellen, Karminstreifen, Filterkassette bündig in der Front",
         "schwerkraftplatte": "dünne Graphitplatte mit weißem Rand, sechseckige Felder mit Lichtfugen",
         "verteiler": "flaches weißes Paneel, acht Lichtpunkte in einer Linie, versenkte Graphitklappe"}),
}


def main():
    for linie, (kurz, titel, stil, teile) in LINIEN.items():
        t = f"""Lies zuerst MODELL_VORGABEN.md, kit/mesh_kit.gd, models/beispiel.gd und models/norm.gd vollständig und halte dich daran. Sieh dir als Maßstab für Detailgrad models/ruine_technik.gd an. Du modellierst Geräte für ein Bergungsspiel, die Teile müssen aus nächster Nähe gut aussehen und sich in der Silhouette deutlich vom Standardmodell unterscheiden. Dein Arbeitsbereich ist absichtlich nur lesbar: Schreibe keine Dateien und führe tools/check.ps1 nicht aus. Deine Antwort IST die Datei.
Datei models/var_{linie}.gd. Es ist die Produktlinie „{titel}“. Jedes Gerät ist eine andere Ausführung einer vorhandenen Modulart und muss gegen sie austauschbar sein.
STIL: {stil}
GERÄTE, ids() in dieser Reihenfolge:
"""
        for n, idee in teile.items():
            a = ART[n]
            _, d = MASS[a["modell"]]
            an = "; ".join(f"{x} ({q['art']}) bei {z(q['p'])}, zeigt nach {z(q['n'])}" for x, q in a["anschluesse"].items())
            ha = ", ".join(z(h) for h in a["halter"]) or "keine, das Gerät ist fest verschraubt"
            t += f"- {kurz}_{n}: {a['titel']}, höchstens {d[0]:.2f} x {d[1]:.2f} x {d[2]:.2f} m, Mitte des Außenmaßes im Ursprung. {idee}. Anschlüsse: {an}. Haltepunkte: {ha}.{' ' + BESONDERS[n] if n in BESONDERS else ''}\n"
        t += f"""NORM, wichtiger als alles andere:
1. Rufe in jedem Gerät N.anschluesse(k, "ART"{', 0.12, "alt"' if linie == 'baureihe1' else ''}) und, wenn es Haltepunkte hat, N.halter(k, "ART", farbe) auf (const N := preload("res://models/norm.gd"), ART ist der Name ohne „{kurz}_“). Baue keine eigenen Anschlüsse und verdecke sie nicht: Vor jeder Dichtfläche bleiben 0.4 m in Anschlussrichtung und 0.16 m seitlich frei.
2. Der Gerätekörper muss jeden Anschlusshals und jede Lasche wirklich berühren oder umschließen. Der Hals beginnt 0.02 und endet 0.14 hinter der Dichtfläche. Reicht der Körper nicht hin, führe ein Rohr, einen Steg oder eine Konsole dorthin.
3. KEIN k.recenter(): Der Ursprung ist durch Anschlüsse und Haltepunkte festgelegt. Kein Teil ragt über das Außenmaß hinaus.
4. Der Spieler kann alles in jedem Winkel zerschneiden: nur geschlossene, dicke Körper (Bleche mindestens 0.02), keine einseitigen Flächen, keine frei schwebenden Einzelteile, jedes Teil steckt mindestens 0.004 in seinem Nachbarn. Keine deckungsgleichen Flächen.
5. Vorderseite nach -Z, Rückseite und Montagefläche bei +Z, oben +Y. label() blickt nach +Z, für die Vorderseite vorher um 180 Grad um Y drehen (siehe _schrift in models/ruine_technik.gd). Orange (ea7a26) bleibt Halterungen vorbehalten.
Je Gerät 1500 bis 9000 Dreiecke. Keine echten Firmennamen, Logos, Hoheitszeichen oder Flaggen.
Lies den Code vor der Abgabe noch einmal gegen kit/mesh_kit.gd gegen: nur vorhandene Funktionen mit richtiger Reihenfolge der Argumente, jedes push/push_dir/push_x hat ein pop, statische Typen stimmen, Arrays in for-Schleifen sind typisiert. Antworte mit genau einem ```gdscript-Block, der die vollständige Datei enthält, ohne Auslassungen und ohne Text davor oder danach."""
        open(f"auftraege/var_{linie}.txt", "w", encoding="utf8", newline="\n").write(t)
        print(linie, len(teile), "Geraete,", len(t), "Zeichen")


if __name__ == "__main__":
    main()
