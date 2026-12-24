"""Prueft die Einrichtung eines Schiffs: python tools/plan_pruefen.py bauart_a
Meldet Teile ausserhalb ihres Raums, Ueberschneidungen und zugestellte Tueren. Masse kommen aus assets/masse.json (tools/masse.gd)."""
import json
import sys

n = sys.argv[1]
P = json.load(open(f"data/schiffe/{n}.json", encoding="utf8"))
D = json.load(open(f"data/schiffe/{n}_dinge.json", encoding="utf8")) + P.get("nachtrag", [])
M = json.load(open("data/masse.json", encoding="utf8"))
R = {r[0]: [r[2:5], r[5:8]] for r in P["raeume"]}
bad = 0


def box(q, m=0.0):
    c, (w, h, t) = M[q["id"]]
    if round(q["w"]) % 180 == 90:
        w, t = t, w
    x, y, s = q["p"]
    return [x - w / 2 + m, y - h / 2 + m, s - t / 2 + m], [x + w / 2 - m, y + h / 2 - m, s + t / 2 - m]


def schnitt(a, b):
    return all(a[0][k] < b[1][k] and b[0][k] < a[1][k] for k in range(3))


def melde(t):
    global bad
    bad += 1
    print("  ", t)


for i, q in enumerate(D):
    if q["id"] not in M or q["r"] not in R:
        melde(f"{i} unbekannt: {q}")
        continue
    a, b = box(q, 0.03)
    r = R[q["r"]]
    for k, ax in enumerate("xys"):
        if a[k] < r[0][k] - 0.03 or b[k] > r[1][k] + 0.03:
            melde(f"{i} {q['id']} in {q['r']} ragt bei {ax} hinaus: {a[k]:.2f}..{b[k]:.2f}, Raum {r[0][k]}..{r[1][k]}")
    for j in range(i):
        o = D[j]
        if o["r"] == q["r"] and schnitt(box(q, 0.03), box(o, 0.03)) and not (q["id"] == "k_gelenklampe" or o["id"] == "k_gelenklampe"):
            melde(f"{i} {q['id']} {q['p']} schneidet {j} {o['id']} {o['p']} in {q['r']}")
frei = [("Tuer", t[:3], t[3:6]) for t in P["tueren"]] + [(t[0], t[1:4], t[4:7]) for t in P["luken"] + P["oeffnungen"]]
for name, a, b in frei:
    lang = min(range(3), key=lambda k: b[k] - a[k]) if name == "Tuer" else {"unten": 1, "oben": 1, "heck": 2, "bug": 2, "backbord": 0, "steuerbord": 0}[next(t[7] for t in P["luken"] + P["oeffnungen"] if t[0] == name)]
    if b[2] - a[2] > 5 or b[1] - a[1] > 5:
        continue
    lo, hi = list(a), list(b)
    lo[lang] -= 0.9
    hi[lang] += 0.9
    for i, q in enumerate(D):
        if q["id"] in M and schnitt(box(q, 0.05), (lo, hi)):
            melde(f"{i} {q['id']} {q['p']} steht vor {name} {a}..{b}")
print(f"{len(D)} Teile, {bad} Beanstandungen")
