"""Bauweisen fuer Haendlerschiffe, Grundlage ist tools/schiffbau.py. Konzept: KONZEPT_HANDEL.md
Alle drei bestehen aus Technik (Heck), Halle (Mitte) und Bruecke (Bug). Halle und Oeffnungen unterscheiden sich."""
from schiffbau import *
import schiffbau as _s

HALB = 6.2      # halbe Rumpfbreite


def huelle(name, titel, halle, halle_titel, lang, y=(-2.8, 3.2), tief=None, stil="laderaum"):
    """Raeume und Durchgaenge. Danach Einstiege setzen, dann rumpf_und_antrieb()."""
    _s.beginne(name, titel, start=(0, 0.2, 13.8 + lang * 0.5), mitte=12 + lang * 0.5)
    raum("maschine", "Maschinenraum", (-3.4, 3.4), (-2.8, 2.8), (3.6, 12.4), "reaktor")
    raum(halle, halle_titel, (-4.2, 4.2), y, (13.8, 13.8 + lang), stil)
    s = 13.8 + lang + 1.4
    raum("bruecke", "Brücke", (-2.6, 2.6), (-1.2, 1.8), (s, s + 4.4), "schiff")
    durchgang("maschine", halle)
    durchgang(halle, "bruecke", y=-0.9)
    return s


def rumpf_und_antrieb(lang, meide=()):
    rumpfteil("rumpf", breite=2 * HALB, hoehe=10.6, laenge=13.8 + lang + 1.4 + 4.4 + 2.8, meide=[(4.6, 7.4), *meide])
    for z in (1, -1):
        antriebsgondel(z, "rumpf", HALB, 1.35, 6.0, wand=3.6)


def technik(halle, s_br, lang):
    """Module von Maschinenraum und Bruecke, dazu die Verteiler der Halle."""
    im_raum("reaktor", "reaktor", "maschine", 0, 8.4)
    an_wand("schrank", "schaltschrank", "maschine", "backbord", 8.4)
    an_wand("v1", "verteiler", "maschine", "backbord", 10.4, y=0.9, titel="Verteiler K1", licht=["maschine"])
    an_wand("v1b", "verteiler", "maschine", "steuerbord", 8.2, y=0.9, titel="Verteiler K3")
    an_wand("d1", "dose", "maschine", "bug", 0, y=2.2, titel="Dose K3")
    an_wand("akku", "akkubank", "maschine", "bug", -2.0)
    im_raum("tank_1", "tank", "maschine", 2.25, 9.9)
    an_wand("ventil", "ventil", "maschine", "steuerbord", 6.6, y=-1.6)
    im_raum("pumpe", "pumpe", "maschine", 2.3, 4.4)
    im_raum("vz", "verzweiger_sprit", "maschine", 0.6, 4.2)
    im_raum("wassertank", "wassertank", "maschine", -2.3, 5.8)
    an_wand("wasser", "wasseraufbereiter", "maschine", "heck", -0.75, y=1.2)
    an_wand("vh", "verteiler", halle, "heck", -2.6, y=1.4, titel="Verteiler K4", licht=[halle])
    an_wand("v2", "verteiler", "bruecke", "backbord", s_br + 0.8, y=0.6, titel="Verteiler K2", licht=["bruecke"])
    an_wand("steuer", "steuercomputer", "bruecke", "backbord", s_br + 2.6)
    an_wand("kurs", "kursrechner", "bruecke", "steuerbord", s_br + 1.2)
    an_wand("p_bruecke", "brueckenpult", "bruecke", "bug", 0, steuert=["triebwerk_sb", "triebwerk_bb"])
    for n in ("reaktor", "tank_1", "pumpe", "vz", "wassertank"):
        gestell(n)


def leitungen(halle):
    """Rohre und Kabel der Technik. Die Halle haengt an vh, die Bruecke an v2. Die Verbindung dazwischen legt das Schiff selbst."""
    deckenlicht("v1", "maschine")
    deckenlicht("vh", halle)
    deckenlicht("v2", "bruecke")
    verlege("tank_1", "ventil.a", r=0.07)
    verlege("ventil.b", "pumpe.ein", r=0.07)
    verlege("pumpe.aus", "vz", r=0.07)
    verlege("v1b", "pumpe")
    gondelrohr(1, "vz")
    gondelrohr(-1, "vz")
    verlege("wassertank", "wasser.roh")
    verlege("wasser.rein", "reaktor")
    for a, b in (("reaktor", "schrank"), ("schrank", "v1"), ("schrank", "d1"), ("d1", "v1b"), ("v1", "d_bb"), ("v1b", "d_sb"), ("v1", "wasser"), ("v1", "akku"), ("v1", "vh"),
                 ("v2", "steuer"), ("v2", "kurs"), ("v2", "p_bruecke")):
        verlege(a, b)


# --- Moebel und Ware ---------------------------------------------------------------------------------------
MOEBEL = []     # (lo, hi) in Schiffsmass: Leitungen gehen aussen herum


class _Suche(_s.Suche):
    def __init__(self, r, draussen, enden):
        super().__init__(r, draussen, enden)
        for lo, hi in MOEBEL:
            self.sperren.append(([c - r - 0.03 for c in lo], [c + r + 0.03 for c in hi]))


_s.Suche = _Suche


def _kasten(id, ry):
    c, d = MASS[id]
    b = dreh(0, ry, 0)
    c, h = b @ np.array(c, float), np.abs(b) @ (np.array(d, float) / 2)
    return [c[0] - h[0], c[1] - h[1], -c[2] - h[2]], [c[0] + h[0], c[1] + h[1], -c[2] + h[2]]


def moebel(id, r, x, s, ry=0, y=None, an="boden", fest=True):
    """Einrichtungsstueck auf dem Boden, unter der Decke oder in Hoehe y (Mitte)."""
    lo, hi = _kasten(id, ry)
    a, b = RAUM[r]
    y = y if y is not None else (a[1] - lo[1] + 0.005 if an == "boden" else b[1] - hi[1] - 0.005)
    ding(id, r, round(x, 3), round(y, 3), round(s, 3), ry)
    if fest:
        MOEBEL.append(([x + lo[0], y + lo[1], s + lo[2]], [x + hi[0], y + hi[1], s + hi[2]]))
    return [x, y, s], ry


def wandmoebel(id, r, seite, laengs, y=None):
    """Mit dem Ruecken an die Wand, wie an_wand fuer Module."""
    ry, achse, z = SEITE[seite]
    lo, hi = _kasten(id, ry)
    a, b = RAUM[r]
    p = [laengs, 0, laengs]
    p[achse] = (b[achse] - hi[achse] - 0.005) if z > 0 else (a[achse] - lo[achse] + 0.005)
    return moebel(id, r, p[0], p[2], ry, y)


def aussen(id, x, y, s, ry):
    """Schilder und Markisen an der Bordwand."""
    ding(id, "#haut", x, y, s, ry)


def _von(ort, lx, ly, lz):
    """Punkt am Moebel (x rechts, y ab Mitte, -z vorn) in Schiffsmass."""
    (x, y, s), ry = ort
    p = dreh(0, ry, 0) @ np.array([lx, ly, lz], float)
    return [round(x + p[0], 3), round(y + p[1], 3), round(s - p[2], 3)]


def ware(id, ort, lx, unten, lz=0.0, tag=None, dreh_=0, art="klein", titel="", kipp=0):
    """Etwas zum Verkaufen, steht in Hoehe `unten` (ab Moebelmitte) auf dem Moebel. tag: Ort des Preisschilds dort."""
    c, d = MASS[id]
    h = d[1] if not kipp else d[2]
    P.setdefault("ware", []).append({"id": id, "t": titel, "r": "", "p": _von(ort, lx - (c[0] if not kipp else 0), unten + h / 2 + 0.004 - (c[1] if not kipp else 0), lz), "w": ort[1] + dreh_, "art": art,
                                     **({"kipp": kipp} if kipp else {}), **({"tag": _von(ort, *tag), "tw": ort[1]} if tag else {})})


def gebraucht(ab, zu):
    """Alle Ware seit Nummer ab ist gebraucht: geringerer Wert, geringerer Preis (laden.gd)."""
    for q in P["ware"][ab:]:
        q["zu"] = zu


def _reihe(ort, ids, breit, y, tag_y, tag_z, lz):
    if not ids:
        return
    b = [max(MASS[i][1][0], 0.17) for i in ids]
    luft = (breit - sum(b)) / len(ids)
    x = -breit / 2 + luft / 2
    for i, w in zip(ids, b):
        ware(i, ort, x + w / 2, y, lz, tag=(x + w / 2, tag_y, tag_z))
        x += w + luft


def regal(r, seite, laengs, *boeden, y=None):
    """hl_regal mit vier Boeden, von unten nach oben, je eine Liste von Waren."""
    o = wandmoebel("hl_regal", r, seite, laengs, y)
    for i, ids in enumerate(boeden):
        f = 0.03 + i * 0.53 - 1.1
        _reihe(o, ids, 2.1, f, f - 0.016, -0.312, -0.03)
    return o


def vitrine(r, seite, laengs, *boeden):
    o = wandmoebel("hl_vitrine", r, seite, laengs)
    for i, ids in enumerate(boeden):
        f = 0.084 + i * 0.497 - 0.55
        _reihe(o, ids, 1.16, f, f - 0.024, -0.314, -0.02)
    return o


def sockel(id, r, x, s, ry=0, kipp=0, titel=""):
    """Maschine auf dem Vorfuehrsockel."""
    o = moebel("hl_sockel", r, x, s, ry)
    ware(id, o, 0, 0.21 - 0.275, 0.0, tag=(0, 0.06, -0.80), art="gross", kipp=kipp, titel=titel)
    lo, hi = _kasten(id, ry)
    MOEBEL.append(([x + lo[0], o[0][1], s + lo[2]], [x + hi[0], o[0][1] + 0.3 + hi[1] - lo[1], s + hi[2]]))
    return o


def laden(kasse, waage, r, firma, spruch, laufschrift):
    """Welche Module Kasse und Waage sind, und wem der Laden gehoert."""
    P["laden"] = {"kasse": kasse, "waage": waage, "raum": r, "firma": firma, "spruch": spruch}
    P["laufschrift"] = laufschrift


def regel(wenn, ist, geraet, key, wert, zurueck=True):
    """Regel, die der Automatikrechner ab Werk kennt. wenn: Modulname eines Fuehlers oder reserve, reaktor, sprit, akku."""
    P.setdefault("regeln", []).append({"wenn": wenn, "ist": ist, "geraet": geraet, "key": key, "wert": wert, "zurueck": zurueck})


def fuehler_technik():
    """Waerme, Leck und Warnleuchte im Maschinenraum, an Verteiler K3."""
    an_wand("f_waerme", "fuehler_waerme", "maschine", "heck", 2.6, y=1.5, titel="Wärmefühler Maschine")
    an_wand("f_leck", "fuehler_leck", "maschine", "steuerbord", 5.4, y=1.9, titel="Leckfühler Maschine")
    an_wand("warnung", "warnleuchte", "maschine", "bug", 1.9, y=1.7, titel="Warnleuchte Maschine")


def kabel_technik():
    for n in ("f_waerme", "f_leck", "warnung"):
        verlege("v1b", n)
