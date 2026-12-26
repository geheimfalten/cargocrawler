# Die fuenf Blaetter zu tools/schnitte.py. Wird von dort geladen. Orte immer (x, y, s) in Schiffsmass.

def nummern(st, ab=(0, 0)):
    gesehen = set()
    for n, (a, b) in S.RAUM.items():
        k = NUMMER.get(n)
        if not k or k in gesehen:
            continue
        if st.q.sicht == "oben" and (a[1] > 3 or b[2] > st.q.u[1]):
            continue
        gesehen.add(k)
        ver = S.RAUM["maschine"] if k == "1" else (a, b)
        s = ver[0][2] + 0.75 if S.RAUM[n][0][1] < 3 else ver[1][2] - 0.75
        st.nummer((0 if st.q.sicht == "laengs" else ver[0][0] + 0.7, ver[1][1] - 0.55, s), k)


def speichern(img, n):
    img.save(ZIEL + n, quality=90, dpi=(300, 300))
    return n


KABELWEG = [(4.85, 2.75, 19.0), (4.85, 2.75, 93.0)]


def blatt_laengs(Z):
    img, d = kopf("Längsschnitt", "Schnitt durch die Mitte, Blick nach Backbord. Oben das Heck, unten Bug und Turm. Die Räume 7 und 8 laufen über dem Bug zurück.")
    q = SCHNITTE["l_heck"]
    ox, oy = 100, 560
    bild(Z, img, q, ox, oy)
    a = Stift(img, q, ox, oy)
    a.weg([(0, 0.2, 4.3), (0, 0.1, 10.6), (0, -0.3, 18), (0, -0.7, 23), (0, -0.8, 34), (0, -0.7, 42), (0, -0.6, 50), (0, -0.4, 53.9)], GEHEN)
    nummern(a)
    a.schild((0, 1.2, 5.1), 40, -390, "Vorraum", "hier beginnt der Weg, Einstieg an Steuerbord", breit=440)
    a.schild((0, 2.9, 16.0), 60, -300, "Zwischenraum", "2 m hoch, von außen und durch Schnitte erreichbar", breit=560)
    a.schild((0, -0.6, 7.2), 120, 180, "Einlauftrichter", "der Sog beginnt schon im Vorraum")
    a.schild((0, -3.4, 28.5), 80, 290, "Kriechweg", "liegt an Steuerbord und führt zum Ventil von Raum 2", breit=800)
    a.schild((0, 0.9, 52.6), -200, -480, "Halsgang", "verbindet Heck und Bug, hier ist das Schiff am dünnsten", breit=620)
    a.schild((0, 4.2, 43.0), -300, -230, "Decke des Frachtraums", "fünf Meter hoch, darüber kein Durchkommen", breit=640)
    a.mass((0, -5.3, 0), (0, -5.3, 53.4), "Heck 53,4 m", (0, 40))
    q = SCHNITTE["l_bug"]
    ox, oy = 100 + (4767 - q.b), 1840
    bild(Z, img, q, ox, oy)
    a = Stift(img, q, ox, oy)
    a.weg([(0, -0.4, 53.4), (0, -0.5, 60), (0, -1.0, 63.5), (0, -0.8, 69.5), (0, -0.4, 77), (0, -0.4, 84), (0, -0.4, 91.8), (0, -0.2, 95.0), (0, 3.0, 95.2), (0, 6.6, 95.0), (0, 7.1, 87), (0, 7.1, 82.9), (0, 7.7, 80), (0, 8.4, 72.0)], GEHEN)
    a.weg([(-4, 0.6, 64.1), (-5, 3.4, 64.8), (-4, 4.9, 66.3), (-1, 5.2, 69.3), (0, 6.2, 71.5)], AUSSEN, strich=22)
    nummern(a)
    a.nummer((0, 9.3, 76.5), "8")
    a.schild((0, 4.0, 65.2), -160, -420, "Außenweg", "vom Bruchloch über den Rücken zum Ausleger, mit Sicherungsseil", AUSSEN, 640)
    a.schild((0, 3.9, 95.2), 270, -120, "Steigschacht", "1,2 m weit, einziger Weg nach oben", breit=330)
    a.schild((0, 4.6, 86.0), 60, 190, "Stützen", "vier Stück, der Turm lässt sich abtrennen", breit=700)
    a.schild((0, 9.9, 85.2), -160, -190, "Brücke", "die Luke am Ende führt auf den Ausleger")
    a.schild((0, 6.15, 79.0), -170, 200, "Ausleger", "zwei Meter Luft bis zum Rücken", breit=640)
    a.schild((0, -3.2, 87.0), -160, 260, "Zwischenraum am Automatikraum", "hier läuft das Stromkabel der Tür", breit=700)
    a.mass((0, -4.6, 53.4), (0, -4.6, 100.0), "Bug 46,6 m", (0, 40))
    d = ImageDraw.Draw(img)
    legende(d, 124, 3400, [(GEHEN, "Hauptweg, die Hindernisse löst jeder Raum für sich"), (AUSSEN, "Weg im Freien")])
    y = absatz(d, 124, 2020, "So liest man den Schnitt", schrift(46, "SemiBold"), 640)
    y = absatz(d, 124, y + 10, "Schwarz ist geschnitten. Hellgrau ist Zwischenraum, begehbar und mit Technik. Rote Nummern sind die acht Räume.", schrift(37), 640, LEISE)
    massstab(d, 4000, 3393, q.ppm)
    return speichern(img, "1_laengsschnitt.jpg")


def blatt_grundriss(Z):
    img, d = kopf("Grundrisse", "Oben und Mitte: das Hauptdeck, Heck und Bug. Unten: der Turm mit dem Ausleger. Steuerbord ist unten.")
    q = SCHNITTE["o_heck"]
    ox, oy = 420, 370
    bild(Z, img, q, ox, oy)
    a = Stift(img, q, ox, oy, 0.92)
    kx, ky = H.KRIECH
    a.rohr([(4.85, 0, 19.0), (4.85, 0, 53.9)], STROM)
    a.rohr([(2.6, 0, 19.0), (4.85, 0, 19.0)], STROM)
    a.weg([(0, 0, 4.4), (0, 0, 14), (0.4, 0, 22), (0.6, 0, 33), (0.2, 0, 43), (0, 0, 53.9)], GEHEN)
    a.weg([(3.0, 0, 24.6), (kx - 0.6, 0, 25.6), (kx - 0.6, 0, 31.3)], KRIECHEN)
    a.weg([(6.9, 0, 5.2), (3.6, 0, 5.2), (3.4, 0, 8.5), (1.2, 0, 13.4)], KRIECHEN)
    nummern(a)
    a.schild((5.5, 0, 5.2), 90, 190, "Einstieg im Heck", "nach draußen und in den Zwischenraum, am Lüfter vorbei", breit=1000)
    a.schild((4.85, 0, 38.0), 60, 235, "Stammkabel", "gelb, von Raum 1 bis Raum 7. Alle zehn Meter sitzt eine Dose.", STROM, 1000)
    a.schild((kx - 0.6, 0, 28), 60, 260, "Kriechweg zum Ventil", "0,7 m breit, passt für alle drei", KRIECHEN, 700)
    q = SCHNITTE["o_bug"]
    ox, oy = 420, 1560
    bild(Z, img, q, ox, oy)
    a = Stift(img, q, ox, oy, 0.92)
    a.rohr([(4.85, 0, 52.7), (4.85, 0, 95.2), (0.9, 0, 95.2)], STROM)
    a.weg([(0, 0, 53.0), (1.0, 0, 58), (2.9, 0, 62.5), (0.8, 0, 68.5), (0.4, 0, 76), (0, 0, 84), (0, 0, 94.6)], GEHEN)
    a.weg([(3.1, 0, 58.9), (kx - 0.6, 0, 59.8), (kx - 0.6, 0, 64.6), (3.0, 0, 66.0)], KRIECHEN)
    a.weg([(2.8, 0, 86.5), (kx - 0.6, 0, 87.6), (kx - 0.6, 0, 91.4)], KRIECHEN)
    a.weg([(-3.6, 0, 63.0), (-6.4, 0, 64.1), (-6.0, 0, 66.2), (-1.0, 0, 70.6)], AUSSEN, strich=22)
    nummern(a)
    a.schild((-4.8, 0, 65.6), 330, -130, "Bruchloch", "4,4 × 2,4 m, zugleich der Weg ins Freie", AUSSEN, 800)
    a.schild((kx - 0.6, 0, 62.2), -300, 290, "Am Fels vorbei", "Weg B von Raum 4", KRIECHEN)
    a.schild((kx - 0.6, 0, 90.2), 60, 300, "Zum Türkabel", "Weg D von Raum 6", KRIECHEN)
    a.schild((0, 0, 95.2), 330, 100, "Steigschacht", "", breit=300)
    q = SCHNITTE["o_turm"]
    ox, oy = 1218, 2640
    bild(Z, img, q, ox, oy)
    a = Stift(img, q, ox, oy, 0.92)
    a.weg([(0, 0, 95.2), (0, 0, 88), (0, 0, 83), (0.2, 0, 71.5)], GEHEN)
    a.nummer((-2.6, 0, 95.4), "7"); a.nummer((-2.2, 0, 76.0), "8")
    a.schild((0.0, 0, 82.7), -120, 270, "Luke", "1,4 × 1,8 m, dahinter gibt es keinen Boden mehr", breit=560)
    a.schild((1.6, 0, 87.0), 300, 330, "Zwischenwand", "darin das Lichtkabel der Brücke", breit=560)
    a.schild((0, 0, 69.0), -330, -60, "Bordcomputer", "am Ende des Auslegers")
    d = ImageDraw.Draw(img)
    for y, t in ((830, "Heck"), (1910, "Bug"), (2900, "Turm")):
        d.text((124, y), t, INK, schrift(66, "SemiBold"))
    legende(d, 124, 3440, [(GEHEN, "Hauptweg"), (KRIECHEN, "Zwischenraum"), (AUSSEN, "im Freien"), (STROM, "Stammkabel")])
    massstab(d, 4200, 3433, q.ppm)
    return speichern(img, "2_grundrisse.jpg")


def blatt_quer(Z):
    img, d = kopf("Querschnitte", "Sechs Schnitte von hinten nach vorn, Blick zum Bug. Rechts ist Steuerbord.")
    felder = [("q_luefter", "Am Lüfter", "Der Schacht ist 1,6 m weit. Rundherum ist Platz, wer hineinkommt, umgeht den Sturm."),
              ("q_pumpen", "Im Pumpenraum", "Das Ventil sitzt im Zwischenraum, geschützt vor den Tropfen."),
              ("q_fracht", "Im Frachtraum", "Der breiteste Raum. Der Kriechweg schrumpft hier auf 1,3 m, das reicht noch."),
              ("q_stein", "Am Stein", "Backbord ist die Wand offen. Steuerbord führt der Zwischenraum vorbei."),
              ("q_ausleger", "Unter dem Ausleger", "Der Rücken des Bugs ist der Weg für alle, die Halt an der Hülle finden."),
              ("q_steig", "Im Steigschacht", "Er verbindet Leitstand und Schleusenraum. Stamm und Schacht liegen nebeneinander.")]
    for i, (n, t, u) in enumerate(felder):
        q = SCHNITTE[n]
        z = i // 3
        ox, oy = 120 + (i % 3) * 1610 + (1500 - q.b) // 2, (530, 1790)[z]
        d = ImageDraw.Draw(img)
        ty = (370, 1745)[z]
        d.text((ox, ty), t, INK, schrift(56, "SemiBold"))
        d.text((ox + d.textlength(t, font=schrift(56, "SemiBold")) + 24, ty + 24), f"bei {q.ebene:.0f} m", LEISE, schrift(36))
        bild(Z, img, q, ox, oy + (40 if z else 0))
        a = Stift(img, q, ox, oy + (40 if z else 0), 0.95)
        hy = H.HALB_H if i < 3 else H.HALB_H_BUG
        sx, sy = H.STAMM
        x, y = a.p((sx, sy, 0))
        a.d.ellipse((x - 16, y - 16, x + 16, y + 16), STROM, INK, 4)
        x, y = a.p((H.KRIECH[0] - 0.05, H.KRIECH[1], 0))
        if i in (1, 3):
            a.d.ellipse((x - 26, y - 26, x + 26, y + 26), KRIECHEN, (255, 255, 255), 5)
        if i == 0:
            a.schild((sx, sy, 0), 120, -250, "Stammkabel", breit=300)
        if i == 1:
            a.schild((H.KRIECH[0], H.KRIECH[1], 0), 60, 420, "Kriechweg", f=KRIECHEN)
        if i == 2:
            a.mass((4.2, 0.6, 0), (5.86, 0.6, 0), "1,7 m")
        if i == 3:
            a.weg([(-3.2, 0.6, 0), (-6.5, 0.9, 0), (-6.3, 3.6, 0), (-3.0, 5.0, 0)], AUSSEN, strich=22)
        if i == 4:
            a.weg([(-6.3, 3.4, 0), (-4.2, 4.9, 0), (-0.9, 5.6, 0)], AUSSEN, strich=22)
            a.mass((1.6, 4.3, 0), (1.6, 6.1, 0), "1,8 m")
        if i == 5:
            a.weg([(0, 0.2, 0), (0, 3.0, 0), (0, 6.9, 0)], GEHEN)
        absatz(a.d, ox, oy + q.h + (12 if z == 0 else 44), u, schrift(36), q.b, LEISE, 1.2)
    return speichern(img, "3_querschnitte.jpg")


def blatt_anschluesse(Z):
    img, d = kopf("Anschlüsse", "Sechs Stellen, an denen Räume, Hülle und Wege aufeinandertreffen. Hier muss beim Bauen alles passen.")

    def feld(n, x, y, buch, titel, text, breit):
        q = SCHNITTE[n]
        dd = ImageDraw.Draw(img)
        dd.text((x, y), buch, ROT, schrift(62, "Bold"))
        dd.text((x + 62, y), titel, INK, schrift(58, "SemiBold"))
        ye = absatz(dd, x, y + 80, text, schrift(37), breit, LEISE, 1.22)
        bild(Z, img, q, x, int(ye) + 16)
        return Stift(img, q, x, int(ye) + 16, 0.95)
    a = feld("d_mund", 124, 380, "a", "Vorraum und Einlauf", "Der Trichter sitzt an der Tür. Wer hineinfliegt, muss sofort Halt finden. Durch den Einstieg geht es am Schacht vorbei.", 1530)
    a.weg([(0, 0.1, 3.6), (0, 0.1, 9.6)], GEHEN)
    a.mass((0, -0.8, 8.3), (0, 0.8, 8.3), "1,6 m", (0, 0))
    for s in (9.0, 10.3):
        a.weg([(0, 0.45, s + 1.0), (0, 0.45, s)], (47, 127, 181), 8)
    a = feld("d_hals", 1800, 380, "b", "Halsgang", "Vier Meter Gang zwischen Heck und Bug, mit Handläufen. Das Stammkabel läuft an Steuerbord im Zwischenraum vorbei.", 1500)
    a.weg([(0, -0.35, 50.0), (0, -0.35, 58.8)], GEHEN)
    a.mass((0, -1.6, 54.4), (0, 0.9, 54.4), "2,5 m")
    a.schild((0, 1.9, 53.4), 120, -70, "Naht der Rumpfteile")
    a = feld("d_wand", 3470, 380, "c", "Zwischenwand zur Brücke", "Wer neben der Schleuse schneidet, trifft das Lichtkabel, es liegt 70 cm über dem Boden.", 1370)
    a.rohr([(0, 6.6, 86.98), (0, 9.4, 86.98)], STROM)
    a.weg([(0, 7.1, 90.4), (0, 7.1, 82.0)], GEHEN)
    a = feld("d_kriech", 124, 1480, "d", "Am Stein vorbei", "Der Kriechweg von oben. Zwei Schnitte, einer vor und einer hinter dem Fels, dazwischen liegen 6,6 m.", 1530)
    a.weg([(2.4, 0, 58.6), (4.2, 0, 59.6), (4.2, 0, 65.4), (2.4, 0, 66.6)], KRIECHEN)
    a.mass((5.2, 0, 59.3), (5.2, 0, 65.9), "6,6 m")
    a = feld("d_steig", 1800, 1480, "e", "Steigschacht", "Vom Leitstand durch Rücken und Turmboden in den Schleusenraum.", 780)
    a.weg([(0, -0.6, 93.0), (0, 0.4, 95.0), (0, 4.0, 95.2), (0, 7.2, 94.8)], GEHEN)
    a.mass((0, 1.6, 96.3), (0, 5.9, 96.3), "4,3 m")
    a = feld("d_aussen", 3000, 1480, "f", "Vom Bruchloch auf den Rücken", "Der Außenweg im Querschnitt. Das Seil beginnt am Rand des Lochs und endet unter dem Ausleger. Bis dorthin sind es rund 12 m.", 1350)
    a.weg([(-2.9, 0.6, 0), (-6.6, 0.8, 0), (-6.5, 3.4, 0), (-4.0, 4.9, 0), (0.6, 5.0, 0)], AUSSEN, strich=22)
    a.schild((-5.9, 0.7, 0), -60, 330, "Bruchloch", f=AUSSEN)
    a.schild((-3.8, 4.35, 0), 160, -330, "Sicherungsseil")
    d = ImageDraw.Draw(img)
    x, y = 124, 2420
    d.text((x, y), "Feste Maße", INK, schrift(58, "SemiBold"))
    y += 92
    for l, r in (("Kleinste Öffnung Marder", "60 cm"), ("Kleinste Öffnung Mokka", "44 cm"), ("Kleinste Öffnung Pip", "40 cm"), ("Wand aus zwei Schalen", "20 cm"), ("Hülle", "14 cm"),
                 ("Spanten nach innen", "40 cm"), ("Abstand der Spanten", "höchstens 3,4 m"), ("Länge eines Kabels", "höchstens 11 m"), ("Durchgang im Spant", "0,7 × 1,0 m")):
        d.text((x, y), l, INK, schrift(42)); d.text((x + 1000, y), r, INK, schrift(42, "SemiBold"), anchor="ra")
        d.line((x, y + 62, x + 1000, y + 62), (200, 208, 208), 3)
        y += 82
    return speichern(img, "4_anschluesse.jpg")


def blatt_leitungen(Z):
    img, d = kopf("Leitungen", "Was durch die Zwischenräume läuft und welcher Raum woran hängt. Schematisch über dem Längsschnitt, Lage in Schiffslänge maßstäblich.")
    q = Schnitt("x", "laengs", (-1.0, 101.0), (-5.8, 11.6), 46.4, 0.0)
    ox, oy = 110, 430
    innenflaeche(ImageDraw.Draw(img), q, ox, oy)
    dd = ImageDraw.Draw(img)
    for n, (a, b) in S.RAUM.items():
        (x0, y0), (x1, y1) = q((0, b[1], a[2])), q((0, a[1], b[2]))
        dd.rectangle((x0 + ox, y0 + oy, x1 + ox, y1 + oy), tuple(int(FARBE[RAUMFARBE[n]][i:i + 2], 16) for i in (1, 3, 5)), INK, 6)
    a = Stift(img, q, ox, oy, 0.9)
    (x0, y0), (x1, y1) = a.p((0, 8.1, 69.2)), a.p((0, 6.2, 81.9))
    dd.rectangle((x0, y0, x1, y1), None, INK, 6)
    dosen = [19.0, 28.5, 38.0, 47.5, 57.0, 66.5, 76.0, 85.5, 95.0]
    sy = 3.75
    a.rohr([(0, 0.4, 19.0), (0, sy, 19.0), (0, sy, 95.9), (0, 7.5, 95.9), (0, 7.5, 88.5)], STROM, 11)
    a.rohr([(0, sy, 12.0), (0, sy, 19.0)], STROM, 7)
    for s in (12.0, 24.5, 45.0, 72.5, 87.0):       # Abzweige in die Raeume
        a.rohr([(0, sy, s), (0, 0.6 if s != 45.0 else 1.6, s)], STROM, 7)
    a.rohr([(0, 7.5, 88.5), (0, 8.7, 88.5), (0, 8.7, 84.6)], STROM, 7)
    for s in dosen:
        x, y = a.p((0, sy, s))
        dd.rectangle((x - 17, y - 17, x + 17, y + 17), (255, 255, 255), INK, 5)
    a.rohr([(0, -0.9, 20.2), (0, -3.0, 20.2), (0, -3.0, 31.3), (0, -0.7, 31.3), (0, -0.7, 27.0)], SPRIT)
    a.rohr([(0, 6.35, 81.6), (0, 6.35, 69.4)], SPRIT)
    a.rohr([(0, 6.3, 91.6), (0, 6.3, 93.8)], WASSER)
    a.rohr([(0, 1.0, 86.0), (0, 1.35, 86.0), (0, 1.35, 91.5), (0, 0.7, 91.5)], DATEN, 7)
    for t, s, y in (("1", 16.4, 0.7), ("2", 24.0 + 9, 0.9), ("3", 37, 2.3), ("4", 58.4, 0.7), ("5", 71.6, 0.7), ("6", 89.2, 0.2), ("7", 95.2, 8.5), ("8", 75.5, 7.2)):
        a.nummer((0, y, s), t, r=36)
    a.schild((0, 0.4, 12.0), 60, 330, "Lüfter und Licht", "ein gemeinsamer Abzweig: wer ihn kappt, steht im Dunkeln", breit=560)
    a.schild((0, -3.0, 30.0), 60, 200, "Ventil", "schließt den Treibstoff von Raum 2", SPRIT, 700)
    a.schild((0, 1.6, 45.0), 40, 420, "Kran", "steht, wenn die Kabel in Raum 2 verbrannt sind", breit=640)
    a.schild((0, 0.6, 72.5), 40, 330, "Bruch vor den Lampen", "geflickt weckt er auch die Automatik in Raum 6", breit=620)
    a.schild((0, 1.35, 88.0), 50, 420, "Fühler und Rechner", "eigenes Datenkabel", DATEN, 500)
    a.schild((0, 7.5, 95.9), -60, -330, "Bruch vor der Schleuse", "bis er geflickt ist, lebt Raum 7 von der Akkubank", (150, 108, 0), 800)
    a.schild((0, 6.35, 71.0), -420, -200, "Leitung am Ausleger", "steht unter Druck", SPRIT, 420)
    d = ImageDraw.Draw(img)
    legende(d, 124, 1440, [(STROM, "Strom"), (SPRIT, "Treibstoff"), (WASSER, "Wasser"), (DATEN, "Daten")])
    # Tabelle
    x, y = 124, 1540
    d.text((x, y), "Wer hängt woran", INK, schrift(64, "SemiBold"))
    y += 110
    sp = [0, 760, 1240, 1560, 2330]
    for t, k in zip(("Raum und Gerät", "Strom", "Rang", "Hängt an", "Fällt aus, wenn"), sp):
        d.text((x + k, y), t, LEISE, schrift(38, "SemiBold"))
    y += 62
    for z in (("1  Lüfter", "18 kW", "60", "Abzweig im Zwischenraum", "Abzweig gekappt oder Rotor blockiert"),
              ("1  Licht im Maschinenraum", "2 kW", "5", "derselbe Abzweig", "Abzweig gekappt"),
              ("2  Pumpe", "4 bis 16 kW", "70", "Verteiler im Pumpenraum", "Feuer, Ventil zu nimmt ihr den Treibstoff"),
              ("3  Kran", "8 kW", "90", "Stamm oder Batteriekern", "Kabel in Raum 2 verbrannt"),
              ("3  Schwerkraftplatten", "je 12 kW", "85", "Verteiler im Frachtraum", "am Gerät aus oder Kabel gekappt"),
              ("5  Licht im Kühlraum", "2 kW", "5", "Stamm, Leitung gerissen", "ist zu Beginn aus"),
              ("6  Tür, Rechner, Fühler", "Tür 3 kW", "22", "Stamm hinter Raum 5", "Türkabel im Zwischenraum gekappt"),
              ("7  Zwei Wasseraufbereiter", "12 und 10 kW", "12", "Akkubank, 25 kW", "zuletzt, sie gehen vor der Tür"),
              ("7  Schleuse", "3 kW", "22", "Akkubank oder Stamm", "sobald mehr als 25 kW gebraucht werden")):
        d.line((x, y - 8, x + 3080, y - 8), (200, 208, 208), 3)
        for t, k in zip(z, sp):
            d.text((x + k, y + 10), t, INK, schrift(40, "SemiBold" if k == 0 else "Regular"))
        y += 84
    y = absatz(d, x, y + 34, "Rang: Reicht der Strom nicht, schaltet das Netz den höchsten Rang zuerst ab. Der Kran geht also vor allem anderen aus, das Licht bleibt am längsten.", schrift(38), 3000, LEISE)
    # Strecken
    y += 60
    d.text((x, y), "Strecken zum Verlegen", INK, schrift(64, "SemiBold"))
    y += 104
    strecken = (("Stamm", "Raum 1 bis Steigschacht, neun Dosen alle 9,5 m", "76 m"), ("Lüfter", "Verteiler Raum 1 über die Schachtdecke", "8 m"),
                ("Raum 2", "Dose 2 zum Verteiler an der Rückwand", "9 m"), ("Raum 3", "Dose 4 zum Verteiler, von dort zu Kran und Platten", "10 m"),
                ("Raum 5", "Dose 7 zum Verteiler, Bruch vor der ersten Lampe", "9 m"), ("Raum 6", "Dose 8 durch den Zwischenraum zur Tür", "6 m"),
                ("Raum 7", "Dose 9 durch den Steigschacht, Bruch am Boden", "11 m"), ("Treibstoff", "Pumpe, Leck, Ventil im Zwischenraum", "14 m"), ("Ausleger", "Treibstoff am Untergurt, vier Schellen", "12 m"))
    for i, (a_, b_, c_) in enumerate(strecken):
        X, Y = x + (i % 2) * 2360, y + (i // 2) * 84
        d.line((X, Y - 8, X + 2230, Y - 8), (200, 208, 208), 3)
        d.text((X, Y + 10), a_, INK, schrift(40, "SemiBold")); d.text((X + 330, Y + 10), b_, INK, schrift(40)); d.text((X + 2230, Y + 10), c_, INK, schrift(40, "SemiBold"), anchor="ra")
    absatz(d, x, y + 5 * 84 + 24, "Alle Leitungen laufen innerhalb der Spanten und gehen senkrecht durch Wände. Kein Stück ist länger als elf Meter. Längen gerundet.", schrift(38), 4600, LEISE)
    x, y = 3420, 1540
    d.text((x, y), "Reihenfolge am Stamm", INK, schrift(64, "SemiBold"))
    y += 110
    for k, t in enumerate(("Raum 1 speist den Stamm. Bleibt sein Kabel heil, liegt Spannung bis zum Bug.",
                           "Raum 2 kann ihn unterbrechen: Feuer brennt Kabel in ein bis zwei Sekunden durch.",
                           "Raum 5 ist abgerissen. Wer flickt, bekommt Licht und weckt Raum 6.",
                           "Raum 7 ist ebenfalls abgerissen und hat bis dahin nur die Akkubank.",
                           "Jede Bruchstelle braucht eine Drahtspule. Vier liegen im Maschinenraum."), 1):
        d.ellipse((x, y, x + 60, y + 60), INK)
        d.text((x + 30, y + 31), str(k), (255, 255, 255), schrift(38, "Bold"), anchor="mm")
        y = absatz(d, x + 88, y + 4, t, schrift(41), 1320) + 34
    return speichern(img, "5_leitungen.jpg")
