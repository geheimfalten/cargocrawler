"""Rohre vom Hauptstrang zu jedem Geraet, siehe tools/abzweige.gd.
python tools/plan_abzweige.py [NAME ...]    liest .tmp/abzweig_NAME.json und den Bauplan, schreibt data/schiffe/NAME_rohre.json

Regeln: Jedes Geraet hat seinen eigenen Abzweig. Er laeuft im Zwischenraum, geht auf dem kuerzesten Stueck durch die Wand und
schneidet weder Raeume noch Tueren noch Technik. Hauptstraenge ohne Verbraucher am Ende fallen weg."""
import heapq, json, math, sys
import numpy as np

BLECH = 0.14
R = {"strom": 0.05, "daten": 0.03, "wasser": 0.045, "sprit": 0.06}
ALLE = ["bauart_a", "tanker", "traeger", "bergung", "vermesser", "geologe", "labor"]
NAH = 0.35


def form(d, s):
    f = d["form"]
    for k in range(len(f) - 1):
        if s <= f[k + 1][0] or k == len(f) - 2:
            t = min(1, max(0, (s - f[k][0]) / (f[k + 1][0] - f[k][0])))
            return [f[k][i] + (f[k + 1][i] - f[k][i]) * t for i in range(1, 5)]


def dist_seg(p, a, b):
    p, a, b = map(np.array, (p, a, b))
    u = b - a
    t = np.clip(np.dot(p - a, u) / max(np.dot(u, u), 1e-9), 0, 1)
    return float(np.linalg.norm(p - a - u * t))


class Schiff:
    def __init__(s, name):
        s.name = name
        s.d = json.load(open(f"data/schiffe/{name}.json", encoding="utf8"))
        s.m = json.load(open(f".tmp/abzweig_{name}.json", encoding="utf8"))
        s.h = 0.1 if name in ("vermesser", "geologe", "labor") else 0.2
        s.raeume = {k: v for k, v in s.m["raeume"].items() if not k.startswith(("zw", "tuer"))}
        s.zu = [[*q[:6]] for q in s.d["kaesten"]]
        s.loecher = [q[-6:] if not isinstance(q[0], str) else q[1:7] for q in s.d["tueren"]] + [q[1:7] for q in s.d["oeffnungen"]] + [q[1:7] for q in s.d["luken"]]
        s.dinge = [h for h in s.m["hindernisse"] if h[0] and h[0] != "s_scheibe"] # Scheiben liegen in der Huelle, ihr Kasten taeuscht
        s.rohre = [] # [a, b, r, Knoten am Anfang]
        s.bleibt = []
        s.aus = []
        s.fehler = []
        s.weg_ab = 0.14 # Abstand des Rohrs von der Aussenwand des Raums

    def straenge(s):
        """Hauptstraenge, die niemand braucht, fallen weg: von den Enden her zurueckschneiden."""
        nutzt = set()
        for g in s.d["geraete"]:
            for art in ("gibt", "braucht"):
                for m, n in g.get(art, {}).items():
                    if "ding" in g or "teil" in g or "ist" in g or "steht" in g:
                        nutzt.add((m, n))
            for m, l in g.get("leitet", {}).items():
                nutzt.update((m, n) for n in l)
        netz = [q for q in s.d["leitungen"]]
        while True:
            grad = {}
            for m, a, b, *_ in netz:
                grad[(m, a)] = grad.get((m, a), 0) + 1
                grad[(m, b)] = grad.get((m, b), 0) + 1
            weg = [q for q in netz if any(grad[(q[0], n)] == 1 and (q[0], n) not in nutzt for n in q[1:3])]
            if not weg:
                break
            netz = [q for q in netz if q not in weg]
        s.weg = [[q[0], q[1], q[2]] for q in s.d["leitungen"] if q not in netz]
        for m, a, b, r, w in netz:
            for p, q in zip(w, w[1:]):
                s.rohre.append((p, q, r, None))

    def raum_von(s, b):
        c = [(b[k] + b[k + 3]) / 2 for k in range(3)]
        return next((n for n, r in s.raeume.items() if all(r[k] - 0.1 <= c[k] <= r[k + 3] + 0.1 for k in range(3))), "")

    def feld(s, achsen, r, start):
        """Kosten je Gitterpunkt: inf ist belegt."""
        X, Y, Z = achsen
        k = np.ones((len(X), len(Y), len(Z)))
        frei = BLECH + 0.02 + s.d["steg"] + 0.1 + r * 0.5 + (0.0 if s.h < 0.15 else 0.04)
        haut = BLECH + 0.02 + r + 0.03
        for i, z in enumerate(Z):
            spant = min(abs(z - q) for q in s.d["spanten"]) < 0.16 + r
            for t, wert in ((frei, np.inf if spant else 2.5), (haut, np.inf)): # zwischen den Spanten geht es enger, aber nicht hindurch
                w, h, c, y0 = form(s.d, z)
                w, h, c = w - t, h - t, c - t * 0.586
                ax, ay = np.abs(X)[:, None], np.abs(Y - y0)[None, :]
                k[:, :, i][~((ax <= w) & (ay <= h) & (ax + ay <= w + h - c))] = wert
        k[:, :, (Z < 0.24) | (Z > s.d["form"][-1][0] - 0.5)] = np.inf

        def stelle(b, g, wert, plus=False):
            q = [(np.searchsorted(a, b[i] - g, "right"), np.searchsorted(a, b[i + 3] + g, "left")) for i, a in enumerate(achsen)]
            if all(x < y for x, y in q):
                z = k[q[0][0]:q[0][1], q[1][0]:q[1][1], q[2][0]:q[2][1]]
                if plus:
                    z += wert
                else:
                    z[...] = wert
        for b in s.zu:
            stelle(b, r + 0.015, np.inf)
        for b in s.loecher:
            stelle([min(b[i], b[i + 3]) for i in range(3)] + [max(b[i], b[i + 3]) for i in range(3)], 0.12 + r, np.inf)
        for was, geraet, b in s.dinge:
            if s.raum_von(b):
                continue
            stelle(b, r + 0.02, 6.0 if was == "raumhalter" else np.inf, was == "raumhalter")
        for a, b, r2, _ in s.rohre: # andere Rohre: moeglichst nicht hindurch, am Abzweig geht es nicht anders
            q = [min(a[i], b[i]) for i in range(3)] + [max(a[i], b[i]) for i in range(3)]
            stelle(q, r + r2 + 0.02, 14.0, True)
        i = [int(np.argmin(np.abs(a - p))) for a, p in zip(achsen, start)]
        for dx in range(-3, 4): # am Hauptstrang selbst ist es eng, dort darf er heraus
            for dy in range(-3, 4):
                for dz in range(-3, 4):
                    j = (i[0] + dx, i[1] + dy, i[2] + dz)
                    if all(0 <= j[n] < k.shape[n] for n in range(3)) and max(abs(achsen[n][j[n]] - start[n]) for n in range(3)) < 0.3 and not s.in_kasten([achsen[n][j[n]] for n in range(3)], r):
                        k[j] = min(k[j], 3.0)
        return k

    def in_kasten(s, p, r):
        return any(all(b[i] - r < p[i] < b[i + 3] + r for i in range(3)) for b in s.zu)

    def ziele(s, g, versatz):
        """Von welcher Seite kommt das Rohr ans Geraet? [Einstieg im Zwischenraum, Mitte des Geraets, Zusatzkosten, Durchgang]"""
        b = g["b"]
        c = [(b[k] + b[k + 3]) / 2 for k in range(3)]
        out = []
        raum = s.raum_von(b)
        if not raum:
            if b[5] < 0.3: # Triebwerk hinter dem Heck
                q = [c[0] + versatz * 1.6, c[1], 0.3]
                return [(q, [q[0], q[1], c[2]], 0.0, None, None, "")]
            for ax in range(3): # Technik im Zwischenraum
                for d in (-1, 1):
                    q = list(c)
                    q[(ax + 1) % 3] += versatz
                    q[ax] = (b[ax + 3] + 0.2) if d > 0 else (b[ax] - 0.2)
                    z = list(q)
                    z[ax] = c[ax]
                    out.append((q, z, 0.0, None, None, ""))
            return out
        r0 = s.raeume[raum]
        kasten = [k for k in s.zu if all(k[i] - 0.05 <= c[i] <= k[i + 3] + 0.05 for i in range(3))]
        if not kasten:
            return []
        K = kasten[0]
        for ax in range(3):
            quer = [i for i in range(3) if i != ax]
            breit = max(quer, key=lambda i: b[i + 3] - b[i])
            for d in (-1, 1):
                for schub in (0.0, 0.25, -0.25, 0.5, -0.5):
                    q = list(c)
                    if ax != 1 and any(x in g["was"] for x in ("pult", "steuerung")): # Pulte sind oben schraeg: unten an den Sockel
                        q[1] = b[1] + 0.22 * (b[4] - b[1])
                    q[breit] += versatz + schub * (b[breit + 3] - b[breit])
                    innen = (r0[ax + 3] - b[ax + 3]) if d > 0 else (b[ax] - r0[ax])
                    q[ax] = (K[ax + 3] + s.weg_ab) if d > 0 else (K[ax] - s.weg_ab)
                    z = list(q)
                    z[ax] = c[ax]
                    # freie Bahn im Raum?
                    frei = 0
                    for was, _, h in s.dinge:
                        if h == b or was in ("f_handlauf",):
                            continue
                        lo, hi = min(q[ax], b[ax] if d < 0 else b[ax + 3]), max(q[ax], b[ax] if d < 0 else b[ax + 3])
                        if h[ax] < hi and h[ax + 3] > lo and all(h[i] - 0.05 < q[i] < h[i + 3] + 0.05 for i in quer):
                            frei += 1
                    if any(min(l[ax], l[ax + 3]) - 0.3 < q[ax] < max(l[ax], l[ax + 3]) + 0.3 and all(min(l[i], l[i + 3]) - 0.1 < q[i] < max(l[i], l[i + 3]) + 0.1 for i in quer) for l in s.loecher):
                        continue
                    wand = list(q)
                    wand[ax] = (K[ax + 3] if d > 0 else K[ax]) - d * 0.1
                    an_wand = list(q) # hier kommt es in den Raum
                    an_wand[ax] = r0[ax + 3] if d > 0 else r0[ax]
                    out.append((q, z, max(0.0, innen) * 4.0 + frei * 12.0 + abs(schub) * 1.0, [*[round(x, 3) for x in wand], ax], an_wand, raum))
        return out

    def suche(s, g, versatz):
        p = g["p"]
        r = R[g["m"]]
        ziele = s.ziele(g, versatz)
        if not ziele:
            return None
        lo = [min([p[i]] + [z[0][i] for z in ziele]) - 2.5 for i in range(3)]
        hi = [max([p[i]] + [z[0][i] for z in ziele]) + 2.5 for i in range(3)]
        achsen = []
        for i in range(3):
            a = set(np.round(np.arange(lo[i], hi[i], s.h), 3)) | {round(p[i], 3)} | {round(z[0][i], 3) for z in ziele}
            a = sorted(a)
            fest = {round(p[i], 3)} | {round(z[0][i], 3) for z in ziele}
            achsen.append(np.array([x for x in a if x in fest or min(abs(x - f) for f in fest) > 0.035]))
        k = s.feld(achsen, r, p)
        idx = lambda q: tuple(int(np.argmin(np.abs(achsen[i] - q[i]))) for i in range(3))
        ende = {}
        for z in ziele:
            j = idx(z[0])
            if np.isfinite(k[j]) and (j not in ende or ende[j][2] > z[2]):
                ende[j] = z
        if not ende:
            return None
        a0 = idx(p)
        zz = np.array([[achsen[i][j[i]] for i in range(3)] for j in ende])
        zk = np.array([z[2] for z in ende.values()])
        heur = lambda j: float(np.min(np.abs(zz - [achsen[0][j[0]], achsen[1][j[1]], achsen[2][j[2]]]).sum(1) + zk))
        offen = [(heur(a0), 0, 0.0, a0, -1)] # die laufende Nummer entscheidet bei Gleichstand
        best = {(a0, -1): 0.0}
        vor = {}
        fertig = None
        n = 0
        while offen:
            f, _, c, j, ri = heapq.heappop(offen)
            if j == "ziel":
                fertig = ri
                break
            if c > best.get((j, ri), 1e18) + 1e-9:
                continue
            n += 1
            if n > 900000:
                break
            if j in ende:
                heapq.heappush(offen, (c + ende[j][2], n, c, "ziel", (j, ri)))
            for ax in range(3):
                for d in (-1, 1):
                    m = list(j)
                    m[ax] += d
                    if not 0 <= m[ax] < len(achsen[ax]):
                        continue
                    m = tuple(m)
                    w = k[m]
                    if not np.isfinite(w):
                        continue
                    neu = ax * 2 + (d > 0)
                    if ri >= 0 and neu == (ri ^ 1):
                        continue
                    kosten = c + abs(achsen[ax][m[ax]] - achsen[ax][j[ax]]) * w + (0.7 if ri >= 0 and neu != ri else 0.0)
                    if kosten < best.get((m, neu), 1e18) - 1e-9:
                        best[(m, neu)] = kosten
                        vor[(m, neu)] = (j, ri)
                        heapq.heappush(offen, (kosten + heur(m), n * 8 + neu, kosten, m, neu))
        if fertig is None:
            return None
        z = ende[fertig[0]]
        weg = []
        q = fertig
        while q:
            weg.append([float(achsen[i][q[0][i]]) for i in range(3)])
            q = vor.get(q)
        weg.reverse()
        weg.append([float(x) for x in z[1]])
        glatt = [weg[0]]
        for a, b in zip(weg[1:], weg[2:]):
            u = [a[i] - glatt[-1][i] for i in range(3)]
            v = [b[i] - a[i] for i in range(3)]
            if sum(abs(u[(i + 1) % 3] * v[(i + 2) % 3] - u[(i + 2) % 3] * v[(i + 1) % 3]) for i in range(3)) > 1e-6:
                glatt.append(a)
        if z[4]:
            glatt.append([float(x) for x in z[4]])
        glatt.append(weg[-1])
        return glatt, z[3], z[5]

    def plane(s):
        s.straenge()
        fehlt = [g for g in s.m["geraete"] if g["weit"] > NAH]
        je = {}
        for g in fehlt:
            je.setdefault(g["n"], []).append(g)
        fehlt.sort(key=lambda g: math.dist(g["p"], [(g["b"][k] + g["b"][k + 3]) / 2 for k in range(3)]))
        durch = []
        for g in fehlt:
            liste = je[g["n"]]
            versatz = (liste.index(g) - (len(liste) - 1) / 2) * 0.17
            c = [(g["b"][k] + g["b"][k + 3]) / 2 for k in range(3)]
            if g["b"][5] < 0.3 and abs(g["p"][0] - c[0]) < 0.3 and abs(g["p"][1] - c[1]) < 0.3: # Treibstoff liegt schon vor der Duese
                e = ([g["p"], [g["p"][0], g["p"][1], c[2]]], None, "")
            else:
                e = s.suche(g, versatz)
                if e is None: # enge Stelle: feiner und dichter an der Wand
                    alt = s.h, s.weg_ab
                    s.h, s.weg_ab = 0.05, R[g["m"]] + 0.03
                    e = s.suche(g, versatz)
                    s.h, s.weg_ab = alt
            if e is None:
                s.fehler.append(f"{g['n']} {g['m']}")
                continue
            weg, wand, raum = e
            weg = [[round(x, 3) for x in q] for q in weg]
            for a, b in zip(weg, weg[1:]):
                s.rohre.append((a, b, R[g["m"]], g["von"]))
            if wand and not any(math.dist(wand[:3], q[:3]) < 0.3 for q in durch):
                durch.append(wand)
            s.aus.append({"m": g["m"], "von": g["von"], "zu": f"{g['von']}>{g['n']}", "geraet": g["n"], "art": g["art"], "r": R[g["m"]], "raum": raum, "weg": weg})
        # beginnen zwei Abzweige gemeinsam, muessen sie dieselben Knicke haben: dann legt das Spiel dort nur ein Rohr
        for q in s.aus:
            punkte = [p for o in s.aus if o is not q and o["von"] == q["von"] and o["m"] == q["m"] for p in o["weg"][:-1]]
            weg = [q["weg"][0]]
            for a, b in zip(q["weg"], q["weg"][1:]):
                auf = sorted((math.dist(a, p), p) for p in punkte if dist_seg(p, a, b) < 0.002 and math.dist(a, p) > 0.01 and math.dist(b, p) > 0.01)
                weg += [p for i, (_, p) in enumerate(auf) if i == 0 or math.dist(p, auf[i - 1][1]) > 0.01] + [b]
            q["weg"] = weg
        json.dump({"abzweige": s.aus, "weg": s.weg, "durch": durch}, open(f"data/schiffe/{s.name}_rohre.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
        l = sum(math.dist(a, b) for q in s.aus for a, b in zip(q["weg"], q["weg"][1:]))
        innen = sum(1 for q in s.aus for a, b in zip(q["weg"][:-3], q["weg"][1:-2]) if s.in_kasten([(a[i] + b[i]) / 2 for i in range(3)], 0))
        print(f"{s.name}: {len(s.aus)} von {len(fehlt)} Abzweigen, {l:.0f} m Rohr, {sum(len(q['weg']) - 1 for q in s.aus)} Stuecke, {len(s.weg)} Strangstuecke ohne Verbraucher, quer durch Raeume {innen}, ohne Weg: {s.fehler}")


for n in sys.argv[1:] or ALLE:
    Schiff(n).plane()
