"""Einrichtung der Schiffe von jenseits: python tools/jenseits_pruefen.py [plan|SCHIFF ...]
plan SCHIFF   nennt Raeume, Durchgaenge und vorhandene Einrichtung als Quader (fuer den Auftrag an Codex)
SCHIFF        prueft data/schiffe/SCHIFF_jenseits.json: im Raum, Wege frei, nichts ineinander
Masse der Modelle: tools/jenseitsmasse.gd schreibt .tmp/jenseits/masse.json"""
import json, math, sys

sys.stdout.reconfigure(encoding="utf8")
L = lambda p: json.load(open(p, encoding="utf8"))
MASSE = L("data/masse.json")
FLACH = ("jb_haarriss", "jb_belag", "jb_pegelrand", "jb_sternriss", "jb_staubbett", "jb_kabelabriss")   # duerfen hinter Geraeten liegen


def quader(m, w, at, xy=None):
    """Welt: x, y, s. Modell: x, y, z (z zeigt zum Heck). w dreht um y."""
    (cx, cy, cz), (sx, sy, sz) = m
    c, s = math.cos(math.radians(w)), math.sin(math.radians(w))
    x, z = cx * c + cz * s, -cx * s + cz * c
    bx, bz = abs(sx * c) + abs(sz * s), abs(sx * s) + abs(sz * c)
    return [at[0] + x - bx / 2, at[1] + cy - sy / 2, at[2] - z - bz / 2, at[0] + x + bx / 2, at[1] + cy + sy / 2, at[2] - z + bz / 2]


def schnitt(a, b):
    return min(min(a[i + 3], b[i + 3]) - max(a[i], b[i]) for i in range(3))


def lage(q, raum, m):
    r = raum[2:8]
    x, y, s = q.get("x", 0), q.get("y", 0), q.get("s", 0)
    w = q.get("w", 0)
    if q["sitz"] == "boden":
        return quader(m, w, (x, r[1], s))
    if q["sitz"] == "decke":
        return quader(m, w, (x, r[4], s))
    if w % 180:
        (cx, cy, cz), (sx, sy, sz) = m
        t = math.radians(w)
        a, b = abs(math.cos(t)), abs(math.sin(t))
        m = [[cx * math.cos(t) - cy * math.sin(t), cx * math.sin(t) + cy * math.cos(t), cz], [sx * a + sy * b, sx * b + sy * a, sz]]
    dreh, at = {"backbord": (-90, (r[0], y, s)), "steuerbord": (90, (r[3], y, s)), "heck": (0, (x, y, r[2])), "bug": (180, (x, y, r[5]))}[q["sitz"]]
    return quader(m, dreh, at)


def dinge(n):
    out = []
    for x in L(f"data/schiffe/{n}_dinge.json"):
        if x["id"] in MASSE:
            out.append((x["id"], x["r"], quader(MASSE[x["id"]], x["w"], x["p"])))
    return out


def wege(d):
    out = []
    for q in d["tueren"]:
        out.append(("Durchgang", q))
    for q in d["oeffnungen"] + d["luken"]:
        out.append((q[0], q[1:7]))
    return [(n, [min(q[i], q[i + 3]) for i in range(3)] + [max(q[i], q[i + 3]) for i in range(3)]) for n, q in out]


def plan(n):
    d = L(f"data/schiffe/{n}.json")
    t = [f"{n}: {d['titel']}, Laenge {d['form'][-1][0]} m, Start (x, y, s) = {d['start']}"]
    f2 = lambda b: "(%.2f %.2f %.2f) bis (%.2f %.2f %.2f)" % tuple(b)
    for r in d["raeume"]:
        t.append(f"  Raum {r[0]} ({r[1]}): x y s von {f2(r[2:8])}")
        for a, r2, b in dinge(n):
            if r2 == r[0]:
                t.append(f"     {a}: {f2(b)}")
    for a, b in wege(d):
        t.append(f"  {a}, frei halten: {f2(b)}")
    t.append("  Huellenring (s, halbe Breite, halbe Hoehe, Fase, Mitte y): " + str(d["form"]))
    t.append("  Aufbauten aussen (Modell, x, y, s): " + ", ".join("%s %.1f %.1f %.1f" % tuple(q[:4]) for q in d["aussen"] + d["technik"]))
    if d.get("offen"):
        t.append(f"  offenes Gerippe ohne Huelle: s {d['offen'][0][0]} bis {d['offen'][0][1]}, Felder {d['offen'][0][2]}")
    return "\n".join(t)


def pruefen(n):
    d, j, neu = L(f"data/schiffe/{n}.json"), L(f"data/schiffe/{n}_jenseits.json"), L(".tmp/jenseits/masse.json")
    raum = {r[0]: r for r in d["raeume"]}
    weg = [tuple(w) for w in j.get("weg", [])]
    alt, da, fehler = [x for x in dinge(n) if x[:2] not in weg], [], []
    for q in j["rechner"]: q["r"] = q["raum"]
    for q in j["rechner"] + j["stuecke"]:
        k = q.get("modell", q.get("id"))
        wo = f"{k} in {q.get('r', 'aussen')} ({q['sitz']}, x {q.get('x')}, y {q.get('y')}, s {q.get('s')})"
        if k not in neu:
            fehler.append(f"{wo}: Modell gibt es nicht"); continue
        if q["sitz"] == "aussen":
            if not 0 < q["s"] < d["form"][-1][0]: fehler.append(f"{wo}: neben dem Schiff")
            for a in d.get("offen", []):
                if a[0] < q["s"] < a[1] and q["feld"] in a[2]: fehler.append(f"{wo}: dort ist keine Huelle, Feld {q['feld']} ist offen")
            continue
        if q["r"] not in raum:
            fehler.append(f"{wo}: Raum gibt es nicht"); continue
        r, b = raum[q["r"]][2:8], lage(q, raum[q["r"]], neu[k])
        for i, a in enumerate("xys"):
            if b[i] < r[i] - 0.06: fehler.append(f"{wo}: ragt {r[i] - b[i]:.2f} m aus dem Raum, Richtung -{a}")
            if b[i + 3] > r[i + 3] + 0.06: fehler.append(f"{wo}: ragt {b[i + 3] - r[i + 3]:.2f} m aus dem Raum, Richtung +{a}")
        for a, w in wege(d):
            w = [w[0] - .05, w[1] - .05, w[2] - (.5 if k not in FLACH else .02), w[3] + .05, w[4] + .05, w[5] + (.5 if k not in FLACH else .02)]
            if schnitt(b, w) > 0.02: fehler.append(f"{wo}: versperrt {a}")
        if k not in FLACH:
            for a, r2, x in alt:
                if r2 == q["r"] and schnitt(b, x) > 0.03: fehler.append(f"{wo}: steckt {schnitt(b, x):.2f} m in {a}")
            for a, r2, x in da:
                if r2 == q["r"] and schnitt(b, x) > 0.03: fehler.append(f"{wo}: steckt {schnitt(b, x):.2f} m in {a}")
            da.append((k, q["r"], b))
    print(f"{n}: {len(j['rechner'])} Rechner, {len(j['stuecke'])} Stuecke, {len(fehler)} Verstoesse")
    for f in fehler: print("  " + f)
    return len(fehler)


if sys.argv[1] == "plan":
    print(plan(sys.argv[2]))
else:
    sys.exit(1 if sum(pruefen(n) for n in sys.argv[1:]) else 0)
